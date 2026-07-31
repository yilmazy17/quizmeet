import 'package:equatable/equatable.dart';

import 'quiz_question.dart';

/// A target's active quiz, ready to be answered — one randomly-picked
/// question per category (a category can hold more than one question, see
/// `QuizDraft`'s doc comment; picking one keeps every solve attempt a fixed,
/// predictable length instead of showing everything the owner ever added).
class QuizToSolve extends Equatable {
  const QuizToSolve({
    required this.quizId,
    required this.targetId,
    required this.targetDisplayName,
    required this.threshold,
    required this.questions,
    this.targetMainPhotoUrl,
  });

  final String quizId;
  final String targetId;
  final String targetDisplayName;
  final int threshold;
  final List<QuizQuestion> questions;

  /// Shown unblurred on a pass — see `_ResultView`; the reveal happens the
  /// moment a match exists, before any message (2026-08-01 product
  /// direction, see project memory for the spec deviation this implies).
  final String? targetMainPhotoUrl;

  @override
  List<Object?> get props => [quizId, targetId, targetDisplayName, threshold, questions, targetMainPhotoUrl];
}
