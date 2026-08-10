import 'package:go_router/go_router.dart';

import 'app_gate_cubit.dart';
import 'core/router/fade_page_route.dart';
import 'core/router/go_router_refresh_stream.dart';
import 'features/auth/presentation/pages/auth_flow_page.dart';
import 'features/auth/presentation/pages/link_accounts_page.dart';
import 'features/browse/presentation/pages/browse_page.dart';
import 'features/chat/presentation/pages/chat_list_page.dart';
import 'features/chat/presentation/pages/chat_thread_page.dart';
import 'features/location/presentation/pages/location_picker_page.dart';
import 'features/my_quizzes/presentation/pages/my_quizzes_page.dart';
import 'features/my_quizzes/presentation/pages/quiz_attempts_page.dart';
import 'features/onboarding/presentation/pages/onboarding_page.dart';
import 'features/profile/presentation/pages/profile_page.dart';
import 'features/quiz_builder/presentation/pages/quiz_builder_page.dart';
import 'shared/presentation/pages/root_shell_page.dart';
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

  /// The Discover/Browse tab — also the default landing destination once
  /// the gate reaches `ready` (see the `ready` redirect case below).
  static const home = '/home/browse';
  static const homeChat = '/home/chat';
  static const homeQuizzes = '/home/quizzes';
  static const homeAttempts = '/home/attempts';
  static const homeProfile = '/home/profile';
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
          return location == AppRoutePaths.linkAccounts
              ? null
              : AppRoutePaths.linkAccounts;
        case AppGateStatus.needsOnboarding:
          return location == AppRoutePaths.onboarding
              ? null
              : AppRoutePaths.onboarding;
        case AppGateStatus.needsLocationSetup:
          return location == AppRoutePaths.locationSetup
              ? null
              : AppRoutePaths.locationSetup;
        case AppGateStatus.needsQuizSetup:
          return location == AppRoutePaths.quizSetup
              ? null
              : AppRoutePaths.quizSetup;
        case AppGateStatus.ready:
          final isPublicRoute =
              location == AppRoutePaths.splash ||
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
        pageBuilder: (context, state) =>
            fadeTransitionPage(key: state.pageKey, child: const SplashPage()),
      ),
      GoRoute(
        path: AppRoutePaths.signIn,
        pageBuilder: (context, state) =>
            fadeTransitionPage(key: state.pageKey, child: const AuthFlowPage()),
      ),
      GoRoute(
        path: AppRoutePaths.linkAccounts,
        pageBuilder: (context, state) => fadeTransitionPage(
          key: state.pageKey,
          child: const LinkAccountsPage(),
        ),
      ),
      GoRoute(
        path: AppRoutePaths.onboarding,
        pageBuilder: (context, state) => fadeTransitionPage(
          key: state.pageKey,
          child: const OnboardingPage(),
        ),
      ),
      GoRoute(
        path: AppRoutePaths.locationSetup,
        pageBuilder: (context, state) => fadeTransitionPage(
          key: state.pageKey,
          child: const LocationPickerPage(),
        ),
      ),
      GoRoute(
        path: AppRoutePaths.quizSetup,
        pageBuilder: (context, state) => fadeTransitionPage(
          key: state.pageKey,
          child: const QuizBuilderPage(),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            RootShellPage(navigationShell: navigationShell),
        // Branch order must match `RootShellPage`'s `AppBottomNavBar` items
        // order exactly — `goBranch(index)` is called with the tapped
        // item's position in that list, so a mismatch here silently sends
        // taps to the wrong tab.
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutePaths.home,
                pageBuilder: (context, state) => fadeTransitionPage(
                  key: state.pageKey,
                  child: const BrowsePage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutePaths.homeAttempts,
                pageBuilder: (context, state) => fadeTransitionPage(
                  key: state.pageKey,
                  child: const QuizAttemptsPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutePaths.homeQuizzes,
                pageBuilder: (context, state) => fadeTransitionPage(
                  key: state.pageKey,
                  child: const MyQuizzesPage(),
                ),
              ),
            ],
          ),
          
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutePaths.homeChat,
                pageBuilder: (context, state) => fadeTransitionPage(
                  key: state.pageKey,
                  child: const ChatListPage(),
                ),
                routes: [
                  GoRoute(
                    path: ':attemptId',
                    pageBuilder: (context, state) => fadeTransitionPage(
                      key: state.pageKey,
                      child: ChatThreadPage(
                        attemptId: state.pathParameters['attemptId']!,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutePaths.homeProfile,
                pageBuilder: (context, state) => fadeTransitionPage(
                  key: state.pageKey,
                  child: const ProfilePage(),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
