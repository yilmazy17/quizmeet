import '../../core/di/injector.dart';
import '../../services/auth_service.dart';
import '../../services/storage_service.dart';
import 'data/repositories/onboarding_repository_impl.dart';
import 'domain/repositories/onboarding_repository.dart';
import 'presentation/bloc/onboarding_bloc.dart';

Future<void> setupOnboardingInjector() async {
  sl.registerLazySingleton<StorageService>(() => StorageService());
  sl.registerLazySingleton<OnboardingRepository>(
    () => OnboardingRepositoryImpl(
      authService: sl<AuthService>(),
      storageService: sl<StorageService>(),
    ),
  );
  sl.registerFactory<OnboardingBloc>(
    () => OnboardingBloc(sl<OnboardingRepository>()),
  );
}
