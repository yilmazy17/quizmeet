import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../bloc/auth_flow_bloc.dart';
import '../bloc/auth_flow_event.dart';

/// Shared by both the Create Account and Sign In phone sub-flows — the
/// bloc already knows which one it's in via `state.step`.
class PhoneEntryStep extends StatefulWidget {
  const PhoneEntryStep({super.key});

  @override
  State<PhoneEntryStep> createState() => _PhoneEntryStepState();
}

class _PhoneEntryStepState extends State<PhoneEntryStep> {
  late final PhoneController _phoneController;

  /// Gates the send button independently of the bloc's own (much looser)
  /// `canSendCode` length check — real per-country validation is what
  /// actually cuts down on wrong numbers reaching the SMS provider.
  bool _isValid = false;

  @override
  void initState() {
    super.initState();
    _phoneController = PhoneController(
      initialValue: _parseInitial(context.read<AuthFlowBloc>().state.phoneNumber),
    );
    _isValid = _phoneController.value.isValid();
  }

  /// Defaults to Turkey per spec. Falls back to a blank TR number if the
  /// bloc's stored value isn't parseable (e.g. left mid-edit before a
  /// "back" navigation).
  PhoneNumber _parseInitial(String raw) {
    if (raw.isEmpty) return const PhoneNumber(isoCode: IsoCode.TR, nsn: '');
    try {
      return PhoneNumber.parse(raw);
    } catch (_) {
      return const PhoneNumber(isoCode: IsoCode.TR, nsn: '');
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _handleChanged(PhoneNumber phoneNumber) {
    setState(() => _isValid = phoneNumber.isValid());
    context.read<AuthFlowBloc>().add(
          AuthFlowPhoneNumberChanged(phoneNumber.international),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final state = context.watch<AuthFlowBloc>().state;
    final canSend = state.canSendCode && _isValid;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.phoneNumberLabel,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: brand.muted),
        ),
        const SizedBox(height: 6),
        PhoneFormField(
          controller: _phoneController,
          countryButtonStyle: const CountryButtonStyle(showIsoCode: false),
          validator: PhoneValidator.compose([
            PhoneValidator.required(context),
            PhoneValidator.valid(context),
          ]),
          decoration: const InputDecoration(hintText: '555 123 4567'),
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          onChanged: _handleChanged,
          onSubmitted: (_) {
            if (canSend) {
              context.read<AuthFlowBloc>().add(
                const AuthFlowSendCodeRequested(),
              );
            }
          },
        ),
        const SizedBox(height: 18),
        AppPrimaryButton(
          label: l10n.sendCodeAction,
          isLoading: state.isSubmitting,
          onPressed: canSend
              ? () => context.read<AuthFlowBloc>().add(
                  const AuthFlowSendCodeRequested(),
                )
              : null,
        ),
      ],
    );
  }
}
