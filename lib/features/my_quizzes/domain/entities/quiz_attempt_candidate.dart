import 'package:equatable/equatable.dart';

import '../../../browse/domain/entities/browse_candidate.dart';

/// One person who has tried (and failed) the viewer's active quiz — shown
/// on My Quizzes' "Attempts" tab so the viewer can reciprocate by solving
/// their quiz, or dismiss them. Deduplicated by solver: a person who's
/// retried more than once shows up as a single card using their most
/// recent attempt.
class QuizAttemptCandidate extends Equatable {
  const QuizAttemptCandidate({
    required this.candidate,
    required this.attemptCount,
    required this.lastAttemptAt,
  });

  /// The solver's own profile + their *current* active quiz — reciprocating
  /// ("solve their quiz back") targets whatever they're active-showing now,
  /// not necessarily the quiz they originally attempted.
  final BrowseCandidate candidate;

  final int attemptCount;
  final DateTime lastAttemptAt;

  @override
  List<Object?> get props => [candidate, attemptCount, lastAttemptAt];
}
