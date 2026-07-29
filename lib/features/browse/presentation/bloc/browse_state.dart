import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/browse_candidate.dart';

class BrowseState extends Equatable {
  const BrowseState({
    this.isLoading = false,
    this.candidates = const [],
    this.failure,
  });

  final bool isLoading;
  final List<BrowseCandidate> candidates;
  final Failure? failure;

  BrowseState copyWith({
    bool? isLoading,
    List<BrowseCandidate>? candidates,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return BrowseState(
      isLoading: isLoading ?? this.isLoading,
      candidates: candidates ?? this.candidates,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [isLoading, candidates, failure];
}
