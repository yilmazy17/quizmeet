import '../../core/di/injector.dart';
import '../../services/auth_service.dart';
import '../../services/phone_otp_service.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'presentation/bloc/auth_bloc.dart';

Future<void> setupAuthInjector() async {
  sl.registerLazySingleton<AuthService>(() => AuthService());
  sl.registerLazySingleton<PhoneOtpService>(() => const UnimplementedPhoneOtpService());
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl<AuthService>()));
  sl.registerFactory<AuthBloc>(() => AuthBloc(sl<AuthRepository>()));
}
