import '../../core/di/injector.dart';
import '../../services/remote_config_service.dart';
import 'data/repositories/quiz_solve_repository_impl.dart';
import 'domain/repositories/quiz_solve_repository.dart';
import 'presentation/bloc/quiz_solve_bloc.dart';

Future<void> setupQuizSolveInjector() async {
  sl.registerLazySingleton<QuizSolveRepository>(() => QuizSolveRepositoryImpl());
  sl.registerFactory<QuizSolveBloc>(() => QuizSolveBloc(sl<QuizSolveRepository>(), sl<RemoteConfigService>()));
}
