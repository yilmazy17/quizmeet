import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';
import 'link_accounts_state.dart';

/// Backs `/link-accounts` (spec's optional Create-Account "link your
/// account" screen). No branching/back-navigation, so a plain Cubit is
/// enough — unlike `AuthFlowBloc`, this never decides where to navigate;
/// "Continue" just tells `AppGateCubit` the prompt was seen, and the
/// existing redirect logic takes it from there.
class LinkAccountsCubit extends Cubit<LinkAccountsState> {
  LinkAccountsCubit(this._repository)
    : super(
        LinkAccountsState(
          linkedProviders: _repository.currentUser?.linkedProviders ?? const [],
        ),
      );

  final AuthRepository _repository;

  Future<void> linkGoogle() async {
    emit(state.copyWith(isLinkingGoogle: true, clearNotice: true));
    final result = await _repository.linkGoogleToCurrentUser();
    result.when(
      ok: (user) => emit(
        state.copyWith(
          isLinkingGoogle: false,
          linkedProviders: user.linkedProviders,
        ),
      ),
      err: (failure) =>
          emit(state.copyWith(isLinkingGoogle: false, notice: failure)),
    );
  }

  Future<void> linkApple() async {
    emit(state.copyWith(isLinkingApple: true, clearNotice: true));
    final result = await _repository.linkAppleToCurrentUser();
    result.when(
      ok: (user) => emit(
        state.copyWith(
          isLinkingApple: false,
          linkedProviders: user.linkedProviders,
        ),
      ),
      err: (failure) =>
          emit(state.copyWith(isLinkingApple: false, notice: failure)),
    );
  }

  Future<void> unlinkGoogle() async {
    emit(state.copyWith(isLinkingGoogle: true, clearNotice: true));
    final result = await _repository.unlinkGoogleFromCurrentUser();
    result.when(
      ok: (user) => emit(
        state.copyWith(
          isLinkingGoogle: false,
          linkedProviders: user.linkedProviders,
        ),
      ),
      err: (failure) =>
          emit(state.copyWith(isLinkingGoogle: false, notice: failure)),
    );
  }

  Future<void> unlinkApple() async {
    emit(state.copyWith(isLinkingApple: true, clearNotice: true));
    final result = await _repository.unlinkAppleFromCurrentUser();
    result.when(
      ok: (user) => emit(
        state.copyWith(
          isLinkingApple: false,
          linkedProviders: user.linkedProviders,
        ),
      ),
      err: (failure) =>
          emit(state.copyWith(isLinkingApple: false, notice: failure)),
    );
  }
}
