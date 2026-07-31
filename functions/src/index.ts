import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getDatabase, ServerValue } from "firebase-admin/database";
import { FieldValue, getFirestore, Timestamp, Transaction } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { HttpsError, onCall } from "firebase-functions/v2/https";

initializeApp();

// The project uses a non-default, named Firestore database — see
// lib/services/firestore_paths.dart on the client side, which reads/writes
// against the same "default"-named (not (default)) database.
const db = getFirestore("default");

// Chat *message content* lives in Realtime Database (not Firestore) —
// moved here 2026-08-02 to avoid Firestore's per-doc-per-listener read
// billing for a high-frequency, small-payload workload; RTDB bills
// bandwidth instead, which fits chat better. Thread *metadata*
// (firstMessageAt/repliedAt/lastMessage*/bucket state) stays on the
// Firestore `quizAttempts` doc — that's low-frequency and Firestore's
// live-query model is the right fit for it. This is the project's default
// (and only) RTDB instance, so no explicit URL/instance targeting needed.
const rtdb = getDatabase();

const MAX_ATTEMPTS_PER_PAIR = 3;
const PENDING_REPLY_EXPIRY_MS = 15 * 24 * 60 * 60 * 1000; // 15 days
const COOLDOWN_MS = 45 * 24 * 60 * 60 * 1000; // ~1.5 months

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

    const result = await db.runTransaction(async (tx: Transaction) => {
      const [priorSnap, reverseMatchSnap] = await Promise.all([tx.get(attemptsQuery), tx.get(reverseMatchQuery)]);
      if (!reverseMatchSnap.empty) {
        throw new HttpsError("failed-precondition", "already-matched");
      }
      const now = Timestamp.now();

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
        // already-matched exclusion.
        firstMessageAt: null,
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
    }

    return result;
  },
);

interface SendChatMessageRequest {
  attemptId: string;
  text: string;
}

interface SendChatMessageResponse {
  messageId: string;
}

const MAX_MESSAGE_LENGTH = 2000;

/**
 * The only way a chat message ever gets written — enforces the asymmetric
 * "first touch" flow: the solver may send exactly one message before the
 * target has replied (the opening message), then must wait; the target has
 * no such restriction once that first message exists. This can't be a
 * Firestore rule alone since it needs to read/update sibling state
 * (`firstMessageAt`/`repliedAt` on the parent `quizAttempts` doc) alongside
 * the message write, atomically.
 */
export const sendChatMessage = onCall<SendChatMessageRequest, Promise<SendChatMessageResponse>>(async (request) => {
  const callerId = request.auth?.uid;
  if (!callerId) {
    throw new HttpsError("unauthenticated", "Sign in required.");
  }

  const { attemptId, text } = request.data ?? ({} as SendChatMessageRequest);
  if (typeof attemptId !== "string" || attemptId.length === 0) {
    throw new HttpsError("invalid-argument", "attemptId is required.");
  }
  const trimmed = typeof text === "string" ? text.trim() : "";
  if (trimmed.length === 0 || trimmed.length > MAX_MESSAGE_LENGTH) {
    throw new HttpsError("invalid-argument", "text must be 1-2000 characters.");
  }

  const attemptRef = db.collection("quizAttempts").doc(attemptId);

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

    const isSolver = callerId === attempt.solverId;
    const update: Record<string, unknown> = {
      lastMessageText: trimmed,
      lastMessageSenderId: callerId,
      lastMessageAt: FieldValue.serverTimestamp(),
    };

    if (isSolver) {
      if (!attempt.firstMessageAt) {
        update.firstMessageAt = FieldValue.serverTimestamp();
      } else if (!attempt.repliedAt) {
        throw new HttpsError("failed-precondition", "waiting-for-reply");
      }
    } else {
      if (!attempt.firstMessageAt) {
        // Shouldn't be reachable from the UI (target has nothing to see
        // until the solver's first message exists) — guarded regardless.
        throw new HttpsError("failed-precondition", "no-message-yet");
      }
      if (!attempt.repliedAt) {
        update.repliedAt = FieldValue.serverTimestamp();
      }
    }

    tx.update(attemptRef, update);
  });

  const messageRef = rtdb.ref(`chatMessages/${attemptId}`).push();
  await messageRef.set({ senderId: callerId, text: trimmed, createdAt: ServerValue.TIMESTAMP });

  return { messageId: messageRef.key as string };
});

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
