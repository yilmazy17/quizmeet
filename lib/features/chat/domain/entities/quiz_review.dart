import 'package:equatable/equatable.dart';

/// One question from a matched counterparty's quiz, together with which
/// option is correct — only ever fetched through `getMatchedQuizReview`
/// (see that Cloud Function's doc comment), since the correct answer isn't
/// otherwise readable by anyone but the quiz's own owner.
class QuizReviewQuestion extends Equatable {
  const QuizReviewQuestion({
    required this.questionId,
    required this.categoryId,
    this.subcategoryId,
    required this.questionText,
    required this.options,
    required this.correctOptionIndex,
  });

  final String questionId;
  final String categoryId;
  final String? subcategoryId;
  final String questionText;
  final List<String> options;
  final int correctOptionIndex;

  @override
  List<Object?> get props => [
    questionId,
    categoryId,
    subcategoryId,
    questionText,
    options,
    correctOptionIndex,
  ];
}

/// The quiz tied to a match's `quizAttempts.quizId` — whichever side's quiz
/// was actually solved to create it, not necessarily either participant's
/// *current* active quiz.
class QuizReview extends Equatable {
  const QuizReview({required this.quizId, required this.questions});

  final String quizId;
  final List<QuizReviewQuestion> questions;

  @override
  List<Object?> get props => [quizId, questions];
}
