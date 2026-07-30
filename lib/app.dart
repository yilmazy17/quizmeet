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

class QuizmeetApp extends StatefulWidget {
  const QuizmeetApp({super.key});

  @override
  State<QuizmeetApp> createState() => _QuizmeetAppState();
}

class _QuizmeetAppState extends State<QuizmeetApp> {
  late final AuthBloc _authBloc;
  late final AppGateCubit _appGateCubit;
  late final GoRouter _router;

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
    _router = createAppRouter(_appGateCubit);
  }

  @override
  void dispose() {
    _appGateCubit.close();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider.value(value: _appGateCubit),
      ],
      child: MaterialApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context).appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: _router,
      ),
    );
  }
}
