import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/browse_repository.dart';
import 'browse_event.dart';
import 'browse_state.dart';

class BrowseBloc extends Bloc<BrowseEvent, BrowseState> {
  BrowseBloc(this._repository) : super(const BrowseState()) {
    on<BrowseStarted>(_onLoad);
    on<BrowseRefreshRequested>(_onLoad);
  }

  final BrowseRepository _repository;

  Future<void> _onLoad(BrowseEvent event, Emitter<BrowseState> emit) async {
    emit(state.copyWith(isLoading: true, clearFailure: true));
    final result = await _repository.fetchCandidates();
    result.when(
      ok: (candidates) => emit(state.copyWith(candidates: candidates, isLoading: false)),
      err: (failure) => emit(state.copyWith(isLoading: false, failure: failure)),
    );
  }
}
