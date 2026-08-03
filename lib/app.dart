import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'app_gate_cubit.dart';
import 'core/di/injector.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/location/domain/repositories/location_repository.dart';
import 'features/onboarding/domain/repositories/onboarding_repository.dart';
import 'features/quiz_builder/domain/repositories/quiz_builder_repository.dart';
import 'l10n/generated/app_localizations.dart';
import 'routes.dart';
import 'services/settings_service.dart';
import 'services/notification_service.dart';
import 'settings_cubit.dart';

class QuizmeetApp extends StatefulWidget {
  const QuizmeetApp({super.key});
  @override
  State<QuizmeetApp> createState() => _QuizmeetAppState();
}

class _QuizmeetAppState extends State<QuizmeetApp> {
  late final AuthBloc _authBloc;
  late final AppGateCubit _appGateCubit;
  late final SettingsCubit _settingsCubit;
  late final GoRouter _router;
  NotificationService? _notificationService;
  StreamSubscription? _notificationAuthSubscription;
  StreamSubscription<AppGateState>? _notificationGateSubscription;

  @override
  void initState() {
    super.initState();
    _authBloc = sl<AuthBloc>()..add(const AuthStarted());
    _appGateCubit = AppGateCubit(
      _authBloc,
      sl<OnboardingRepository>(),
      sl<QuizBuilderRepository>(),
      sl<LocationRepository>(),
    );
    _settingsCubit = SettingsCubit(sl<SettingsService>());
    _router = createAppRouter(_appGateCubit);
    if (sl.isRegistered<NotificationService>()) {
      _notificationService = sl<NotificationService>()..attachRouter(_router);
      _notificationAuthSubscription = _authBloc.stream.listen((state) {
        _notificationService?.syncUser(state.user?.uid);
      });
      _notificationGateSubscription = _appGateCubit.stream.listen((state) {
        _notificationService?.setAppReady(state.status == AppGateStatus.ready);
      });
      _notificationService?.setAppReady(
        _appGateCubit.state.status == AppGateStatus.ready,
      );
    }
  }

  @override
  void dispose() {
    _notificationAuthSubscription?.cancel();
    _notificationGateSubscription?.cancel();
    _notificationService?.dispose();
    _appGateCubit.close();
    _authBloc.close();
    _settingsCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider.value(value: _appGateCubit),
        BlocProvider.value(value: _settingsCubit),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        bloc: _settingsCubit,
        builder: (context, settings) => MaterialApp.router(
          onGenerateTitle: (context) => AppLocalizations.of(context).appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.themeMode,
          locale: settings.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: _router,
        ),
      ),
    );
  }
}
