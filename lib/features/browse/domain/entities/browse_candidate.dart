import 'package:equatable/equatable.dart';

/// One row in the browse list — spec §4.2: MVP shows no photo, just name
/// and shared top-level category count against the viewer's own active
/// quiz (subcategory overlap doesn't count).
class BrowseCandidate extends Equatable {
  const BrowseCandidate({
    required this.uid,
    required this.displayName,
    required this.commonCategoryCount,
    required this.activeQuizId,
  });

  final String uid;
  final String displayName;
  final int commonCategoryCount;
  final String activeQuizId;

  @override
  List<Object?> get props => [uid, displayName, commonCategoryCount, activeQuizId];
}
