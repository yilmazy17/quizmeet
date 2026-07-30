import 'package:get_it/get_it.dart';

import '../../features/auth/auth_injector.dart';
import '../../features/browse/browse_injector.dart';
import '../../features/location/location_injector.dart';
import '../../features/onboarding/onboarding_injector.dart';
import '../../features/quiz_builder/quiz_builder_injector.dart';

/// App-wide service locator. Each feature registers its services, data
/// sources, repositories and BLoCs here (usually from a
/// `<feature>/<feature>_injector.dart` called from [setupInjector]) rather
/// than being constructed inline in widgets.
final GetIt sl = GetIt.instance;

Future<void> setupInjector() async {
  await setupAuthInjector();
  await setupBrowseInjector();
  await setupLocationInjector();
  await setupOnboardingInjector();
  await setupQuizBuilderInjector();
}
