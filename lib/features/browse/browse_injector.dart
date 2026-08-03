import '../../core/di/injector.dart';
import '../../services/auth_service.dart';
import '../../services/remote_config_service.dart';
import 'data/repositories/browse_repository_impl.dart';
import 'domain/repositories/browse_repository.dart';
import 'presentation/bloc/browse_bloc.dart';

Future<void> setupBrowseInjector() async {
  sl.registerLazySingleton<BrowseRepository>(
    () => BrowseRepositoryImpl(authService: sl<AuthService>(), remoteConfigService: sl<RemoteConfigService>()),
  );
  sl.registerFactory<BrowseBloc>(() => BrowseBloc(sl<BrowseRepository>()));
}
