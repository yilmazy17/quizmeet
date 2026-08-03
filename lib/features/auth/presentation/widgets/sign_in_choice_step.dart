import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
import '../bloc/auth_flow_bloc.dart';
import '../bloc/auth_flow_event.dart';

class SignInChoiceStep extends StatelessWidget {
  const SignInChoiceStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AuthFlowBloc>().state;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSecondaryButton(
          label: l10n.continueWithGoogle,
          isLoading: state.isSubmitting,
          leading: _ProviderDot(color: null),
          onPressed: () => context.read<AuthFlowBloc>().add(
            const AuthFlowGoogleSignInRequested(),
          ),
        ),
        if (defaultTargetPlatform != TargetPlatform.android) ...[
          const SizedBox(height: 10),
          AppSecondaryButton(
            label: l10n.continueWithApple,
            isLoading: state.isSubmitting,
            leading: _ProviderDot(
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: () => context.read<AuthFlowBloc>().add(
              const AuthFlowAppleSignInRequested(),
            ),
          ),
        ],
        const SizedBox(height: 10),
        AppSecondaryButton(
          label: l10n.continueWithPhoneNumber,
          onPressed: () => context.read<AuthFlowBloc>().add(
            const AuthFlowPhoneSignInTapped(),
          ),
        ),
      ],
    );
  }
}

/// The design's abstract `.dot-ic` OAuth button icon: a gradient-filled
/// square for Google, or a solid `ink`-colored one (`.dark-ic`) for Apple.
class _ProviderDot extends StatelessWidget {
  const _ProviderDot({required this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        gradient: color == null ? brand.gradient : null,
        color: color,
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }
}
