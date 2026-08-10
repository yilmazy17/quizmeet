import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../shared/domain/quiz_language.dart';
import '../domain/entities/my_quiz_summary.dart';

/// On-disk cache of the current user's own quizzes, read on My Quizzes'
/// open so the list paints instantly (even across app restarts) instead
/// of waiting on a Firestore round trip every time. Not kept fresh by any
/// live listener — `MyQuizzesBloc` only overwrites this after an actual
/// mutation (create/edit via `publishQuiz`, activate, delete) or an
/// explicit pull-to-refresh, never on a plain page open, so simply
/// viewing the list never triggers a network read once it's cached once.
class MyQuizzesLocalCacheService {
  MyQuizzesLocalCacheService(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'my_quizzes_cache';

  List<MyQuizSummary>? read() {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => _fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> write(List<MyQuizSummary> quizzes) =>
      _prefs.setString(_key, jsonEncode(quizzes.map(_toJson).toList()));

  Map<String, dynamic> _toJson(MyQuizSummary quiz) => {
    'quizId': quiz.quizId,
    'categoryIds': quiz.categoryIds,
    'language': quiz.language.code,
    'threshold': quiz.threshold,
    'questionCount': quiz.questionCount,
    'isActive': quiz.isActive,
    'createdAt': quiz.createdAt.millisecondsSinceEpoch,
  };

  MyQuizSummary _fromJson(Map<String, dynamic> json) => MyQuizSummary(
    quizId: json['quizId'] as String,
    categoryIds: (json['categoryIds'] as List<dynamic>)
        .map((e) => e.toString())
        .toList(),
    language: QuizLanguage.fromCode(json['language']),
    threshold: json['threshold'] as int,
    questionCount: json['questionCount'] as int,
    isActive: json['isActive'] as bool,
    createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
  );
}
