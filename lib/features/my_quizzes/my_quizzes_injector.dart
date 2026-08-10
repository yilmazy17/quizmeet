import '../../core/di/injector.dart';
import '../../services/auth_service.dart';
import 'data/repositories/my_quizzes_repository_impl.dart';
import 'domain/repositories/my_quizzes_repository.dart';
import 'presentation/bloc/my_quizzes_bloc.dart';
import 'presentation/bloc/quiz_attempts_bloc.dart';

Future<void> setupMyQuizzesInjector() async {
  sl.registerLazySingleton<MyQuizzesRepository>(() => MyQuizzesRepositoryImpl(authService: sl<AuthService>()));
  sl.registerFactory<MyQuizzesBloc>(() => MyQuizzesBloc(sl<MyQuizzesRepository>()));
  sl.registerFactory<QuizAttemptsBloc>(() => QuizAttemptsBloc(sl<MyQuizzesRepository>()));
}
