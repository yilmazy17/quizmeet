import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:firebase_database/firebase_database.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/friendly_error.dart';
import '../../../../core/utils/result.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/cloud_functions_service.dart';
import '../../../../services/firestore_paths.dart';
import '../../../browse/data/browse_candidate_mapper.dart';
import '../../domain/entities/chat_bucket.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_message_page.dart';
import '../../domain/entities/chat_quote.dart';
import '../../domain/entities/chat_thread_detail.dart';
import '../../domain/entities/chat_thread_summary.dart';
import '../../domain/entities/quiz_review.dart';
import '../../domain/repositories/chat_repository.dart';
import '../chat_local_cache_service.dart';

class ChatRepositoryImpl implements ChatRepository {
  static const _messagePageSize = 30;
  ChatRepositoryImpl({
    required AuthService authService,
    required ChatLocalCacheService localCache,
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
    FirebaseDatabase? database,
  }) : _authService = authService,
       _localCache = localCache,
       _firestore = firestore ?? FirestorePaths.instance,
       _functions = functions ?? CloudFunctionsService.instance,
       _database = database ?? FirebaseDatabase.instance;

  final AuthService _authService;
  final ChatLocalCacheService _localCache;
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;
  final FirebaseDatabase _database;

  /// In-memory, keyed by attemptId — this repository is a lazy singleton
  /// (see `chat_injector.dart`), so it outlives `ChatThreadBloc`, which is
  /// recreated every time a thread is reopened. Checked before the disk
  /// cache (`_localCache.readQuizReview`), which in turn is checked before
  /// `getMatchedQuizReview` — both layers exist because a hit here avoids
  /// even the (synchronous but non-trivial) JSON decode disk reads do.
  /// Safe to cache forever, in memory or on disk: `quizAttempts.quizId` is
  /// set once when the attempt is created and never changes afterward, so
  /// the reviewed quiz can't drift even if either side later publishes a
  /// new active quiz.
  final _quizReviewCache = <String, QuizReview>{};

  @override
  Future<Result<List<ChatThreadSummary>>> fetchThreads() async {
    try {
      final uid = _authService.currentUser!.uid;
      final attempts = _firestore.collection(FirestorePaths.quizAttempts);

      final solverSnap = await attempts
          .where('solverId', isEqualTo: uid)
          .where('passed', isEqualTo: true)
          .where('status', isEqualTo: 'pendingReply')
          .get();
      final targetSnap = await attempts
          .where('targetId', isEqualTo: uid)
          .where('passed', isEqualTo: true)
          .where('status', isEqualTo: 'pendingReply')
          .get();

      // Both roles show up immediately, even before anyone's sent a
      // message — a target should see who solved their quiz right away
      // (as [ChatBucket.firstTouch], same as the solver sees them), not
      // only once a message exists.
      final relevantDocs = [
        ...solverSnap.docs.map((d) => (doc: d, isSolver: true)),
        ...targetSnap.docs.map((d) => (doc: d, isSolver: false)),
      ];

      final counterpartyIds = relevantDocs
          .map(
            (e) => e.isSolver
                ? e.doc.data()['targetId'] as String
                : e.doc.data()['solverId'] as String,
          )
          .toSet();
      final counterpartyDocs = await Future.wait(
        counterpartyIds.map(
          (id) => FirestorePaths.userDoc(_firestore, id).get(),
        ),
      );
      final counterpartyById = {
        for (final snap in counterpartyDocs)
          if (snap.data() != null) snap.id: snap.data()!,
      };

      final threads = <ChatThreadSummary>[];
      for (final entry in relevantDocs) {
        final data = entry.doc.data();
        final counterpartyId = entry.isSolver
            ? data['targetId'] as String
            : data['solverId'] as String;
        final counterpartyData = counterpartyById[counterpartyId];
        if (counterpartyData == null) continue;

        final bucket = _bucketFor(
          viewerUid: uid,
          openedById: data['openedById'] as String?,
          repliedAt: data['repliedAt'] as Timestamp?,
        );

        final lastMessageAt = data['lastMessageAt'] as Timestamp?;
        final createdAt = data['createdAt'] as Timestamp?;
        final lastMessageSenderId = data['lastMessageSenderId'] as String?;
        final ownReadAt =
            (entry.isSolver ? data['solverReadAt'] : data['targetReadAt'])
                as Timestamp?;
        final isUnread =
            lastMessageSenderId != null &&
            lastMessageSenderId != uid &&
            (ownReadAt == null ||
                (lastMessageAt != null &&
                    lastMessageAt.compareTo(ownReadAt) > 0));

        final counterparty = mapUserDocToBrowseCandidate(
          uid: counterpartyId,
          data: counterpartyData,
          commonCategoryCount: 0,
          categoryIds: const [],
          activeQuizId: counterpartyData['activeQuizId'] as String? ?? '',
        );

        threads.add(
          ChatThreadSummary(
            attemptId: entry.doc.id,
            counterpartyUid: counterpartyId,
            counterpartyDisplayName: counterparty.displayName,
            counterpartyMainPhotoUrl: counterparty.mainPhotoUrl,
            bucket: bucket,
            isSolver: entry.isSolver,
            updatedAt: (lastMessageAt ?? createdAt)?.toDate() ?? DateTime.now(),
            isUnread: isUnread,
            lastMessageText: data['lastMessageText'] as String?,
          ),
        );
      }

      threads.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return Ok(threads);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'fetch-threads',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'fetch-threads-failed'));
    }
  }

  @override
  Stream<Result<List<ChatThreadSummary>>> watchThreads() {
    final controller = StreamController<Result<List<ChatThreadSummary>>>();
    final uid = _authService.currentUser!.uid;
    final attempts = _firestore.collection(FirestorePaths.quizAttempts);

    Future<void> reload() async {
      final result = await fetchThreads();
      if (!controller.isClosed) controller.add(result);
    }

    void onError(Object e, StackTrace st) {
      final signedOutPermissionError =
          _authService.currentUser == null &&
          e is FirebaseException &&
          e.code == 'permission-denied';
      if (signedOutPermissionError) {
        if (!controller.isClosed) {
          controller.close();
        }
        return;
      }
      if (!controller.isClosed) {
        controller.add(
          Err(FriendlyError.from(e, st, context: 'watch-threads')),
        );
      }
    }

    // Two separate listeners (solver-role matches, target-role matches) —
    // either changing (a new match, a message sent, a reply arriving)
    // triggers a full reload via `fetchThreads` rather than trying to patch
    // just the one changed doc, which keeps this in lockstep with that
    // method's bucketing/unread logic instead of duplicating it.
    final solverSub = attempts
        .where('solverId', isEqualTo: uid)
        .where('passed', isEqualTo: true)
        .where('status', isEqualTo: 'pendingReply')
        .snapshots()
        .listen((_) => reload(), onError: onError);
    final targetSub = attempts
        .where('targetId', isEqualTo: uid)
        .where('passed', isEqualTo: true)
        .where('status', isEqualTo: 'pendingReply')
        .snapshots()
        .listen((_) => reload(), onError: onError);

    controller.onCancel = () async {
      await solverSub.cancel();
      await targetSub.cancel();
    };
    return controller.stream;
  }

  @override
  Stream<Result<ChatThreadDetail>> watchThreadDetail(String attemptId) {
    final controller = StreamController<Result<ChatThreadDetail>>();
    final uid = _authService.currentUser!.uid;

    final subscription = _firestore
        .collection(FirestorePaths.quizAttempts)
        .doc(attemptId)
        .snapshots()
        .listen(
          (snapshot) async {
            try {
              final data = snapshot.data();
              if (data == null) {
                if (!controller.isClosed)
                  controller.add(
                    const Err(NotFoundFailure('attempt-not-found')),
                  );
                return;
              }

              final solverId = data['solverId'] as String;
              final targetId = data['targetId'] as String;
              final isSolver = uid == solverId;
              final counterpartyId = isSolver ? targetId : solverId;

              final ownSnapshot = await FirestorePaths.userDoc(
                _firestore,
                uid,
              ).get();
              final ownCategoryIds =
                  (ownSnapshot.data()?['activeQuizCategoryIds']
                              as List<dynamic>? ??
                          const [])
                      .map((e) => e.toString())
                      .toSet();

              final counterpartySnapshot = await FirestorePaths.userDoc(
                _firestore,
                counterpartyId,
              ).get();
              final counterpartyData = counterpartySnapshot.data();
              if (counterpartyData == null) {
                if (!controller.isClosed)
                  controller.add(
                    const Err(NotFoundFailure('counterparty-not-found')),
                  );
                return;
              }
              final counterpartyCategoryIds =
                  (counterpartyData['activeQuizCategoryIds']
                              as List<dynamic>? ??
                          const [])
                      .map((e) => e.toString())
                      .toList();

              final counterparty = mapUserDocToBrowseCandidate(
                uid: counterpartyId,
                data: counterpartyData,
                commonCategoryCount: ownCategoryIds
                    .intersection(counterpartyCategoryIds.toSet())
                    .length,
                categoryIds: counterpartyCategoryIds,
                activeQuizId: counterpartyData['activeQuizId'] as String? ?? '',
              );

              final bucket = _bucketFor(
                viewerUid: uid,
                openedById: data['openedById'] as String?,
                repliedAt: data['repliedAt'] as Timestamp?,
              );

              final detail = ChatThreadDetail(
                attemptId: attemptId,
                isSolver: isSolver,
                bucket: bucket,
                counterparty: counterparty,
              );
              // Fire-and-forget — next time this thread opens (even after
              // an app restart), `readCachedThreadDetail` has something to
              // paint before this live listener's first snapshot arrives.
              unawaited(_localCache.writeThreadDetail(attemptId, detail));

              if (!controller.isClosed) {
                controller.add(Ok(detail));
              }
            } catch (e, st) {
              if (!controller.isClosed)
                controller.add(
                  Err(
                    FriendlyError.from(e, st, context: 'watch-thread-detail'),
                  ),
                );
            }
          },
          onError: (Object e, StackTrace st) {
            final signedOutPermissionError =
                _authService.currentUser == null &&
                e is FirebaseException &&
                e.code == 'permission-denied';
            if (signedOutPermissionError) {
              if (!controller.isClosed) controller.close();
              return;
            }
            if (!controller.isClosed) {
              controller.add(
                Err(FriendlyError.from(e, st, context: 'watch-thread-detail')),
              );
            }
          },
        );

    controller.onCancel = subscription.cancel;
    return controller.stream;
  }

  @override
  Stream<Result<ChatMessagePage>> watchMessages(String attemptId) {
    // Message content lives in Realtime Database, not Firestore — see the
    // note on `rtdb` in `functions/src/index.ts`. `chatMessages/{attemptId}`
    // only exists once `chatParticipants/{attemptId}` has been written
    // (by `submitQuizAttempt` on a pass), which is also what the RTDB rules
    // check to authorize this read.
    final controller = StreamController<Result<ChatMessagePage>>();
    final subscription = _database
        .ref('chatMessages/$attemptId')
        .orderByChild('createdAt')
        .limitToLast(_messagePageSize + 1)
        .onValue
        .listen(
          (event) {
            final messages = _messagesFromSnapshot(event.snapshot);
            final hasMore = messages.length > _messagePageSize;
            final visible = hasMore
                ? messages.sublist(messages.length - _messagePageSize)
                : messages;
            // Fire-and-forget — `writeMessages` keeps only the most recent
            // 20 of these, so next time this thread opens (even after an
            // app restart), `readCachedMessages` has something to paint
            // before this live listener's first snapshot arrives.
            unawaited(_localCache.writeMessages(attemptId, visible));
            if (!controller.isClosed) {
              controller.add(
                Ok(ChatMessagePage(messages: visible, hasMore: hasMore)),
              );
            }
          },
          onError: (Object e, StackTrace st) {
            if (!controller.isClosed)
              controller.add(
                Err(FriendlyError.from(e, st, context: 'watch-messages')),
              );
          },
        );
    controller.onCancel = subscription.cancel;
    return controller.stream;
  }

  @override
  Future<Result<ChatMessagePage>> loadOlderMessages({
    required String attemptId,
    required ChatMessage before,
  }) async {
    try {
      final beforeMs = before.createdAt?.millisecondsSinceEpoch;
      if (beforeMs == null) {
        return const Ok(ChatMessagePage(messages: [], hasMore: false));
      }
      final snapshot = await _database
          .ref('chatMessages/$attemptId')
          .orderByChild('createdAt')
          .endBefore(beforeMs, key: before.id)
          .limitToLast(_messagePageSize + 1)
          .get();
      final messages = _messagesFromSnapshot(snapshot);
      final hasMore = messages.length > _messagePageSize;
      return Ok(
        ChatMessagePage(
          messages: hasMore
              ? messages.sublist(messages.length - _messagePageSize)
              : messages,
          hasMore: hasMore,
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'load-older-messages'));
    }
  }

  List<ChatMessage> _messagesFromSnapshot(DataSnapshot snapshot) {
    final messages = <ChatMessage>[];
    for (final child in snapshot.children) {
      final value = child.value;
      if (value is! Map) continue;
      final createdAtMs = (value['createdAt'] as num?)?.toInt();
      messages.add(
        ChatMessage(
          id: child.key!,
          senderId: value['senderId'] as String,
          text: value['text'] as String,
          createdAt: createdAtMs == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(createdAtMs),
          quote: _quoteFromRaw(value['quote']),
        ),
      );
    }
    messages.sort((a, b) {
      final timeComparison = (a.createdAt ?? DateTime(0)).compareTo(
        b.createdAt ?? DateTime(0),
      );
      return timeComparison != 0 ? timeComparison : a.id.compareTo(b.id);
    });
    return messages;
  }

  ChatQuote? _quoteFromRaw(Object? raw) {
    if (raw is! Map) return null;
    final kindRaw = raw['kind'];
    final kind = kindRaw == 'question'
        ? ChatQuoteKind.question
        : kindRaw == 'message'
        ? ChatQuoteKind.message
        : null;
    final text = raw['text'] as String?;
    if (kind == null || text == null || text.isEmpty) return null;
    return ChatQuote(
      kind: kind,
      text: text,
      senderId: raw['senderId'] as String?,
      sourceId: raw['sourceId'] as String?,
    );
  }

  @override
  Future<Result<void>> sendMessage({
    required String attemptId,
    required String text,
    ChatQuote? quote,
  }) async {
    try {
      final callable = _functions.httpsCallable('sendChatMessage');
      await callable.call<Map<String, dynamic>>({
        'attemptId': attemptId,
        'text': text,
        if (quote != null)
          'quote': {
            'kind': quote.kind == ChatQuoteKind.question
                ? 'question'
                : 'message',
            'text': quote.text,
            if (quote.senderId != null) 'senderId': quote.senderId,
            if (quote.sourceId != null) 'sourceId': quote.sourceId,
          },
      });
      return const Ok(null);
    } on FirebaseFunctionsException catch (e, st) {
      final code = e.message ?? e.code;
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'send-chat-message',
          fallback: BusinessRuleFailure(code),
        ),
      );
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'send-chat-message-failed'),
      );
    }
  }

  @override
  Future<Result<void>> markThreadRead(String attemptId) async {
    try {
      final uid = _authService.currentUser!.uid;
      final ref = _firestore
          .collection(FirestorePaths.quizAttempts)
          .doc(attemptId);
      final snapshot = await ref.get();
      final data = snapshot.data();
      if (data == null) return const Ok(null);
      final field = uid == data['solverId'] ? 'solverReadAt' : 'targetReadAt';
      await ref.update({field: FieldValue.serverTimestamp()});
      return const Ok(null);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'mark-thread-read',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'mark-thread-read-failed'));
    }
  }

  @override
  Future<Result<void>> unmatch(String attemptId) async {
    try {
      final callable = _functions.httpsCallable('unmatchUser');
      await callable.call<Map<String, dynamic>>({'attemptId': attemptId});
      return const Ok(null);
    } on FirebaseFunctionsException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'unmatch-user',
          fallback: BusinessRuleFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'unmatch-user-failed'));
    }
  }

  @override
  Future<Result<QuizReview>> fetchQuizReview(String attemptId) async {
    final memoryHit = _quizReviewCache[attemptId];
    if (memoryHit != null) return Ok(memoryHit);

    final diskHit = _localCache.readQuizReview(attemptId);
    if (diskHit != null) {
      _quizReviewCache[attemptId] = diskHit;
      return Ok(diskHit);
    }

    try {
      final callable = _functions.httpsCallable('getMatchedQuizReview');
      final response = await callable.call<Map<String, dynamic>>({
        'attemptId': attemptId,
      });
      final data = response.data;
      final questions = (data['questions'] as List<dynamic>)
          .map(
            (raw) => QuizReviewQuestion(
              questionId: raw['questionId'] as String,
              categoryId: raw['categoryId'] as String,
              subcategoryId: raw['subcategoryId'] as String?,
              questionText: raw['questionText'] as String,
              options: (raw['options'] as List<dynamic>)
                  .map((o) => o.toString())
                  .toList(),
              correctOptionIndex: (raw['correctOptionIndex'] as num).toInt(),
            ),
          )
          .toList();
      final review = QuizReview(
        quizId: data['quizId'] as String,
        questions: questions,
      );
      _quizReviewCache[attemptId] = review;
      unawaited(_localCache.writeQuizReview(attemptId, review));
      return Ok(review);
    } on FirebaseFunctionsException catch (e, st) {
      final code = e.message ?? e.code;
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'get-matched-quiz-review',
          fallback: BusinessRuleFailure(code),
        ),
      );
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'get-matched-quiz-review-failed'),
      );
    }
  }

  ChatBucket _bucketFor({
    required String viewerUid,
    String? openedById,
    Timestamp? repliedAt,
  }) {
    if (openedById == null) return ChatBucket.firstTouch;
    if (repliedAt != null) return ChatBucket.chat;
    return openedById == viewerUid
        ? ChatBucket.firstTouchPending
        : ChatBucket.incomingFirstTouch;
  }

  @override
  ChatThreadDetail? readCachedThreadDetail(String attemptId) =>
      _localCache.readThreadDetail(attemptId);

  @override
  List<ChatMessage> readCachedMessages(String attemptId) =>
      _localCache.readMessages(attemptId);
}
