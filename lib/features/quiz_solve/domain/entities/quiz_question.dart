import 'package:equatable/equatable.dart';

/// A question as rendered for solving — text and options only, never the
/// correct answer (that lives server-side, see `quizzes/{id}/answers/*` and
/// `submitQuizAttempt`).
class QuizQuestion extends Equatable {
  const QuizQuestion({
    required this.id,
    required this.categoryId,
    this.subcategoryId,
    required this.questionText,
    required this.options,
  });

  final String id;
  final String categoryId;
  final String? subcategoryId;
  final String questionText;
  final List<String> options;

  @override
  List<Object?> get props => [id, categoryId, subcategoryId, questionText, options];
}
