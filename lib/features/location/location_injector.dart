import '../../core/di/injector.dart';
import '../../services/auth_service.dart';
import 'data/repositories/location_repository_impl.dart';
import 'domain/repositories/location_repository.dart';
import 'presentation/bloc/location_picker_bloc.dart';

Future<void> setupLocationInjector() async {
  sl.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(authService: sl<AuthService>()),
  );
  sl.registerFactory<LocationPickerBloc>(() => LocationPickerBloc(sl<LocationRepository>()));
}
