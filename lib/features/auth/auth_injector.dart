import '../../core/di/injector.dart';
import '../../services/auth_service.dart';
import '../../services/phone_otp_service.dart';
import '../../services/purchases_service.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'presentation/bloc/auth_bloc.dart';
import 'presentation/bloc/auth_flow_bloc.dart';
import 'presentation/cubit/link_accounts_cubit.dart';

Future<void> setupAuthInjector() async {
  sl.registerLazySingleton<AuthService>(() => AuthService());
  sl.registerLazySingleton<PhoneOtpService>(() => FirebasePhoneOtpService());
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl<AuthService>(), sl<PhoneOtpService>()));
  sl.registerFactory<AuthBloc>(() => AuthBloc(sl<AuthRepository>(), sl<PurchasesService>()));
  sl.registerFactory<AuthFlowBloc>(() => AuthFlowBloc(sl<AuthRepository>()));
  sl.registerFactory<LinkAccountsCubit>(() => LinkAccountsCubit(sl<AuthRepository>()));
}
