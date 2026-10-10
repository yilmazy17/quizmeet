import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/auth_injector.dart';
import '../../features/browse/browse_injector.dart';
import '../../features/chat/chat_injector.dart';
import '../../features/location/location_injector.dart';
import '../../features/my_quizzes/my_quizzes_injector.dart';
import '../../features/onboarding/onboarding_injector.dart';
import '../../features/premium/premium_injector.dart';
import '../../features/profile/profile_injector.dart';
import '../../features/quiz_builder/quiz_builder_injector.dart';
import '../../features/quiz_solve/quiz_solve_injector.dart';
import '../../services/auth_service.dart';
import '../../services/purchases_service.dart';
import '../../services/remote_config_service.dart';
import '../../services/settings_service.dart';
import '../../services/notification_service.dart';
import '../../shared/data/moderation_repository_impl.dart';
import '../../shared/domain/repositories/moderation_repository.dart';

/// App-wide service locator. Each feature registers its services, data
/// sources, repositories and BLoCs here (usually from a
/// `<feature>/<feature>_injector.dart` called from [setupInjector]) rather
/// than being constructed inline in widgets.
final GetIt sl = GetIt.instance;

Future<void> setupInjector() async {
  sl.registerLazySingleton<PurchasesService>(() => PurchasesService());
  final prefs = await SharedPreferences.getInstance();
  // Registered under its own type too (not just wrapped inside
  // SettingsService/NotificationService) so per-feature local cache
  // services (chat, my quizzes) can depend on it directly instead of each
  // re-awaiting `SharedPreferences.getInstance()`.
  sl.registerLazySingleton<SharedPreferences>(() => prefs);
  sl.registerLazySingleton<SettingsService>(() => SettingsService(prefs));
  sl.registerLazySingleton<NotificationService>(
    () => NotificationService(preferences: prefs),
  );
  await setupAuthInjector();
  sl.registerLazySingleton<RemoteConfigService>(
    () => RemoteConfigService(authService: sl<AuthService>()),
  );
  sl.registerLazySingleton<ModerationRepository>(
    () => ModerationRepositoryImpl(authService: sl<AuthService>()),
  );
  await setupBrowseInjector();
  await setupChatInjector();
  await setupLocationInjector();
  await setupMyQuizzesInjector();
  await setupOnboardingInjector();
  await setupPremiumInjector();
  await setupProfileInjector();
  await setupQuizBuilderInjector();
  await setupQuizSolveInjector();
}
