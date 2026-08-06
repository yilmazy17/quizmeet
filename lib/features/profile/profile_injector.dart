import '../../core/di/injector.dart';
import '../../services/auth_service.dart';
import '../../services/storage_service.dart';
import 'data/repositories/profile_repository_impl.dart';
import 'domain/repositories/profile_repository.dart';
import 'presentation/bloc/profile_bloc.dart';

Future<void> setupProfileInjector() async {
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      authService: sl<AuthService>(),
      storageService: sl<StorageService>(),
    ),
  );
  sl.registerFactory<ProfileBloc>(() => ProfileBloc(sl<ProfileRepository>()));
}
