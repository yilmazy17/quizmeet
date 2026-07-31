import 'package:equatable/equatable.dart';

/// Result of a validated attempt, as returned by the `submitQuizAttempt`
/// Cloud Function. Never carries which specific answers were right/wrong —
/// only the aggregate score (spec: no mechanism to re-see a quiz's answers).
class QuizAttemptResult extends Equatable {
  const QuizAttemptResult({
    required this.attemptId,
    required this.passed,
    required this.score,
    required this.threshold,
    required this.questionCount,
  });

  final String attemptId;
  final bool passed;
  final int score;
  final int threshold;
  final int questionCount;

  @override
  List<Object?> get props => [attemptId, passed, score, threshold, questionCount];
}
