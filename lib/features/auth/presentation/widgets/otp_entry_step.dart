import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';

import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
import '../bloc/auth_flow_bloc.dart';
import '../bloc/auth_flow_event.dart';

/// Shared by both the Create Account and Sign In phone sub-flows.
class OtpEntryStep extends StatefulWidget {
  const OtpEntryStep({super.key});

  @override
  State<OtpEntryStep> createState() => _OtpEntryStepState();
}

class _OtpEntryStepState extends State<OtpEntryStep> {
  late final TextEditingController _codeController;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(
      text: context.read<AuthFlowBloc>().state.otpCode,
    );
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final state = context.watch<AuthFlowBloc>().state;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.otpCodeLabel,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: brand.muted),
        ),
        const SizedBox(height: 12),

        // 6 Haneli Kutulu OTP Giriş Alanı
        Center(
          child: Pinput(
            length: 6,
            controller: _codeController,
            keyboardType: TextInputType.number,
            autofocus: true,

            // Temel kutu stili (Tasarım sistemine göre renkleri düzenleyebilirsin)
            defaultPinTheme: PinTheme(
              width: 48,
              height: 54,
              textStyle: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: brand.muted.withValues(alpha: 0.3)),
              ),
            ),

            // Odaklanılan kutu stili
            focusedPinTheme: PinTheme(
              width: 48,
              height: 54,
              textStyle: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Theme.of(context).primaryColor,
                  width: 2,
                ),
              ),
            ),

            // Her tuşa basıldığında Bloc'u bilgilendirir
            onChanged: (value) {
              context.read<AuthFlowBloc>().add(AuthFlowOtpCodeChanged(value));
            },

            // 6 hane tamamlandığında klavyedeki "Tamam" veya otomatik tetikleme için
            onCompleted: (pin) {
              context.read<AuthFlowBloc>().add(AuthFlowOtpCodeChanged(pin));
              if (state.canVerifyCode) {
                context.read<AuthFlowBloc>().add(
                  const AuthFlowVerifyCodeRequested(),
                );
              }
            },
          ),
        ),

        const SizedBox(height: 24),

        // Verify Butonu (6 hane dolduğunda state.canVerifyCode true olacağı için aktifleşir)
        AppPrimaryButton(
          label: l10n.verifyCodeAction,
          isLoading: state.isSubmitting,
          onPressed: state.canVerifyCode
              ? () => context.read<AuthFlowBloc>().add(
                  const AuthFlowVerifyCodeRequested(),
                )
              : null,
        ),
        const SizedBox(height: 10),

        AppSecondaryButton(
          label: l10n.resendCodeAction,
          isLoading: false,
          onPressed: state.isSubmitting
              ? null
              : () => context.read<AuthFlowBloc>().add(
                  const AuthFlowSendCodeRequested(),
                ),
        ),
      ],
    );
  }
}
