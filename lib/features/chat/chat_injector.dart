import 'package:shared_preferences/shared_preferences.dart';

import '../../core/di/injector.dart';
import '../../services/auth_service.dart';
import 'data/chat_local_cache_service.dart';
import 'data/repositories/chat_repository_impl.dart';
import 'domain/repositories/chat_repository.dart';
import 'presentation/bloc/chat_list_bloc.dart';
import 'presentation/bloc/chat_thread_bloc.dart';

Future<void> setupChatInjector() async {
  sl.registerLazySingleton<ChatLocalCacheService>(
    () => ChatLocalCacheService(sl<SharedPreferences>()),
  );
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(
      authService: sl<AuthService>(),
      localCache: sl<ChatLocalCacheService>(),
    ),
  );
  sl.registerFactory<ChatListBloc>(() => ChatListBloc(sl<ChatRepository>()));
  sl.registerFactory<ChatThreadBloc>(
    () => ChatThreadBloc(sl<ChatRepository>(), sl<AuthService>()),
  );
}
