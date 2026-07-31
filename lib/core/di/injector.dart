import 'package:get_it/get_it.dart';

import '../../features/auth/auth_injector.dart';
import '../../features/browse/browse_injector.dart';
import '../../features/chat/chat_injector.dart';
import '../../features/location/location_injector.dart';
import '../../features/my_quizzes/my_quizzes_injector.dart';
import '../../features/onboarding/onboarding_injector.dart';
import '../../features/profile/profile_injector.dart';
import '../../features/quiz_builder/quiz_builder_injector.dart';
import '../../features/quiz_solve/quiz_solve_injector.dart';
import '../../services/remote_config_service.dart';

/// App-wide service locator. Each feature registers its services, data
/// sources, repositories and BLoCs here (usually from a
/// `<feature>/<feature>_injector.dart` called from [setupInjector]) rather
/// than being constructed inline in widgets.
final GetIt sl = GetIt.instance;

Future<void> setupInjector() async {
  sl.registerLazySingleton<RemoteConfigService>(() => RemoteConfigService());
  await setupAuthInjector();
  await setupBrowseInjector();
  await setupChatInjector();
  await setupLocationInjector();
  await setupMyQuizzesInjector();
  await setupOnboardingInjector();
  await setupProfileInjector();
  await setupQuizBuilderInjector();
  await setupQuizSolveInjector();
}
