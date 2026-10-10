import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getDatabase, ServerValue } from "firebase-admin/database";
import { FieldValue, getFirestore, Timestamp, Transaction } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { getMessaging, MulticastMessage } from "firebase-admin/messaging";
import { defineSecret } from "firebase-functions/params";
import { setGlobalOptions } from "firebase-functions/v2";
import { HttpsError, onCall, onRequest } from "firebase-functions/v2/https";
import { onDocumentCreated, onDocumentUpdated } from "firebase-functions/v2/firestore";

initializeApp();
setGlobalOptions({ region: "europe-west1" });

// The project uses a non-default, named Firestore database — see
// lib/services/firestore_paths.dart on the client side, which reads/writes
// against the same "default"-named (not (default)) database.
const db = getFirestore("default");

// Chat *message content* lives in Realtime Database (not Firestore) —
// moved here 2026-08-02 to avoid Firestore's per-doc-per-listener read
// billing for a high-frequency, small-payload workload; RTDB bills
// bandwidth instead, which fits chat better. Thread *metadata*
// (openedById/openedAt/repliedAt/lastMessage*/bucket state) stays on the
// Firestore `quizAttempts` doc — that's low-frequency and Firestore's
// live-query model is the right fit for it. This is the project's default
// (and only) RTDB instance, so no explicit URL/instance targeting needed.
const rtdb = getDatabase();

const MAX_ATTEMPTS_PER_PAIR = 3;
const PENDING_REPLY_EXPIRY_MS = 15 * 24 * 60 * 60 * 1000; // 15 days
const COOLDOWN_MS = 45 * 24 * 60 * 60 * 1000; // ~1.5 months
const FREE_DAILY_SOLVE_LIMIT = 5;
const DAILY_SOLVE_WINDOW_MS = 24 * 60 * 60 * 1000; // rolling 24h, not calendar-day
// Granted once when users/{uid} is first created. Change this value and
// redeploy `initializeNewUserCredits` to adjust the welcome retry balance.
const DEFAULT_NEW_USER_RETRY_CREDITS = 1;
const MAX_USER_PHOTOS = 5;

const INVALID_TOKEN_CODES = new Set([
  "messaging/invalid-registration-token",
  "messaging/registration-token-not-registered",
]);

interface PushContent {
  title: string;
  body: string;
  data: Record<string, string>;
}

type NotificationLanguage = "tr" | "en";
type PushContentResolver = (language: NotificationLanguage) => PushContent;

function notificationLanguage(value: unknown): NotificationLanguage {
  return value === "en" ? "en" : "tr";
}

/** Sends to every active installation of one user and removes tokens that
 * FCM says can never become valid again. Notification + data payloads make
 * Android/iOS display the push while backgrounded/terminated, while the
 * Flutter foreground listener renders the same payload as a local push. */
async function sendPushToUser(uid: string, content: PushContent | PushContentResolver): Promise<void> {
  const devices = await db.collection("users").doc(uid).collection("devices").get();
  const tokenDocs = devices.docs.filter((doc) => typeof doc.data().token === "string");
  if (tokenDocs.length === 0) return;

  const groups = new Map<NotificationLanguage, typeof tokenDocs>();
  for (const tokenDoc of tokenDocs) {
    const language = notificationLanguage(tokenDoc.data().languageCode);
    groups.set(language, [...(groups.get(language) ?? []), tokenDoc]);
  }

  for (const [language, languageDocs] of groups) {
    const resolvedContent = typeof content === "function" ? content(language) : content;
    for (let offset = 0; offset < languageDocs.length; offset += 500) {
      const chunk = languageDocs.slice(offset, offset + 500);
      const message: MulticastMessage = {
        tokens: chunk.map((doc) => doc.data().token as string),
        notification: { title: resolvedContent.title, body: resolvedContent.body },
        data: resolvedContent.data,
        android: {
          priority: "high",
          notification: { channelId: "triviameet_notifications" },
        },
        apns: { payload: { aps: { sound: "default", badge: 1 } } },
      };
      const response = await getMessaging().sendEachForMulticast(message);
      const invalidRefs = response.responses
        .map((result, index) => (!result.success && INVALID_TOKEN_CODES.has(result.error?.code ?? "") ? chunk[index].ref : null))
        .filter((ref): ref is FirebaseFirestore.DocumentReference => ref !== null);
      await Promise.all(invalidRefs.map((ref) => ref.delete()));
    }
  }
}

async function displayName(uid: string): Promise<string> {
  const snapshot = await db.collection("users").doc(uid).get();
  const name = snapshot.data()?.name;
  return typeof name === "string" && name.trim().length > 0 ? name.trim().split(/\s+/)[0] : "Biri";
}

/** Grants the configurable welcome retry balance when the profile document
 * is first created. This runs with Admin SDK privileges because credit fields
 * are intentionally client-write-protected by Firestore rules. The
 * transaction only initializes a missing field, so it can never overwrite a
 * balance already granted by RevenueCat or another trusted backend flow. */
export const initializeNewUserCredits = onDocumentCreated(
  { document: "users/{uid}", database: "default" },
  async (event) => {
    const userRef = event.data?.ref;
    if (!userRef) return;

    await db.runTransaction(async (tx) => {
      const snapshot = await tx.get(userRef);
      if (!snapshot.exists || snapshot.data()?.extraRetryCredits != null) return;
      tx.update(userRef, {
        extraRetryCredits: DEFAULT_NEW_USER_RETRY_CREDITS,
      });
    });
  },
);

interface UserPhotoRecord {
  id: string;
  url: string;
  isVerified: boolean;
  status: "pending" | "approved" | "rejected";
  order: number;
  [key: string]: unknown;
}

/**
 * The only mobile-client path for changing photos after onboarding. Existing
 * moderation fields are preserved by photo id; a new/replaced photo always
 * starts pending and unverified. Firestore rules deny direct client updates
 * to `users/{uid}.photos`, so a modified app cannot self-approve a photo.
 */
export const updateUserPhotos = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "sign-in-required");

  const rawPhotos = request.data?.photos;
  if (!Array.isArray(rawPhotos) || rawPhotos.length < 1 || rawPhotos.length > MAX_USER_PHOTOS) {
    throw new HttpsError("invalid-argument", "photo-count-must-be-between-1-and-5");
  }

  const userRef = db.collection("users").doc(uid);
  const snapshot = await userRef.get();
  if (!snapshot.exists) throw new HttpsError("not-found", "profile-not-found");

  const existingRaw = snapshot.data()?.photos;
  const existing = new Map<string, UserPhotoRecord>();
  if (Array.isArray(existingRaw)) {
    existingRaw.forEach((value, index) => {
      if (typeof value === "string" && value.trim().length > 0) {
        existing.set(`legacy_${index}`, {
          id: `legacy_${index}`,
          url: value.trim(),
          isVerified: false,
          status: "pending",
          order: index,
        });
      } else if (value && typeof value === "object") {
        const record = value as Partial<UserPhotoRecord>;
        if (typeof record.id === "string" && typeof record.url === "string") {
          existing.set(record.id, {
            ...record,
            id: record.id,
            url: record.url,
            isVerified: record.isVerified === true,
            status: record.status === "approved" || record.status === "rejected" ? record.status : "pending",
            order: Number.isInteger(record.order) ? record.order! : index,
          });
        }
      }
    });
  }

  const ids = new Set<string>();
  const orders = new Set<number>();
  const nextPhotos: UserPhotoRecord[] = rawPhotos.map((value: unknown) => {
    if (!value || typeof value !== "object") {
      throw new HttpsError("invalid-argument", "invalid-photo");
    }
    const input = value as { id?: unknown; url?: unknown; order?: unknown };
    if (
      typeof input.id !== "string" ||
      !/^[A-Za-z0-9_-]{1,128}$/.test(input.id) ||
      typeof input.url !== "string" ||
      input.url.length === 0 ||
      !Number.isInteger(input.order) ||
      (input.order as number) < 0 ||
      (input.order as number) >= MAX_USER_PHOTOS ||
      ids.has(input.id) ||
      orders.has(input.order as number)
    ) {
      throw new HttpsError("invalid-argument", "invalid-photo");
    }
    ids.add(input.id);
    orders.add(input.order as number);

    const previous = existing.get(input.id);
    if (previous?.url === input.url) {
      return { ...previous, order: input.order as number };
    }

    let decodedPath = "";
    try {
      const parsed = new URL(input.url);
      if (parsed.protocol !== "https:") throw new Error("invalid protocol");
      decodedPath = decodeURIComponent(parsed.pathname);
    } catch (_) {
      throw new HttpsError("invalid-argument", "invalid-photo-url");
    }
    const expectedPath = `/users/${uid}/photos/${input.id}.jpg`;
    if (!decodedPath.includes(expectedPath)) {
      throw new HttpsError("permission-denied", "photo-must-belong-to-user");
    }

    return {
      id: input.id,
      url: input.url,
      isVerified: false,
      status: "pending",
      order: input.order as number,
    };
  });

  nextPhotos.sort((a, b) => a.order - b.order);
  await userRef.update({ photos: nextPhotos });
  return { photos: nextPhotos };
});

/** Removes Storage objects after either the mobile callable or an admin
 * removes/replaces a photo record. Moderation can therefore delete the map
 * in Firestore without leaving the uploaded file behind. */
export const cleanupRemovedUserPhotos = onDocumentUpdated(
  { document: "users/{uid}", database: "default" },
  async (event) => {
    const before = event.data?.before.data()?.photos;
    const after = event.data?.after.data()?.photos;
    if (!Array.isArray(before)) return;

    const afterIds = new Set(
      Array.isArray(after)
        ? after
          .map((value) => value && typeof value === "object" ? (value as { id?: unknown }).id : null)
          .filter((id): id is string => typeof id === "string")
        : [],
    );
    const removedIds = before
      .map((value) => value && typeof value === "object" ? (value as { id?: unknown }).id : null)
      .filter((id): id is string => typeof id === "string" && !id.startsWith("legacy_") && !afterIds.has(id));

    await Promise.all(
      removedIds.map((id) =>
        getStorage().bucket().file(`users/${event.params.uid}/photos/${id}.jpg`).delete({ ignoreNotFound: true }),
      ),
    );
  },
);

// --- RevenueCat webhook config (see `revenueCatWebhook` below) ---

const revenueCatWebhookAuthHeader = defineSecret("REVENUECAT_WEBHOOK_AUTH_HEADER");

// Product identifier -> how many credits it grants. Must mirror
// PremiumRepositoryImpl's `_quizCreditPackageQuantities`/
// `_retryCreditPackageQuantities` (lib/features/premium/data/repositories/
// premium_repository_impl.dart) — keep both lists in sync if a pack is
// added, renamed, or repriced in RevenueCat.
const QUIZ_CREDIT_QUANTITIES: Record<string, number> = {
  quiz_credit_1: 1,
  quiz_credit_5: 5,
  quiz_credit_10: 10,
};
const RETRY_CREDIT_QUANTITIES: Record<string, number> = {
  retry_credit_1: 1,
  retry_credit_5: 5,
  retry_credit_10: 10,
};

// Must match `PremiumRepositoryImpl._premiumEntitlementId` on the client —
// this is the RevenueCat *entitlement identifier* exactly as configured on
// the dashboard's Entitlements tab, not a display name (it happens to be
// "TriviaMeet Premium" with a space, not the more typical "premium").
const PREMIUM_ENTITLEMENT_ID = "TriviaMeet Premium";

// Event types meaning "this subscriber should now have what they paid
// for" — covers subscriptions (which carry `entitlement_ids`) and the
// one-time consumable packs (matched by `product_id` instead, since
// they're not entitlement-linked). TRANSFER moves an entitlement between
// app_user_ids and is treated as a grant for the incoming one, same as any
// other event here.
const GRANTING_EVENT_TYPES = new Set([
  "INITIAL_PURCHASE",
  "RENEWAL",
  "UNCANCELLATION",
  "PRODUCT_CHANGE",
  "TRANSFER",
  "NON_RENEWING_PURCHASE",
]);

// Only a real expiration revokes access — CANCELLATION just means
// auto-renew was turned off; the subscriber keeps access until the period
// they already paid for actually ends, which RevenueCat signals with its
// own later EXPIRATION event for the same entitlement.
const REVOKING_EVENT_TYPES = new Set(["EXPIRATION"]);

interface SubmitAnswer {
  questionId: string;
  selectedOptionIndex: number;
}

interface SubmitQuizAttemptRequest {
  targetId: string;
  answers: SubmitAnswer[];
}

interface SubmitQuizAttemptResponse {
  attemptId: string;
  passed: boolean;
  score: number;
  threshold: number;
  questionCount: number;
}

/**
 * Validates a quiz attempt server-side and creates the resulting
 * `quizAttempts` doc. The correct answers (`quizzes/{id}/answers/*`) never
 * leave this function — the client only ever gets a pass/fail + score back.
 * This also owns the full anti-abuse lifecycle (pending-reply block,
 * 1.5-month cooldown, 3-attempt cap) per spec §4.1, since letting the
 * client write `quizAttempts` directly would make answer validation
 * pointless (a client could just fabricate a passing attempt doc).
 */
export const submitQuizAttempt = onCall<SubmitQuizAttemptRequest, Promise<SubmitQuizAttemptResponse>>(
  async (request) => {
    const solverId = request.auth?.uid;
    if (!solverId) {
      throw new HttpsError("unauthenticated", "Sign in required.");
    }

    const { targetId, answers } = request.data ?? ({} as SubmitQuizAttemptRequest);
    if (typeof targetId !== "string" || targetId.length === 0) {
      throw new HttpsError("invalid-argument", "targetId is required.");
    }
    if (solverId === targetId) {
      throw new HttpsError("invalid-argument", "Cannot solve your own quiz.");
    }
    if (!Array.isArray(answers) || answers.length === 0) {
      throw new HttpsError("invalid-argument", "answers is required.");
    }
    const submittedByQuestionId = new Map<string, number>();
    for (const a of answers) {
      if (typeof a?.questionId !== "string" || typeof a?.selectedOptionIndex !== "number") {
        throw new HttpsError("invalid-argument", "Malformed answer entry.");
      }
      submittedByQuestionId.set(a.questionId, a.selectedOptionIndex);
    }

    const [solverSnap, targetSnap, constantsSnap] = await Promise.all([
      db.collection("users").doc(solverId).get(),
      db.collection("users").doc(targetId).get(),
      db.collection("constants").doc("quizSolve").get(),
    ]);
    // Defaults to enforced (safe) if the doc/field is missing — the doc is
    // expected to be seeded explicitly (console/admin) with `false` while
    // testing, so repeat solves aren't blocked by the pending/cooldown/cap
    // rules below without needing a fresh test account each time.
    const enforceAttemptLimits = constantsSnap.data()?.enforceAttemptLimits !== false;
    const activeQuizId = targetSnap.data()?.activeQuizId as string | undefined;
    if (!activeQuizId) {
      throw new HttpsError("failed-precondition", "target-has-no-active-quiz");
    }

    const quizRef = db.collection("quizzes").doc(activeQuizId);
    const quizSnap = await quizRef.get();
    const quiz = quizSnap.data();
    if (!quiz || quiz.ownerId !== targetId || quiz.isActive !== true) {
      throw new HttpsError("failed-precondition", "quiz-not-active");
    }
    const threshold = typeof quiz.threshold === "number" ? quiz.threshold : 1;

    const [questionsSnap, answersSnap] = await Promise.all([
      quizRef.collection("questions").get(),
      quizRef.collection("answers").get(),
    ]);
    if (questionsSnap.empty) {
      throw new HttpsError("failed-precondition", "quiz-has-no-questions");
    }
    const correctByQuestionId = new Map<string, number>();
    for (const doc of answersSnap.docs) {
      correctByQuestionId.set(doc.id, doc.data().correctOptionIndex as number);
    }

    let score = 0;
    for (const questionDoc of questionsSnap.docs) {
      const correct = correctByQuestionId.get(questionDoc.id);
      const submitted = submittedByQuestionId.get(questionDoc.id);
      if (correct !== undefined && submitted !== undefined && submitted === correct) {
        score += 1;
      }
    }
    const passed = score >= threshold;
    // Paid tier bypasses an active cooldown; it still counts against the
    // 3-attempt cap below, which is the spec's actual limiting mechanism.
    const isPremium = solverSnap.data()?.isPremium === true;

    const attemptsQuery = db
      .collection("quizAttempts")
      .where("solverId", "==", solverId)
      .where("targetId", "==", targetId)
      .where("quizId", "==", activeQuizId);

    // The reverse direction: the target already solved *our* quiz and that
    // match is still live. Browse excludes this candidate once that's true
    // (bidirectional match exclusion), but this is the server-side backstop
    // — without it a stale client or a direct call could still create a
    // redundant second match between the same pair. Always enforced,
    // regardless of the `enforceAttemptLimits` testing toggle below, since
    // it's a data-integrity check, not the repeat-solve convenience the
    // toggle exists for.
    const reverseMatchQuery = db
      .collection("quizAttempts")
      .where("solverId", "==", targetId)
      .where("targetId", "==", solverId)
      .where("passed", "==", true)
      .where("status", "==", "pendingReply");

    const solverRef = db.collection("users").doc(solverId);

    const result = await db.runTransaction(async (tx: Transaction) => {
      const [priorSnap, reverseMatchSnap, solverDocSnap] = await Promise.all([
        tx.get(attemptsQuery),
        tx.get(reverseMatchQuery),
        tx.get(solverRef),
      ]);
      if (!reverseMatchSnap.empty) {
        throw new HttpsError("failed-precondition", "already-matched");
      }
      const now = Timestamp.now();

      // Free-tier daily solve cap (§6) — a rolling 24h window, not a
      // calendar-day reset, to sidestep timezone questions. `isPremium`
      // fully bypasses this (unlike the 3-attempt-per-pair cap below, which
      // still applies to premium — only the cooldown and this daily cap are
      // waived). Bookkeeping (count/window) updates regardless of premium
      // or the testing toggle, matching `attemptNumber`'s unconditional
      // increment further down; only the throw is conditional. A purchased
      // `extraQuizCredits` balance is a second bypass, spent one at a time
      // once the free count is exhausted — see `PremiumRepository` and the
      // "Quiz Hakkı Satın Al" one-time paywall.
      const solverData = solverDocSnap.data() ?? {};
      const priorResetAt = solverData.dailySolveResetAt as Timestamp | undefined;
      const windowStillActive = !!priorResetAt && priorResetAt.toMillis() > now.toMillis();
      const dailySolveCountBefore = windowStillActive ? ((solverData.dailySolveCount as number | undefined) ?? 0) : 0;
      const dailySolveResetAt = windowStillActive
        ? priorResetAt!
        : Timestamp.fromMillis(now.toMillis() + DAILY_SOLVE_WINDOW_MS);
      let quizCreditToConsume = 0;
      if (enforceAttemptLimits && !isPremium && dailySolveCountBefore >= FREE_DAILY_SOLVE_LIMIT) {
        const extraQuizCredits = (solverData.extraQuizCredits as number | undefined) ?? 0;
        if (extraQuizCredits > 0) {
          quizCreditToConsume = 1;
        } else {
          throw new HttpsError("resource-exhausted", "daily-limit-reached");
        }
      }
      tx.update(solverRef, {
        dailySolveCount: dailySolveCountBefore + 1,
        dailySolveResetAt,
        ...(quizCreditToConsume > 0 ? { extraQuizCredits: FieldValue.increment(-quizCreditToConsume) } : {}),
      });

      let attemptCount = 0;
      let hasActivePending = false;
      let latestCooldownUntil: Timestamp | null = null;

      for (const doc of priorSnap.docs) {
        attemptCount += 1;
        const data = doc.data();
        if (data.status === "pendingReply") {
          const expiresAt = data.expiresAt as Timestamp | undefined;
          if (expiresAt && expiresAt.toMillis() > now.toMillis()) {
            hasActivePending = true;
          } else {
            // Lazily settle a stale pendingReply as expired rather than
            // waiting on a future scheduled sweep (not built yet).
            tx.update(doc.ref, { status: "expired" });
          }
        }
        const cooldownUntil = data.cooldownUntil as Timestamp | undefined;
        if (cooldownUntil && (!latestCooldownUntil || cooldownUntil.toMillis() > latestCooldownUntil.toMillis())) {
          latestCooldownUntil = cooldownUntil;
        }
      }

      if (enforceAttemptLimits) {
        if (hasActivePending) {
          throw new HttpsError("failed-precondition", "attempt-pending");
        }
        if (attemptCount >= MAX_ATTEMPTS_PER_PAIR) {
          throw new HttpsError("failed-precondition", "max-attempts-reached");
        }
        if (!isPremium && latestCooldownUntil && latestCooldownUntil.toMillis() > now.toMillis()) {
          throw new HttpsError("failed-precondition", "cooldown-active");
        }
      }

      const attemptRef = db.collection("quizAttempts").doc();
      tx.set(attemptRef, {
        solverId,
        targetId,
        quizId: activeQuizId,
        score,
        threshold,
        passed,
        status: passed ? "pendingReply" : "failed",
        createdAt: FieldValue.serverTimestamp(),
        expiresAt: passed ? Timestamp.fromMillis(now.toMillis() + PENDING_REPLY_EXPIRY_MS) : null,
        cooldownUntil: passed ? null : Timestamp.fromMillis(now.toMillis() + COOLDOWN_MS),
        attemptNumber: attemptCount + 1,
        // Chat sub-state (see `sendChatMessage`) — kept on this same doc
        // rather than a separate `chats` collection, since a passed attempt
        // *is* the chat thread 1:1, and `hasActivePending`'s expiry check
        // above already doubles as "is this match still live" for Browse's
        // already-matched exclusion. Role-neutral by design: either the
        // solver or the target may send the opening message (whoever does
        // becomes `openedById`), not just the solver — both sides should
        // see this match and be able to say hello first.
        openedById: null,
        openedAt: null,
        repliedAt: null,
        lastMessageText: null,
        lastMessageSenderId: null,
        lastMessageAt: null,
        // Per-participant read receipts, each writable only by that
        // participant (see firestore.rules) — drives the unread indicator
        // in the chat list and the bottom-tab badge count.
        solverReadAt: null,
        targetReadAt: null,
      });

      return {
        attemptId: attemptRef.id,
        passed,
        score,
        threshold,
        questionCount: questionsSnap.size,
      };
    });

    if (result.passed) {
      // RTDB can't join the Firestore transaction above (different
      // backend) — done as a best-effort follow-up write. `chatMessages`
      // rules require this node to exist and name the two participants
      // before either side can read/send anything for this attemptId.
      await rtdb.ref(`chatParticipants/${result.attemptId}`).set({ solverId, targetId });
      try {
        const solverName = await displayName(solverId);
        await sendPushToUser(targetId, (language) => ({
          title: language === "tr" ? "Yeni bir eşleşme! 🎉" : "It's a match! 🎉",
          body: language === "tr"
            ? `${solverName} quizini çözdü ve seninle eşleşti.`
            : `${solverName} solved your quiz and matched with you.`,
          data: { type: "match", attemptId: result.attemptId, userId: solverId },
        }));
      } catch (error) {
        // A notification outage must never roll back a valid match.
        console.error("match-notification-failed", error);
      }
    }

    return result;
  },
);

interface UnmatchUserRequest {
  attemptId: string;
}

/** Ends a live match using the same failed-attempt state and cooldown that
 * a non-passing quiz result creates. Chat messages remain available to the
 * Admin SDK for report review, while removing RTDB participants immediately
 * revokes both users' client access to the old conversation. */
export const unmatchUser = onCall<UnmatchUserRequest, Promise<{ unmatched: true }>>(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) {
    throw new HttpsError("unauthenticated", "Sign in required.");
  }
  const { attemptId } = request.data ?? ({} as UnmatchUserRequest);
  if (typeof attemptId !== "string" || attemptId.length === 0) {
    throw new HttpsError("invalid-argument", "attemptId is required.");
  }

  const attemptRef = db.collection("quizAttempts").doc(attemptId);
  await db.runTransaction(async (tx: Transaction) => {
    const snapshot = await tx.get(attemptRef);
    const data = snapshot.data();
    if (!data) {
      throw new HttpsError("not-found", "attempt-not-found");
    }
    if (data.solverId !== uid && data.targetId !== uid) {
      throw new HttpsError("permission-denied", "not-a-participant");
    }
    if (data.passed !== true || data.status !== "pendingReply") {
      throw new HttpsError("failed-precondition", "match-not-active");
    }
    const now = Timestamp.now();
    tx.update(attemptRef, {
      passed: false,
      status: "failed",
      expiresAt: null,
      cooldownUntil: Timestamp.fromMillis(now.toMillis() + COOLDOWN_MS),
      unmatchedById: uid,
      unmatchedAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    });
  });

  await rtdb.ref(`chatParticipants/${attemptId}`).remove();
  return { unmatched: true };
});

/** Either a quoted prior message (`kind: "message"`) or a quoted quiz
 * question pulled from the Chat thread's "Quiz" tab (`kind: "question"`).
 * The client sends the display text itself (it already has the source —
 * an already-rendered message or `getMatchedQuizReview` question — in
 * memory), so this only re-validates shape/length/participant, never
 * re-derives the text server-side. */
interface QuoteInput {
  kind: "message" | "question";
  text: string;
  /** Required for `kind: "message"` — whose message is being quoted. */
  senderId?: string;
}

interface SendChatMessageRequest {
  attemptId: string;
  text: string;
  quote?: QuoteInput;
}

interface SendChatMessageResponse {
  messageId: string;
}

const MAX_MESSAGE_LENGTH = 2000;
const MAX_QUOTE_TEXT_LENGTH = 300;

/**
 * The only way a chat message ever gets written — enforces a role-neutral
 * "first touch" flow: whoever (solver or target) sends first becomes
 * `openedById` and must then wait; the *other* participant may always reply,
 * and their first reply sets `repliedAt`, after which either side can send
 * freely. This can't be a Firestore rule alone since it needs to read/update
 * sibling state (`openedById`/`repliedAt` on the parent `quizAttempts` doc)
 * alongside the message write, atomically.
 */
export const sendChatMessage = onCall<SendChatMessageRequest, Promise<SendChatMessageResponse>>(async (request) => {
  const callerId = request.auth?.uid;
  if (!callerId) {
    throw new HttpsError("unauthenticated", "Sign in required.");
  }

  const { attemptId, text, quote: rawQuote } = request.data ?? ({} as SendChatMessageRequest);
  if (typeof attemptId !== "string" || attemptId.length === 0) {
    throw new HttpsError("invalid-argument", "attemptId is required.");
  }
  const trimmed = typeof text === "string" ? text.trim() : "";
  if (trimmed.length === 0 || trimmed.length > MAX_MESSAGE_LENGTH) {
    throw new HttpsError("invalid-argument", "text must be 1-2000 characters.");
  }

  const attemptRef = db.collection("quizAttempts").doc(attemptId);

  // Populated inside the transaction below (message-quote validation needs
  // `attempt.solverId`/`attempt.targetId`, only available once fetched);
  // read back afterward to attach to the RTDB write.
  let validatedQuote: QuoteInput | null = null;

  // Validate + update thread metadata in Firestore first — only once that
  // commits (meaning the send is actually allowed) do we write the message
  // content to RTDB. Reversing this order would let content leak into RTDB
  // even for a send that should've been rejected (e.g. `waiting-for-reply`).
  await db.runTransaction(async (tx: Transaction) => {
    const attemptSnap = await tx.get(attemptRef);
    const attempt = attemptSnap.data();
    if (!attempt) {
      throw new HttpsError("not-found", "attempt-not-found");
    }
    if (callerId !== attempt.solverId && callerId !== attempt.targetId) {
      throw new HttpsError("permission-denied", "not-a-participant");
    }
    if (attempt.passed !== true || attempt.status !== "pendingReply") {
      // Covers failed attempts, and expired/replied-and-closed threads —
      // there's no "closed" state distinct from `pendingReply` today since
      // an open two-way chat just keeps this status; only expiry (a
      // scheduled sweep, not built yet) or a future block/report flow would
      // move it elsewhere.
      throw new HttpsError("failed-precondition", "match-not-active");
    }

    if (rawQuote !== undefined && rawQuote !== null) {
      if (typeof rawQuote !== "object" || Array.isArray(rawQuote)) {
        throw new HttpsError("invalid-argument", "Malformed quote.");
      }
      const quoteInput = rawQuote as unknown as Record<string, unknown>;
      const kind = quoteInput.kind;
      if (kind !== "message" && kind !== "question") {
        throw new HttpsError("invalid-argument", "Malformed quote.");
      }
      const rawText = quoteInput.text;
      const quoteText = typeof rawText === "string" ? rawText.trim().slice(0, MAX_QUOTE_TEXT_LENGTH) : "";
      const rawSourceId = quoteInput.sourceId;
      const sourceId = typeof rawSourceId === "string" ? rawSourceId.trim().slice(0, 200) : "";
      if (quoteText.length === 0) {
        throw new HttpsError("invalid-argument", "Malformed quote.");
      }
      if (kind === "message") {
        const quoteSenderId = quoteInput.senderId;
        if (quoteSenderId !== attempt.solverId && quoteSenderId !== attempt.targetId) {
          throw new HttpsError("invalid-argument", "Malformed quote.");
        }
        validatedQuote = { kind, text: quoteText, senderId: quoteSenderId as string, ...(sourceId && { sourceId }) };
      } else {
        validatedQuote = { kind, text: quoteText, ...(sourceId && { sourceId }) };
      }
    }

    const update: Record<string, unknown> = {
      lastMessageText: trimmed,
      lastMessageSenderId: callerId,
      lastMessageAt: FieldValue.serverTimestamp(),
    };

    if (!attempt.openedById) {
      // Nobody's messaged yet — whoever sends first becomes the opener.
      update.openedById = callerId;
      update.openedAt = FieldValue.serverTimestamp();
    } else if (attempt.openedById === callerId) {
      // The opener sending again before the other side has replied.
      if (!attempt.repliedAt) {
        throw new HttpsError("failed-precondition", "waiting-for-reply");
      }
    } else if (!attempt.repliedAt) {
      // The other participant's first reply — flips the match to an
      // unrestricted two-way chat for both sides from here on.
      update.repliedAt = FieldValue.serverTimestamp();
    }

    tx.update(attemptRef, update);
  });

  const messageRef = rtdb.ref(`chatMessages/${attemptId}`).push();
  await messageRef.set({
    senderId: callerId,
    text: trimmed,
    createdAt: ServerValue.TIMESTAMP,
    ...(validatedQuote ? { quote: validatedQuote } : {}),
  });

  try {
    const attempt = (await attemptRef.get()).data();
    if (attempt) {
      const recipientId = callerId === attempt.solverId ? attempt.targetId as string : attempt.solverId as string;
      const senderName = await displayName(callerId);
      await sendPushToUser(recipientId, {
        title: senderName,
        body: trimmed.length > 120 ? `${trimmed.substring(0, 117)}...` : trimmed,
        data: { type: "message", attemptId, senderId: callerId, messageId: messageRef.key as string },
      });
    }
  } catch (error) {
    // Message delivery is authoritative; push is only its best-effort alert.
    console.error("message-notification-failed", error);
  }

  return { messageId: messageRef.key as string };
});

interface GetMatchedQuizReviewRequest {
  attemptId: string;
}

interface QuizReviewQuestion {
  questionId: string;
  categoryId: string;
  subcategoryId: string | null;
  questionText: string;
  options: string[];
  correctOptionIndex: number;
}

interface GetMatchedQuizReviewResponse {
  quizId: string;
  questions: QuizReviewQuestion[];
}

/**
 * Lets each side of a live match review the *other's* quiz — questions
 * together with which option was correct — from the Chat thread's "Quiz"
 * tab. `firestore.rules` restricts `quizzes/{id}/answers/*` to that quiz's
 * owner alone (a solving client must never see the correct answer client
 * side), so the non-owner participant has no direct read path to it; this
 * function is that path, gated on the same "is this actually a live match"
 * check `unmatchUser`/`sendChatMessage` already use — both participants of
 * a passed, still-`pendingReply` attempt may call it for either side's
 * quiz, since that's exactly the condition that got them here.
 */
export const getMatchedQuizReview = onCall<GetMatchedQuizReviewRequest, Promise<GetMatchedQuizReviewResponse>>(
  async (request) => {
    const uid = request.auth?.uid;
    if (!uid) {
      throw new HttpsError("unauthenticated", "Sign in required.");
    }

    const { attemptId } = request.data ?? ({} as GetMatchedQuizReviewRequest);
    if (typeof attemptId !== "string" || attemptId.length === 0) {
      throw new HttpsError("invalid-argument", "attemptId is required.");
    }

    const attemptSnap = await db.collection("quizAttempts").doc(attemptId).get();
    const attempt = attemptSnap.data();
    if (!attempt) {
      throw new HttpsError("not-found", "attempt-not-found");
    }
    if (uid !== attempt.solverId && uid !== attempt.targetId) {
      throw new HttpsError("permission-denied", "not-a-participant");
    }
    if (attempt.passed !== true || attempt.status !== "pendingReply") {
      throw new HttpsError("failed-precondition", "match-not-active");
    }

    const quizId = attempt.quizId as string;
    const quizRef = db.collection("quizzes").doc(quizId);
    const [questionsSnap, answersSnap] = await Promise.all([
      quizRef.collection("questions").get(),
      quizRef.collection("answers").get(),
    ]);

    const correctByQuestionId = new Map<string, number>();
    for (const doc of answersSnap.docs) {
      const correctOptionIndex = doc.data().correctOptionIndex;
      if (typeof correctOptionIndex === "number") {
        correctByQuestionId.set(doc.id, correctOptionIndex);
      }
    }

    const questions: QuizReviewQuestion[] = [];
    for (const doc of questionsSnap.docs) {
      const correctOptionIndex = correctByQuestionId.get(doc.id);
      // A question without a paired answer doc can't be reviewed
      // meaningfully — shouldn't happen (they're written together in the
      // same batch in `publishQuiz`), but skip rather than surface a
      // half-formed row if it ever does.
      if (correctOptionIndex === undefined) continue;
      const data = doc.data();
      questions.push({
        questionId: doc.id,
        categoryId: data.categoryId as string,
        subcategoryId: (data.subcategoryId as string | undefined) ?? null,
        questionText: data.questionText as string,
        options: ((data.options as string[] | undefined) ?? []).map(String),
        correctOptionIndex,
      });
    }

    return { quizId, questions };
  },
);

/** Admin changes reports to `closed` or `actioned`. The reporter cannot read
 * report documents directly, so this push is their completion signal. */
export const notifyReportResolution = onDocumentUpdated(
  { document: "reports/{reportId}", database: "default" },
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after || before.status === after.status) return;
    if (after.status !== "closed" && after.status !== "actioned") return;
    const reporterUserId = after.reporterUserId;
    if (typeof reporterUserId !== "string") return;
    await sendPushToUser(reporterUserId, (language) => ({
      title: language === "tr" ? "Şikayetin sonuçlandı" : "Your report was reviewed",
      body: language === "tr"
        ? after.status === "actioned"
          ? "Şikayetin incelendi ve gerekli işlem uygulandı."
          : "Şikayetin incelendi ve kapatıldı."
        : after.status === "actioned"
          ? "Your report was reviewed and appropriate action was taken."
          : "Your report was reviewed and closed.",
      data: {
        type: "report_result",
        reportId: event.params.reportId,
        status: String(after.status),
        resolution: String(after.resolution ?? ""),
      },
    }));
  },
);

/** Admin panel creates one document per general announcement. Clients have
 * no write access to this collection. General announcements support either
 * `translations.tr/en.{title,body}` (recommended) or a single `title/body`
 * plus `language: tr|en`. Optional `targetUserId` sends directly to that
 * user's devices, resolving translations per device language. */
export const sendAnnouncement = onDocumentCreated(
  { document: "announcements/{announcementId}", database: "default" },
  async (event) => {
    const announcement = event.data?.data();
    if (!announcement) return;
    const title = typeof announcement.title === "string" ? announcement.title.trim() : "";
    const body = typeof announcement.body === "string" ? announcement.body.trim() : "";
    const translations = announcement.translations as Record<string, unknown> | undefined;
    const localizedContent = (language: NotificationLanguage): { title: string; body: string } | null => {
      const localized = translations?.[language] as Record<string, unknown> | undefined;
      const localizedTitle = typeof localized?.title === "string" ? localized.title.trim() : "";
      const localizedBody = typeof localized?.body === "string" ? localized.body.trim() : "";
      if (localizedTitle && localizedBody) return { title: localizedTitle, body: localizedBody };
      return title && body ? { title, body } : null;
    };
    if (!localizedContent("tr") && !localizedContent("en")) {
      console.error("announcement-invalid", event.params.announcementId);
      return;
    }
    const data = {
      type: "announcement",
      announcementId: event.params.announcementId,
    };
    if (typeof announcement.targetUserId === "string" && announcement.targetUserId.length > 0) {
      await sendPushToUser(announcement.targetUserId, (language) => {
        const content = localizedContent(language) ?? localizedContent("tr") ?? localizedContent("en")!;
        return { ...content, data };
      });
      return;
    }

    const requestedLanguage = announcement.language === "tr" || announcement.language === "en"
      ? announcement.language as NotificationLanguage
      : null;
    const languages: NotificationLanguage[] = requestedLanguage ? [requestedLanguage] : ["tr", "en"];
    for (const language of languages) {
      const content = localizedContent(language);
      if (!content) continue;
      await getMessaging().send({
        topic: `all_users_${language}`,
        notification: content,
        data: { ...data, language },
        android: { priority: "high", notification: { channelId: "triviameet_notifications" } },
        apns: { payload: { aps: { sound: "default", badge: 1 } } },
      });
    }
  },
);

interface ResetQuizCooldownsRequest {
  quizId: string;
}

interface ResetQuizCooldownsResponse {
  resetCount: number;
}

/**
 * Called after editing an already-published quiz in place (My Quizzes'
 * "Edit" action — `quiz_builder_repository_impl.dart`'s `publishQuiz`
 * updates the same quiz doc rather than creating a new one). Clears
 * `cooldownUntil` on every `failed` attempt against this quiz so those
 * solvers can retry the updated version — per spec, this doesn't otherwise
 * re-surface them (no notification, no Browse re-ranking bump), it just
 * lifts the block `submitQuizAttempt` would otherwise enforce. Attempt
 * count still counts toward the 3-attempt cap; only the cooldown lifts.
 * A separate function (not a client write) because `quizAttempts` isn't
 * client-writable beyond the narrow per-participant read-receipt fields.
 */
export const resetQuizCooldowns = onCall<ResetQuizCooldownsRequest, Promise<ResetQuizCooldownsResponse>>(
  async (request) => {
    const ownerId = request.auth?.uid;
    if (!ownerId) {
      throw new HttpsError("unauthenticated", "Sign in required.");
    }

    const { quizId } = request.data ?? ({} as ResetQuizCooldownsRequest);
    if (typeof quizId !== "string" || quizId.length === 0) {
      throw new HttpsError("invalid-argument", "quizId is required.");
    }

    const quizSnap = await db.collection("quizzes").doc(quizId).get();
    const quiz = quizSnap.data();
    if (!quiz || quiz.ownerId !== ownerId) {
      throw new HttpsError("permission-denied", "not-quiz-owner");
    }

    const failedAttemptsSnap = await db
      .collection("quizAttempts")
      .where("quizId", "==", quizId)
      .where("status", "==", "failed")
      .get();

    if (failedAttemptsSnap.empty) {
      return { resetCount: 0 };
    }

    const batch = db.batch();
    for (const doc of failedAttemptsSnap.docs) {
      batch.update(doc.ref, { cooldownUntil: null });
    }
    await batch.commit();

    return { resetCount: failedAttemptsSnap.size };
  },
);

interface DeleteAccountResponse {
  deletedQuizzes: number;
  deletedAttempts: number;
}

/**
 * Full account deletion — Profile's "Delete account" action. Removes
 * everything this account owns or participates in before deleting the
 * Auth user itself: owned quizzes (+ questions/answers), every
 * `quizAttempts` doc on either side of a match (+ its RTDB chat messages/
 * participants), Storage photos, and the `users/{uid}` doc. Has to be a
 * Cloud Function — `quizAttempts` denies client `delete` entirely (see
 * firestore.rules), and deleting the Auth user via the Admin SDK sidesteps
 * the client SDK's `requires-recent-login` re-auth requirement.
 */
export const deleteAccount = onCall<void, Promise<DeleteAccountResponse>>(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) {
    throw new HttpsError("unauthenticated", "Sign in required.");
  }

  // 1. This user's own quizzes, plus each one's questions/answers.
  const ownedQuizzesSnap = await db.collection("quizzes").where("ownerId", "==", uid).get();
  for (const quizDoc of ownedQuizzesSnap.docs) {
    const [questionsSnap, answersSnap] = await Promise.all([
      quizDoc.ref.collection("questions").get(),
      quizDoc.ref.collection("answers").get(),
    ]);
    const quizBatch = db.batch();
    for (const q of questionsSnap.docs) quizBatch.delete(q.ref);
    for (const a of answersSnap.docs) quizBatch.delete(a.ref);
    quizBatch.delete(quizDoc.ref);
    await quizBatch.commit();
  }

  // 2. Every quizAttempts doc this user is part of, either side, plus its
  // RTDB chat data (chatMessages/chatParticipants are keyed by attemptId).
  const [asSolverSnap, asTargetSnap] = await Promise.all([
    db.collection("quizAttempts").where("solverId", "==", uid).get(),
    db.collection("quizAttempts").where("targetId", "==", uid).get(),
  ]);
  const seenAttemptIds = new Set<string>();
  const attemptDocs = [...asSolverSnap.docs, ...asTargetSnap.docs].filter((doc) => {
    if (seenAttemptIds.has(doc.id)) return false;
    seenAttemptIds.add(doc.id);
    return true;
  });

  // Firestore batches cap at 500 writes — chunk defensively even though a
  // pre-launch account won't realistically approach that.
  for (let i = 0; i < attemptDocs.length; i += 450) {
    const attemptBatch = db.batch();
    for (const doc of attemptDocs.slice(i, i + 450)) attemptBatch.delete(doc.ref);
    await attemptBatch.commit();
  }
  await Promise.all(
    attemptDocs.map((doc) =>
      Promise.all([rtdb.ref(`chatMessages/${doc.id}`).remove(), rtdb.ref(`chatParticipants/${doc.id}`).remove()]),
    ),
  );

  // 3. Storage photos — best-effort, doesn't block account deletion if it
  // fails (an orphaned photo file costs pennies; a stuck deletion doesn't).
  try {
    const [files] = await getStorage().bucket().getFiles({ prefix: `users/${uid}/` });
    await Promise.all(files.map((file) => file.delete()));
  } catch (error) {
    console.error("delete-account: storage cleanup failed", error);
  }

  // 4. The user doc itself.
  await db.collection("users").doc(uid).delete();

  // 5. The Auth user last — everything above still has a valid uid to key
  // off of until this point, and if any earlier step throws, the account
  // itself is left intact for a retry rather than orphaned.
  await getAuth().deleteUser(uid);

  return { deletedQuizzes: ownedQuizzesSnap.size, deletedAttempts: attemptDocs.length };
});

interface UseRetryCreditRequest {
  targetId: string;
}

interface UseRetryCreditResponse {
  attemptVoided: boolean;
}

/**
 * Retry paywall's "Tek Seferlik Hak" — spends one already-purchased
 * `extraRetryCredits` (a generic credit, usable on any locked pair, per
 * product decision — not scoped to one target) to void the caller's most
 * recent `failed` attempt against [targetId], clearing both its cooldown
 * and its contribution to the 3-attempt-per-pair cap in one move. Has to
 * be a Cloud Function: `quizAttempts` denies client delete entirely, and
 * decrementing the credit atomically alongside the void needs a
 * transaction anyway.
 *
 * Also grants +1 `extraQuizCredits` — the client always immediately
 * re-submits this same [targetId] right after a successful call here (see
 * `QuizSolvePage`'s failed-result "Retry" action and the retry paywall),
 * and that resubmission must go through even if the free daily solve cap
 * is otherwise exhausted (product requirement: a paid-for retry can't be
 * blocked by an unrelated limit). Rather than trusting a client-supplied
 * "bypass the cap" flag on `submitQuizAttempt` — which would need its own
 * proof against spoofing — this reuses the cap's *existing*, already-
 * trusted bypass mechanism, so the very next `submitQuizAttempt` call
 * spends this credit automatically if (and only if) the cap is actually
 * hit. If it isn't, the credit is simply banked for next time, same as any
 * other purchased `extraQuizCredits`.
 *
 * When called right after buying a retry-credit pack (screen 5, reached
 * from screen 3), the client's `purchase()` call has already returned
 * successfully by the time this runs, but the credit it grants only lands
 * in Firestore once `revenueCatWebhook` processes RevenueCat's *separate*,
 * asynchronous webhook delivery — normally near-instant, but not
 * guaranteed to have arrived yet. [_waitForRetryCredit] tolerates that
 * short race with a brief poll before giving up, rather than failing a
 * purchase that, from the user's perspective, just succeeded.
 */
export const useRetryCredit = onCall<UseRetryCreditRequest, Promise<UseRetryCreditResponse>>(async (request) => {
  const solverId = request.auth?.uid;
  if (!solverId) {
    throw new HttpsError("unauthenticated", "Sign in required.");
  }

  const { targetId } = request.data ?? ({} as UseRetryCreditRequest);
  if (typeof targetId !== "string" || targetId.length === 0) {
    throw new HttpsError("invalid-argument", "targetId is required.");
  }

  const solverRef = db.collection("users").doc(solverId);
  const blockedQuery = db
    .collection("quizAttempts")
    .where("solverId", "==", solverId)
    .where("targetId", "==", targetId)
    .where("status", "==", "failed")
    .orderBy("createdAt", "desc")
    .limit(1);

  const hasCredit = await _waitForRetryCredit(solverRef);
  if (!hasCredit) {
    throw new HttpsError("failed-precondition", "no-retry-credit");
  }

  await db.runTransaction(async (tx: Transaction) => {
    const [solverSnap, blockedSnap] = await Promise.all([tx.get(solverRef), tx.get(blockedQuery)]);

    const credits = (solverSnap.data()?.extraRetryCredits as number | undefined) ?? 0;
    if (credits <= 0) {
      throw new HttpsError("failed-precondition", "no-retry-credit");
    }
    if (blockedSnap.empty) {
      throw new HttpsError("failed-precondition", "no-blocked-attempt");
    }

    tx.update(solverRef, {
      extraRetryCredits: FieldValue.increment(-1),
      extraQuizCredits: FieldValue.increment(1),
    });
    tx.delete(blockedSnap.docs[0].ref);
  });

  return { attemptVoided: true };
});

/**
 * Polls `extraRetryCredits` for up to ~4s (6 attempts, 700ms apart) before
 * reporting "no credit" — see the doc comment on `useRetryCredit` above for
 * why: it can legitimately still be zero for a moment right after a
 * successful purchase, while `revenueCatWebhook`'s async delivery catches
 * up. The actual spend below still re-checks inside its own transaction
 * regardless, so this is purely about not rejecting too early.
 */
async function _waitForRetryCredit(
  solverRef: FirebaseFirestore.DocumentReference,
  attempts = 6,
  delayMs = 700,
): Promise<boolean> {
  for (let attempt = 0; attempt < attempts; attempt++) {
    const snap = await solverRef.get();
    const credits = (snap.data()?.extraRetryCredits as number | undefined) ?? 0;
    if (credits > 0) return true;
    if (attempt < attempts - 1) {
      await new Promise((resolve) => setTimeout(resolve, delayMs));
    }
  }
  return false;
}

interface RevenueCatWebhookEvent {
  id?: string;
  type?: string;
  app_user_id?: string;
  product_id?: string;
  entitlement_ids?: string[];
}

/**
 * Receives RevenueCat's server-to-server webhook — the *only* place
 * `isPremium`/`extraQuizCredits`/`extraRetryCredits` are ever granted.
 * `firestore.rules` denies the client write path for those three fields
 * entirely (see `PremiumRepositoryImpl`'s security-model doc on the client
 * side), so this function is what actually turns a real, store-confirmed
 * purchase into premium access or credits.
 *
 * **Setup** (not done by this code — dashboard + CLI steps):
 * 1. Pick a secret string and set it as this function's
 *    `REVENUECAT_WEBHOOK_AUTH_HEADER` secret:
 *    `firebase functions:secrets:set REVENUECAT_WEBHOOK_AUTH_HEADER`.
 * 2. In the RevenueCat dashboard → Project settings → Integrations →
 *    Webhooks, add this function's deployed URL, and set "Authorization
 *    header value" to the *exact same* string — RevenueCat sends it
 *    verbatim in every webhook request's `Authorization` header, which is
 *    what's checked below before trusting anything in the body.
 *
 * Idempotent via `revenueCatEvents/{event.id}`: RevenueCat retries
 * undelivered webhooks, and the same purchase can also surface across more
 * than one related event, so every grant happens inside a transaction that
 * first checks "have I already processed this exact event id".
 */
export const revenueCatWebhook = onRequest({ secrets: [revenueCatWebhookAuthHeader] }, async (req, res) => {
  const expected = revenueCatWebhookAuthHeader.value();
  const authHeader = req.get("Authorization") ?? "";
  if (!expected || authHeader !== expected) {
    res.status(401).send("unauthorized");
    return;
  }

  const event = (req.body?.event ?? {}) as RevenueCatWebhookEvent;
  const eventId = event.id;
  const uid = event.app_user_id;
  if (!eventId || !uid) {
    // The dashboard's "send test event" ping and any malformed payload
    // land here — 200 so RevenueCat doesn't keep retrying something that
    // will never resolve into a grant.
    res.status(200).send("ignored");
    return;
  }

  await db.runTransaction(async (tx: Transaction) => {
    const eventRef = db.collection("revenueCatEvents").doc(eventId);
    const eventSnap = await tx.get(eventRef);
    if (eventSnap.exists) return;
    tx.set(eventRef, {
      type: event.type ?? null,
      productId: event.product_id ?? null,
      appUserId: uid,
      processedAt: FieldValue.serverTimestamp(),
    });

    const userRef = db.collection("users").doc(uid);
    const productId = event.product_id;
    const entitlementIds = event.entitlement_ids ?? [];
    const eventType = event.type ?? "";

    // Recorded on every event, independent of the grant/revoke branches
    // below — lets support/debugging look up "what does RevenueCat think
    // this user's id is" directly on their doc instead of digging through
    // `revenueCatEvents`. Expected to equal `uid` itself (see
    // `PurchasesService.logIn`, which aliases the RevenueCat subscriber to
    // the Firebase uid on sign-in) — storing it explicitly is mostly a
    // confirmation that the aliasing actually took effect for this event.
    tx.set(userRef, { revenueCatAppUserId: uid }, { merge: true });

    if (productId && QUIZ_CREDIT_QUANTITIES[productId] && GRANTING_EVENT_TYPES.has(eventType)) {
      tx.set(userRef, { extraQuizCredits: FieldValue.increment(QUIZ_CREDIT_QUANTITIES[productId]) }, { merge: true });
    } else if (productId && RETRY_CREDIT_QUANTITIES[productId] && GRANTING_EVENT_TYPES.has(eventType)) {
      tx.set(userRef, { extraRetryCredits: FieldValue.increment(RETRY_CREDIT_QUANTITIES[productId]) }, { merge: true });
    } else if (entitlementIds.includes(PREMIUM_ENTITLEMENT_ID)) {
      if (GRANTING_EVENT_TYPES.has(eventType)) {
        tx.set(userRef, { isPremium: true }, { merge: true });
      } else if (REVOKING_EVENT_TYPES.has(eventType)) {
        tx.set(userRef, { isPremium: false }, { merge: true });
      }
    }
  });

  res.status(200).send("ok");
});

// ---------------------------------------------------------------------------
// joinWaitingList
// ---------------------------------------------------------------------------

/** Exact origins the pre-launch landing page is served from. */
const WAITING_LIST_ALLOWED_ORIGINS = new Set(["https://triviameet.com", "https://www.triviameet.com"]);

/**
 * Per-IP cap, tracked in `waitingListRateLimits/{ip}` — there's no signed-in
 * user to key a rate limit off of, since this endpoint is intentionally
 * unauthenticated.
 */
const WAITING_LIST_RATE_LIMIT_WINDOW_MS = 15 * 60 * 1000;
const WAITING_LIST_RATE_LIMIT_MAX_REQUESTS = 5;

const WAITING_LIST_EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
/** dd.mm.yy, matching the landing page's date input exactly. */
const WAITING_LIST_DATE_OF_BIRTH_REGEX = /^\d{2}\.\d{2}\.\d{2}$/;

function isNonEmptyString(value: unknown, maxLength: number): value is string {
  return typeof value === "string" && value.trim().length > 0 && value.trim().length <= maxLength;
}

/**
 * Returns the request's origin if it's the landing page, checking the
 * `Origin` header first and falling back to `Referer` (some same-origin
 * form submissions omit `Origin`). Returns `null` for everything else,
 * which the caller treats as "reject".
 */
function allowedWaitingListOrigin(req: { get(name: string): string | undefined }): string | null {
  const origin = req.get("origin");
  if (origin && WAITING_LIST_ALLOWED_ORIGINS.has(origin)) return origin;

  const referer = req.get("referer");
  if (referer) {
    try {
      const refererOrigin = new URL(referer).origin;
      if (WAITING_LIST_ALLOWED_ORIGINS.has(refererOrigin)) return refererOrigin;
    } catch {
      // Malformed Referer — fall through and reject below.
    }
  }
  return null;
}

/**
 * Fixed-window rate limit: up to [WAITING_LIST_RATE_LIMIT_MAX_REQUESTS]
 * submissions per IP per [WAITING_LIST_RATE_LIMIT_WINDOW_MS]. Runs in a
 * transaction so concurrent requests from the same IP can't race past the
 * cap.
 */
async function withinWaitingListRateLimit(ip: string): Promise<boolean> {
  const ref = db.collection("waitingListRateLimits").doc(ip.replace(/\//g, "_"));
  return db.runTransaction(async (tx: Transaction) => {
    const snap = await tx.get(ref);
    const now = Date.now();
    if (!snap.exists) {
      tx.set(ref, { count: 1, windowStart: Timestamp.fromMillis(now) });
      return true;
    }
    const data = snap.data() as { count: number; windowStart: Timestamp };
    if (now - data.windowStart.toMillis() > WAITING_LIST_RATE_LIMIT_WINDOW_MS) {
      tx.set(ref, { count: 1, windowStart: Timestamp.fromMillis(now) });
      return true;
    }
    if (data.count >= WAITING_LIST_RATE_LIMIT_MAX_REQUESTS) {
      return false;
    }
    tx.update(ref, { count: FieldValue.increment(1) });
    return true;
  });
}

/**
 * Adds one signup to `waitingList` for the pre-launch landing page at
 * triviameet.com. Deliberately unauthenticated (there's no account yet at
 * this point in the funnel), so abuse control instead comes from two
 * layers: an origin/referer allowlist restricting callers to the
 * triviameet.com landing page itself, and a per-IP rate limit. Neither is
 * airtight against a determined attacker forging headers directly (no
 * browser enforces those for non-browser clients), but together they stop
 * casual scripted spam without requiring App Check or an account.
 */
export const joinWaitingList = onRequest(async (req, res) => {
  const allowedOrigin = allowedWaitingListOrigin(req);

  // CORS preflight: browsers send this first because the real request has
  // a JSON body. Only echo back the allow-origin header when the origin is
  // actually allowlisted, so a disallowed origin's preflight fails in the
  // browser itself; the POST handler below is the authoritative gate
  // either way.
  if (req.method === "OPTIONS") {
    if (allowedOrigin) {
      res.set("Access-Control-Allow-Origin", allowedOrigin);
      res.set("Access-Control-Allow-Methods", "POST");
      res.set("Access-Control-Allow-Headers", "Content-Type");
      res.set("Access-Control-Max-Age", "3600");
    }
    res.status(204).send("");
    return;
  }

  if (allowedOrigin) {
    res.set("Access-Control-Allow-Origin", allowedOrigin);
  }

  if (req.method !== "POST") {
    res.status(405).send("method-not-allowed");
    return;
  }

  if (!allowedOrigin) {
    res.status(403).send("forbidden-origin");
    return;
  }

  const ip = req.get("x-forwarded-for")?.split(",")[0]?.trim() || req.ip || "unknown";
  if (!(await withinWaitingListRateLimit(ip))) {
    res.status(429).send("too-many-requests");
    return;
  }

  const body = (req.body ?? {}) as Record<string, unknown>;
  const fullName = typeof body.fullName === "string" ? body.fullName.trim() : "";
  const email = typeof body.email === "string" ? body.email.trim().toLowerCase() : "";
  const dateOfBirth = typeof body.dateOfBirth === "string" ? body.dateOfBirth.trim() : "";
  const city = typeof body.city === "string" ? body.city.trim() : "";
  const university = typeof body.university === "string" ? body.university.trim() : "";
  const gender = typeof body.gender === "string" ? body.gender.trim() : "";
  const interestedIn = typeof body.interestedIn === "string" ? body.interestedIn.trim() : "";

  if (
    !isNonEmptyString(fullName, 200) ||
    !WAITING_LIST_EMAIL_REGEX.test(email) ||
    !WAITING_LIST_DATE_OF_BIRTH_REGEX.test(dateOfBirth) ||
    !isNonEmptyString(city, 200) ||
    !isNonEmptyString(university, 200) ||
    !isNonEmptyString(gender, 100) ||
    !isNonEmptyString(interestedIn, 100)
  ) {
    res.status(400).send("invalid-request");
    return;
  }

  try {
    await db.collection("waitingList").add({
      fullName,
      email,
      dateOfBirth,
      city,
      university,
      gender,
      interestedIn,
      ip,
      createdAt: FieldValue.serverTimestamp(),
    });
    res.status(200).json({ ok: true });
  } catch (error) {
    console.error("join-waiting-list-failed", error);
    res.status(500).send("internal-error");
  }
});
