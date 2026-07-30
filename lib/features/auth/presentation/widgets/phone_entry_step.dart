import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
  late final TextEditingController _phoneController;

  /// Defaults to Turkey per spec. Must be a State field, not a local inside
  /// `build()` — a local would reset to '+90' on every rebuild, silently
  /// discarding whatever the user picked.
  String _selectedCountryCode = '+90';

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(
      text: context.read<AuthFlowBloc>().state.phoneNumber,
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _notifyPhoneNumberChanged() {
    context.read<AuthFlowBloc>().add(
          AuthFlowPhoneNumberChanged('$_selectedCountryCode${_phoneController.text}'),
        );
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
          l10n.phoneNumberLabel,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: brand.muted),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            hintText: '555 123 4567',
            prefixIcon: CountryCodePicker(
              onChanged: (country) {
                setState(() => _selectedCountryCode = country.dialCode ?? '+90');
                _notifyPhoneNumberChanged();
              },
              initialSelection: 'TR',
              favorite: const ['+90', 'TR'],
              showCountryOnly: false,
              showOnlyCountryWhenClosed: false,
              alignLeft: false,
              padding: EdgeInsets.zero,
              textStyle: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          onChanged: (_) => _notifyPhoneNumberChanged(),
          onSubmitted: (_) {
            if (state.canSendCode) {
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
          onPressed: state.canSendCode
              ? () => context.read<AuthFlowBloc>().add(
                  const AuthFlowSendCodeRequested(),
                )
              : null,
        ),
      ],
    );
  }
}
