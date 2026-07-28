import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../../features/auth/presentation/bloc/auth_event.dart';
import '../../../features/auth/presentation/bloc/auth_state.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_primary_button.dart';

/// Stand-in landing screen shown once signed in. Gets replaced by the real
/// routing decision (onboarding vs. browse) once those features land.
class TemporaryHomePage extends StatelessWidget {
  const TemporaryHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final user = state.user;
            final name = user?.displayName ?? user?.email ?? '';
            final initial = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?';
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppAvatar(label: initial, size: 64),
                    const SizedBox(height: 16),
                    Text(
                      l10n.signedInAs(name),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 24),
                    AppPrimaryButton(
                      label: l10n.signOut,
                      isLoading: state.isAuthenticating,
                      onPressed: () => context.read<AuthBloc>().add(const AuthSignOutRequested()),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
