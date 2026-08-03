import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app_gate_cubit.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
import '../../domain/entities/app_user.dart';
import '../cubit/link_accounts_cubit.dart';
import '../cubit/link_accounts_state.dart';

/// `auth-flow-spec.md`'s optional "link your account" step. Its own gated
/// route (see `AppGateCubit.needsAccountLinkPrompt`/`routes.dart`) rather
/// than a step in `AuthFlowPage`, since it only applies once a real,
/// non-orphan sign-in has already landed.
class LinkAccountsPage extends StatelessWidget {
  const LinkAccountsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LinkAccountsCubit>(),
      child: const _LinkAccountsView(),
    );
  }
}

class _LinkAccountsView extends StatelessWidget {
  const _LinkAccountsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: BlocConsumer<LinkAccountsCubit, LinkAccountsState>(
            listenWhen: (previous, current) => current.notice != null,
            listener: (context, state) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text(_messageFor(state.notice!, l10n))),
                );
            },
            builder: (context, state) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.linkAccountsTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.linkAccountsSubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: brand.muted),
                  ),
                  const SizedBox(height: 28),
                  AppSecondaryButton(
                    label:
                        state.linkedProviders.contains(AuthProviderType.google)
                        ? l10n.linkedWithGoogleAction
                        : l10n.linkWithGoogleAction,
                    isLoading: state.isLinkingGoogle,
                    trailing:
                        state.linkedProviders.contains(AuthProviderType.google)
                        ? const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 20,
                          )
                        : null,
                    onPressed:
                        state.linkedProviders.contains(AuthProviderType.google)
                        ? null
                        : () => context.read<LinkAccountsCubit>().linkGoogle(),
                  ),
                  if (defaultTargetPlatform != TargetPlatform.android) ...[
                    const SizedBox(height: 10),
                    AppSecondaryButton(
                      label:
                          state.linkedProviders.contains(AuthProviderType.apple)
                          ? l10n.linkedWithAppleAction
                          : l10n.linkWithAppleAction,
                      isLoading: state.isLinkingApple,
                      trailing:
                          state.linkedProviders.contains(AuthProviderType.apple)
                          ? const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 20,
                            )
                          : null,
                      onPressed:
                          state.linkedProviders.contains(AuthProviderType.apple)
                          ? null
                          : () => context.read<LinkAccountsCubit>().linkApple(),
                    ),
                  ],
                  const SizedBox(height: 24),
                  AppPrimaryButton(
                    label: l10n.continueAction,
                    onPressed: () =>
                        context.read<AppGateCubit>().dismissAccountLinkPrompt(),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  String _messageFor(Failure failure, AppLocalizations l10n) {
    if (failure is BusinessRuleFailure &&
        (failure.code == 'credential-already-in-use' ||
            failure.code == 'provider-already-linked')) {
      return l10n.credentialAlreadyLinkedMessage;
    }
    return l10n.genericErrorTitle;
  }
}
