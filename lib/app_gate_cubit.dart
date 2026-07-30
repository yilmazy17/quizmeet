import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/auth/domain/entities/app_user.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_state.dart' as auth;
import 'features/location/domain/repositories/location_repository.dart';
import 'features/onboarding/domain/repositories/onboarding_repository.dart';
import 'features/quiz_builder/domain/repositories/quiz_builder_repository.dart';

enum AppGateStatus {
  bootstrapping,
  needsSignIn,
  needsAccountLinkPrompt,
  needsOnboarding,
  needsLocationSetup,
  needsQuizSetup,
  ready,
}

class AppGateState extends Equatable {
  const AppGateState({this.status = AppGateStatus.bootstrapping, this.user});

  final AppGateStatus status;
  final AppUser? user;

  @override
  List<Object?> get props => [status, user];
}

/// App-composition-root cubit: combines [AuthBloc] (is anyone signed in?)
/// with [OnboardingRepository] (finished onboarding?) and
/// [QuizBuilderRepository] (published a quiz yet?) into a single,
/// router-friendly gate state. Kept out of all three features — none of
/// them should know about each other — this is the one place allowed to
/// depend on all three, the same way `routes.dart` is.
class AppGateCubit extends Cubit<AppGateState> {
  AppGateCubit(
    this._authBloc,
    this._onboardingRepository,
    this._quizBuilderRepository,
    this._locationRepository,
  ) : super(const AppGateState()) {
    _authSubscription = _authBloc.stream.listen(_handleAuthState);
    _handleAuthState(_authBloc.state);
  }

  final AuthBloc _authBloc;
  final OnboardingRepository _onboardingRepository;
  final QuizBuilderRepository _quizBuilderRepository;
  final LocationRepository _locationRepository;
  StreamSubscription<auth.AuthState>? _authSubscription;

  /// In-memory only, per `auth-flow-spec.md`'s optional "link your account"
  /// step: once dismissed (skipped or linked) this session, don't keep
  /// re-showing it. Not persisted — see [dismissAccountLinkPrompt].
  bool _linkPromptDismissedThisSession = false;

  /// Re-checks onboarding/quiz status for the current user. Call after
  /// onboarding or quiz publishing succeeds so the router re-evaluates.
  Future<void> refresh() => _handleAuthState(_authBloc.state);

  /// Called once the user skips or completes the optional account-linking
  /// screen, so the gate proceeds on to onboarding/quiz-setup/ready instead
  /// of showing it again this session.
  void dismissAccountLinkPrompt() {
    _linkPromptDismissedThisSession = true;
    refresh();
  }

  Future<void> _handleAuthState(auth.AuthState authState) async {
    switch (authState.status) {
      case auth.AuthStatus.initial:
        emit(const AppGateState(status: AppGateStatus.bootstrapping));
      case auth.AuthStatus.unauthenticated:
        emit(const AppGateState(status: AppGateStatus.needsSignIn));
      case auth.AuthStatus.authenticating:
        return;
      case auth.AuthStatus.authenticated:
        final user = authState.user!;
        final onboardingResult = await _onboardingRepository.checkOnboardingComplete(user.uid);
        final onboardingComplete = onboardingResult.when(ok: (complete) => complete, err: (_) => false);

        // Per `auth-flow-spec.md`: freshly created phone accounts get one
        // chance to optionally link Google/Apple before onboarding starts.
        // `linkedProviders` always contains `phone` itself for a
        // phone-anchored user, so "nothing linked yet" means no OTHER
        // provider is present — not that the list is empty. Derived from
        // the live user so someone who already linked in an earlier
        // session never sees this again, without persisting anything.
        final hasLinkedOAuthProvider = user.linkedProviders.any((p) => p != AuthProviderType.phone);
        final isUnlinkedPhoneAccount = user.provider == AuthProviderType.phone && !hasLinkedOAuthProvider;
        if (!onboardingComplete && isUnlinkedPhoneAccount && !_linkPromptDismissedThisSession) {
          emit(AppGateState(status: AppGateStatus.needsAccountLinkPrompt, user: user));
          return;
        }

        if (!onboardingComplete) {
          emit(AppGateState(status: AppGateStatus.needsOnboarding, user: user));
          return;
        }

        final locationResult = await _locationRepository.hasSavedLocation(user.uid);
        final hasSavedLocation = locationResult.when(ok: (saved) => saved, err: (_) => false);
        if (!hasSavedLocation) {
          emit(AppGateState(status: AppGateStatus.needsLocationSetup, user: user));
          return;
        }

        final quizResult = await _quizBuilderRepository.hasActiveQuiz(user.uid);
        emit(quizResult.when(
          ok: (hasQuiz) => AppGateState(
            status: hasQuiz ? AppGateStatus.ready : AppGateStatus.needsQuizSetup,
            user: user,
          ),
          // Fail open to quiz setup rather than stranding the user on a
          // blank/broken "ready" screen if the status check itself failed.
          err: (_) => AppGateState(status: AppGateStatus.needsQuizSetup, user: user),
        ));
    }
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
