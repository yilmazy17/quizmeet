import 'package:go_router/go_router.dart';

import 'app_gate_cubit.dart';
import 'core/router/go_router_refresh_stream.dart';
import 'features/auth/presentation/pages/sign_in_page.dart';
import 'features/onboarding/presentation/pages/onboarding_page.dart';
import 'shared/presentation/pages/splash_page.dart';
import 'shared/presentation/pages/temporary_home_page.dart';

/// Central route table. Each feature contributes its routes here as it
/// lands (quiz_builder, browse, quiz_solve, chat, profile, premium,
/// moderation) rather than screens pushing each other directly.
class AppRoutePaths {
  const AppRoutePaths._();

  static const splash = '/';
  static const signIn = '/sign-in';
  static const onboarding = '/onboarding';

  /// Placeholder post-onboarding destination until browse lands.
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
        case AppGateStatus.ready:
          final isPublicRoute = location == AppRoutePaths.splash ||
              location == AppRoutePaths.signIn ||
              location == AppRoutePaths.onboarding;
          return isPublicRoute ? AppRoutePaths.home : null;
      }
    },
    routes: [
      GoRoute(path: AppRoutePaths.splash, builder: (context, state) => const SplashPage()),
      GoRoute(path: AppRoutePaths.signIn, builder: (context, state) => const SignInPage()),
      GoRoute(path: AppRoutePaths.onboarding, builder: (context, state) => const OnboardingPage()),
      GoRoute(path: AppRoutePaths.home, builder: (context, state) => const TemporaryHomePage()),
    ],
  );
}
