import 'package:go_router/go_router.dart';

import 'app_gate_cubit.dart';
import 'core/router/go_router_refresh_stream.dart';
import 'features/auth/presentation/pages/sign_in_page.dart';
import 'features/browse/presentation/pages/browse_page.dart';
import 'features/onboarding/presentation/pages/onboarding_page.dart';
import 'features/quiz_builder/presentation/pages/quiz_builder_page.dart';
import 'shared/presentation/pages/splash_page.dart';

/// Central route table. Each feature contributes its routes here as it
/// lands (quiz_solve, chat, profile, premium, moderation) rather than
/// screens pushing each other directly.
class AppRoutePaths {
  const AppRoutePaths._();

  static const splash = '/';
  static const signIn = '/sign-in';
  static const onboarding = '/onboarding';
  static const quizSetup = '/quiz-setup';
  static const home = '/home';
}

GoRouter createAppRouter(AppGateCubit appGateCubit) {
  return GoRouter(
    initialLocation: AppRoutePaths.splash,
    refreshListenable: GoRouterRefreshStream(appGateCubit.stream),
    redirect: (context, state) {
      final gate = appGateCubit.state;
      final location = state.matchedLocation;
      switch (gate.status) {
        case AppGateStatus.bootstrapping:
          return location == AppRoutePaths.splash ? null : AppRoutePaths.splash;
        case AppGateStatus.needsSignIn:
          return location == AppRoutePaths.signIn ? null : AppRoutePaths.signIn;
        case AppGateStatus.needsOnboarding:
          return location == AppRoutePaths.onboarding ? null : AppRoutePaths.onboarding;
        case AppGateStatus.needsQuizSetup:
          return location == AppRoutePaths.quizSetup ? null : AppRoutePaths.quizSetup;
        case AppGateStatus.ready:
          final isPublicRoute = location == AppRoutePaths.splash ||
              location == AppRoutePaths.signIn ||
              location == AppRoutePaths.onboarding ||
              location == AppRoutePaths.quizSetup;
          return isPublicRoute ? AppRoutePaths.home : null;
      }
    },
    routes: [
      GoRoute(path: AppRoutePaths.splash, builder: (context, state) => const SplashPage()),
      GoRoute(path: AppRoutePaths.signIn, builder: (context, state) => const SignInPage()),
      GoRoute(path: AppRoutePaths.onboarding, builder: (context, state) => const OnboardingPage()),
      GoRoute(path: AppRoutePaths.quizSetup, builder: (context, state) => const QuizBuilderPage()),
      GoRoute(path: AppRoutePaths.home, builder: (context, state) => const BrowsePage()),
    ],
  );
}
