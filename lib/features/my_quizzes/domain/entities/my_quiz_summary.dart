import 'package:equatable/equatable.dart';

import '../../../../shared/domain/quiz_language.dart';

/// One of the current user's own quizzes — spec §3: only one is ever
/// `isActive` at a time, but past ones aren't deleted.
class MyQuizSummary extends Equatable {
  const MyQuizSummary({
    required this.quizId,
    required this.categoryIds,
    required this.language,
    required this.threshold,
    required this.questionCount,
    required this.isActive,
    required this.createdAt,
  });

  final String quizId;

  /// Top-level category ids only (subcategory doesn't count for matching
  /// either, same as everywhere else this shows up).
  final List<String> categoryIds;
  final QuizLanguage language;
  final int threshold;
  final int questionCount;
  final bool isActive;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    quizId,
    categoryIds,
    language,
    threshold,
    questionCount,
    isActive,
    createdAt,
  ];
}
