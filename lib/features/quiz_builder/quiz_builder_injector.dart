import '../../core/di/injector.dart';
import '../../services/auth_service.dart';
import '../../services/remote_config_service.dart';
import 'data/category_cache_service.dart';
import 'data/onboarding_tutorial_service.dart';
import 'data/repositories/quiz_builder_repository_impl.dart';
import 'domain/repositories/quiz_builder_repository.dart';
import 'presentation/bloc/quiz_builder_bloc.dart';

Future<void> setupQuizBuilderInjector() async {
  // Lazy singleton: the taxonomy cache lives for the app session so
  // categories/subcategories/seed questions are only ever fetched once and
  // then kept fresh in the background via Firestore listeners.
  sl.registerLazySingleton<CategoryCacheService>(() => CategoryCacheService());
  sl.registerLazySingleton<OnboardingTutorialService>(
    () =>
        OnboardingTutorialService(sl<RemoteConfigService>(), sl<AuthService>()),
  );
  sl.registerLazySingleton<QuizBuilderRepository>(
    () => QuizBuilderRepositoryImpl(
      authService: sl<AuthService>(),
      categoryCache: sl<CategoryCacheService>(),
    ),
  );
  sl.registerFactory<QuizBuilderBloc>(
    () => QuizBuilderBloc(sl<QuizBuilderRepository>()),
  );
}
