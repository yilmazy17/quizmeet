import '../../core/di/injector.dart';
import '../../services/auth_service.dart';
import '../../services/purchases_service.dart';
import 'data/repositories/premium_repository_impl.dart';
import 'domain/repositories/premium_repository.dart';
import 'presentation/bloc/premium_bloc.dart';

Future<void> setupPremiumInjector() async {
  sl.registerLazySingleton<PremiumRepository>(
    () => PremiumRepositoryImpl(authService: sl<AuthService>(), purchasesService: sl<PurchasesService>()),
  );
  sl.registerFactory<PremiumBloc>(() => PremiumBloc(sl<PremiumRepository>()));
}
