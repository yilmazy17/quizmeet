import 'package:go_router/go_router.dart';

import 'app_gate_cubit.dart';
import 'core/router/fade_page_route.dart';
import 'core/router/go_router_refresh_stream.dart';
import 'features/auth/presentation/pages/auth_flow_page.dart';
import 'features/auth/presentation/pages/link_accounts_page.dart';
import 'features/browse/presentation/pages/browse_page.dart';
import 'features/location/presentation/pages/location_picker_page.dart';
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
  static const linkAccounts = '/link-accounts';
  static const onboarding = '/onboarding';
  static const locationSetup = '/location-setup';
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
        case AppGateStatus.needsAccountLinkPrompt:
          return location == AppRoutePaths.linkAccounts ? null : AppRoutePaths.linkAccounts;
        case AppGateStatus.needsOnboarding:
          return location == AppRoutePaths.onboarding ? null : AppRoutePaths.onboarding;
        case AppGateStatus.needsLocationSetup:
          return location == AppRoutePaths.locationSetup ? null : AppRoutePaths.locationSetup;
        case AppGateStatus.needsQuizSetup:
          return location == AppRoutePaths.quizSetup ? null : AppRoutePaths.quizSetup;
        case AppGateStatus.ready:
          final isPublicRoute = location == AppRoutePaths.splash ||
              location == AppRoutePaths.signIn ||
              location == AppRoutePaths.linkAccounts ||
              location == AppRoutePaths.onboarding ||
              location == AppRoutePaths.locationSetup ||
              location == AppRoutePaths.quizSetup;
          return isPublicRoute ? AppRoutePaths.home : null;
      }
    },
    routes: [
      GoRoute(
        path: AppRoutePaths.splash,
        pageBuilder: (context, state) => fadeTransitionPage(key: state.pageKey, child: const SplashPage()),
      ),
      GoRoute(
        path: AppRoutePaths.signIn,
        pageBuilder: (context, state) => fadeTransitionPage(key: state.pageKey, child: const AuthFlowPage()),
      ),
      GoRoute(
        path: AppRoutePaths.linkAccounts,
        pageBuilder: (context, state) => fadeTransitionPage(key: state.pageKey, child: const LinkAccountsPage()),
      ),
      GoRoute(
        path: AppRoutePaths.onboarding,
        pageBuilder: (context, state) => fadeTransitionPage(key: state.pageKey, child: const OnboardingPage()),
      ),
      GoRoute(
        path: AppRoutePaths.locationSetup,
        pageBuilder: (context, state) => fadeTransitionPage(key: state.pageKey, child: const LocationPickerPage()),
      ),
      GoRoute(
        path: AppRoutePaths.quizSetup,
        pageBuilder: (context, state) => fadeTransitionPage(key: state.pageKey, child: const QuizBuilderPage()),
      ),
      GoRoute(
        path: AppRoutePaths.home,
        pageBuilder: (context, state) => fadeTransitionPage(key: state.pageKey, child: const BrowsePage()),
      ),
    ],
  );
}
