import 'package:flutter_test/flutter_test.dart';
import 'package:triviameet/core/utils/result.dart';
import 'package:triviameet/features/browse/domain/entities/browse_candidate.dart';
import 'package:triviameet/features/browse/domain/repositories/browse_repository.dart';
import 'package:triviameet/features/browse/presentation/bloc/browse_bloc.dart';
import 'package:triviameet/features/browse/presentation/bloc/browse_event.dart';
import 'package:triviameet/shared/domain/quiz_language.dart';

void main() {
  test('Next refreshes candidates and advances to a newly eligible user', () async {
    final repository = _FakeBrowseRepository([_candidate('first')]);
    final bloc = BrowseBloc(repository);
    addTearDown(bloc.close);

    final initialLoad = bloc.stream.firstWhere(
      (state) => !state.isLoading && state.candidates.length == 1,
    );
    bloc.add(const BrowseStarted());
    await initialLoad;

    repository.candidates = [_candidate('first'), _candidate('new')];
    final nextLoad = bloc.stream.firstWhere(
      (state) =>
          !state.isLoading &&
          state.candidates.length == 2 &&
          state.candidates[state.currentCandidateIndex].uid == 'new',
    );
    bloc.add(const BrowseNextCandidateRequested());

    final state = await nextLoad;
    expect(state.candidates.map((candidate) => candidate.uid), ['first', 'new']);
    expect(repository.candidateFetchCount, 2);
  });
}

BrowseCandidate _candidate(String uid) => BrowseCandidate(
  uid: uid,
  displayName: uid,
  commonCategoryCount: 0,
  activeQuizId: 'quiz-$uid',
  categoryIds: const [],
);

class _FakeBrowseRepository implements BrowseRepository {
  _FakeBrowseRepository(this.candidates);

  List<BrowseCandidate> candidates;
  int candidateFetchCount = 0;

  @override
  Future<Result<List<BrowseCandidate>>> fetchCandidates({
    required int minDistanceKm,
    required int maxDistanceKm,
    required int minAgeYears,
    required int maxAgeYears,
    required Set<QuizLanguage> quizLanguages,
  }) async {
    candidateFetchCount++;
    return Ok(List.of(candidates));
  }

  @override
  Future<Result<(int, int)>> fetchDistanceRange() async =>
      const Ok((kDefaultMinDistanceKm, kDefaultMaxDistanceKm));

  @override
  Future<Result<(int, int)>> fetchAgeRange() async =>
      const Ok((kDefaultMinAgeYears, kDefaultMaxAgeYears));

  @override
  Future<Result<Set<QuizLanguage>>> fetchQuizLanguages() async =>
      const Ok({QuizLanguage.turkish, QuizLanguage.english});

  @override
  Future<Result<void>> saveDistanceRange({
    required int minDistanceKm,
    required int maxDistanceKm,
  }) async => const Ok(null);

  @override
  Future<Result<void>> saveAgeRange({
    required int minAgeYears,
    required int maxAgeYears,
  }) async => const Ok(null);

  @override
  Future<Result<void>> saveQuizLanguages(Set<QuizLanguage> languages) async =>
      const Ok(null);
}
