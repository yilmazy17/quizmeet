import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../browse/domain/entities/browse_candidate.dart';
import '../../onboarding/domain/entities/extended_info_options.dart';
import '../domain/entities/chat_bucket.dart';
import '../domain/entities/chat_message.dart';
import '../domain/entities/chat_quote.dart';
import '../domain/entities/chat_thread_detail.dart';
import '../domain/entities/quiz_review.dart';

/// On-disk cache for what a chat thread needs to paint instantly on open,
/// before any network/live-listener data has arrived — keyed by
/// `attemptId`, since each thread's cached data is independent. Best
/// effort throughout: a missing or unparsable entry (e.g. after a schema
/// change between app versions) just reads back as "not cached" rather
/// than throwing, since this is only ever a faster/offline-friendly path
/// to data that a live source can also supply.
///
/// - Quiz review: written once and never invalidated — the reviewed quiz
///   is immutable once a match exists (see `ChatRepositoryImpl`'s
///   `_quizReviewCache` doc comment), so a disk hit means
///   `getMatchedQuizReview` never has to be called again for that thread,
///   even across app restarts.
/// - Messages: the last [_maxCachedMessages] only, rewritten every time a
///   fresh page arrives from the live `watchMessages` stream — purely a
///   "paint something before Firebase responds" cache, not a substitute
///   for the live listener, which keeps driving real updates.
/// - Thread detail: same "paint before the live listener resolves" idea,
///   rewritten on every `watchThreadDetail` snapshot.
class ChatLocalCacheService {
  ChatLocalCacheService(this._prefs);

  final SharedPreferences _prefs;

  static const _maxCachedMessages = 20;

  String _quizReviewKey(String attemptId) => 'chat_quiz_review_$attemptId';
  String _messagesKey(String attemptId) => 'chat_messages_$attemptId';
  String _threadDetailKey(String attemptId) => 'chat_thread_detail_$attemptId';

  QuizReview? readQuizReview(String attemptId) {
    final raw = _prefs.getString(_quizReviewKey(attemptId));
    if (raw == null) return null;
    try {
      return _quizReviewFromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeQuizReview(String attemptId, QuizReview review) =>
      _prefs.setString(
        _quizReviewKey(attemptId),
        jsonEncode(_quizReviewToJson(review)),
      );

  List<ChatMessage> readMessages(String attemptId) {
    final raw = _prefs.getString(_messagesKey(attemptId));
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => _chatMessageFromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> writeMessages(String attemptId, List<ChatMessage> messages) {
    final trimmed = messages.length > _maxCachedMessages
        ? messages.sublist(messages.length - _maxCachedMessages)
        : messages;
    return _prefs.setString(
      _messagesKey(attemptId),
      jsonEncode(trimmed.map(_chatMessageToJson).toList()),
    );
  }

  ChatThreadDetail? readThreadDetail(String attemptId) {
    final raw = _prefs.getString(_threadDetailKey(attemptId));
    if (raw == null) return null;
    try {
      return _threadDetailFromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeThreadDetail(String attemptId, ChatThreadDetail detail) =>
      _prefs.setString(
        _threadDetailKey(attemptId),
        jsonEncode(_threadDetailToJson(detail)),
      );

  // --- QuizReview ---

  Map<String, dynamic> _quizReviewToJson(QuizReview review) => {
    'quizId': review.quizId,
    'questions': review.questions
        .map(
          (q) => {
            'questionId': q.questionId,
            'categoryId': q.categoryId,
            'subcategoryId': q.subcategoryId,
            'questionText': q.questionText,
            'options': q.options,
            'correctOptionIndex': q.correctOptionIndex,
          },
        )
        .toList(),
  };

  QuizReview _quizReviewFromJson(Map<String, dynamic> json) => QuizReview(
    quizId: json['quizId'] as String,
    questions: (json['questions'] as List<dynamic>).map((e) {
      final q = e as Map<String, dynamic>;
      return QuizReviewQuestion(
        questionId: q['questionId'] as String,
        categoryId: q['categoryId'] as String,
        subcategoryId: q['subcategoryId'] as String?,
        questionText: q['questionText'] as String,
        options: (q['options'] as List<dynamic>)
            .map((o) => o.toString())
            .toList(),
        correctOptionIndex: q['correctOptionIndex'] as int,
      );
    }).toList(),
  );

  // --- ChatMessage / ChatQuote ---

  Map<String, dynamic> _chatMessageToJson(ChatMessage message) => {
    'id': message.id,
    'senderId': message.senderId,
    'text': message.text,
    'createdAt': message.createdAt?.millisecondsSinceEpoch,
    if (message.quote != null) 'quote': _chatQuoteToJson(message.quote!),
  };

  ChatMessage _chatMessageFromJson(Map<String, dynamic> json) => ChatMessage(
    id: json['id'] as String,
    senderId: json['senderId'] as String,
    text: json['text'] as String,
    createdAt: json['createdAt'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
    quote: json['quote'] == null
        ? null
        : _chatQuoteFromJson(json['quote'] as Map<String, dynamic>),
  );

  Map<String, dynamic> _chatQuoteToJson(ChatQuote quote) => {
    'kind': quote.kind.name,
    'text': quote.text,
    if (quote.senderId != null) 'senderId': quote.senderId,
    if (quote.sourceId != null) 'sourceId': quote.sourceId,
  };

  ChatQuote _chatQuoteFromJson(Map<String, dynamic> json) => ChatQuote(
    kind: json['kind'] == 'question'
        ? ChatQuoteKind.question
        : ChatQuoteKind.message,
    text: json['text'] as String,
    senderId: json['senderId'] as String?,
    sourceId: json['sourceId'] as String?,
  );

  // --- ChatThreadDetail / BrowseCandidate ---

  Map<String, dynamic> _threadDetailToJson(ChatThreadDetail detail) => {
    'attemptId': detail.attemptId,
    'isSolver': detail.isSolver,
    'bucket': detail.bucket.name,
    'counterparty': _candidateToJson(detail.counterparty),
  };

  ChatThreadDetail _threadDetailFromJson(Map<String, dynamic> json) =>
      ChatThreadDetail(
        attemptId: json['attemptId'] as String,
        isSolver: json['isSolver'] as bool,
        bucket: ChatBucket.values.firstWhere(
          (b) => b.name == json['bucket'],
          orElse: () => ChatBucket.chat,
        ),
        counterparty: _candidateFromJson(
          json['counterparty'] as Map<String, dynamic>,
        ),
      );

  Map<String, dynamic> _candidateToJson(BrowseCandidate candidate) => {
    'uid': candidate.uid,
    'displayName': candidate.displayName,
    'commonCategoryCount': candidate.commonCategoryCount,
    'activeQuizId': candidate.activeQuizId,
    'categoryIds': candidate.categoryIds,
    'mainPhotoUrl': candidate.mainPhotoUrl,
    'photoUrls': candidate.photoUrls,
    'distanceKm': candidate.distanceKm,
    'locationDisplayName': candidate.locationDisplayName,
    'age': candidate.age,
    'job': candidate.job,
    'school': candidate.school,
    'height': candidate.height,
    'relationshipGoal': candidate.relationshipGoal?.name,
    'smoking': candidate.smoking?.name,
    'drinking': candidate.drinking?.name,
    'religion': candidate.religion,
    'zodiacSign': candidate.zodiacSign?.name,
  };

  BrowseCandidate _candidateFromJson(Map<String, dynamic> json) =>
      BrowseCandidate(
        uid: json['uid'] as String,
        displayName: json['displayName'] as String,
        commonCategoryCount: json['commonCategoryCount'] as int,
        activeQuizId: json['activeQuizId'] as String,
        categoryIds: (json['categoryIds'] as List<dynamic>)
            .map((e) => e.toString())
            .toList(),
        mainPhotoUrl: json['mainPhotoUrl'] as String?,
        photoUrls: (json['photoUrls'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        distanceKm: (json['distanceKm'] as num?)?.toDouble(),
        locationDisplayName: json['locationDisplayName'] as String?,
        age: json['age'] as int?,
        job: json['job'] as String?,
        school: json['school'] as String?,
        height: json['height'] as int?,
        relationshipGoal: _enumFromName(
          RelationshipGoal.values,
          json['relationshipGoal'],
        ),
        smoking: _enumFromName(SmokingStatus.values, json['smoking']),
        drinking: _enumFromName(DrinkingStatus.values, json['drinking']),
        religion: json['religion'] as String?,
        zodiacSign: _enumFromName(ZodiacSign.values, json['zodiacSign']),
      );

  T? _enumFromName<T extends Enum>(List<T> values, Object? raw) {
    if (raw is! String) return null;
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return null;
  }
}
