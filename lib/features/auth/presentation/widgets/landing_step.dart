import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
import '../../../../shared/widgets/quizmeet_logo.dart';
import '../bloc/auth_flow_bloc.dart';
import '../bloc/auth_flow_event.dart';

class LandingStep extends StatelessWidget {
  const LandingStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    return Column(
      children: [
        const Spacer(flex: 3),
        const QuizmeetLogo(),
        const SizedBox(height: 8),
        Text(
          l10n.appTagline,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: brand.muted),
        ),
        const Spacer(flex: 4),
        AppPrimaryButton(
          label: l10n.landingCreateAccountAction,
          onPressed: () => context.read<AuthFlowBloc>().add(const AuthFlowCreateAccountTapped()),
        ),
        const SizedBox(height: 10),
        AppSecondaryButton(
          label: l10n.landingSignInAction,
          onPressed: () => context.read<AuthFlowBloc>().add(const AuthFlowSignInTapped()),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.authTermsNote,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: brand.muted),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
