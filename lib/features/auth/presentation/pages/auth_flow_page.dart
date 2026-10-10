import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/error/failure.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/auth_flow_bloc.dart';
import '../bloc/auth_flow_event.dart';
import '../bloc/auth_flow_state.dart';
import '../widgets/landing_step.dart';
import '../widgets/otp_entry_step.dart';
import '../widgets/phone_entry_step.dart';
import '../widgets/sign_in_choice_step.dart';

/// `auth-flow-spec.md`'s Landing -> {Create Account, Sign In} flow. One
/// bloc + one Scaffold, body switched on `state.step` (same convention as
/// `QuizBuilderPage`/`OnboardingPage`) — the one exception is the "link
/// Google/Apple" screen, which is its own gated route (`/link-accounts`,
/// see `LinkAccountsPage`) rather than a step here, since by the time it's
/// relevant the user is already signed in and `AppGateCubit` owns getting
/// them there.
class AuthFlowPage extends StatelessWidget {
  const AuthFlowPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthFlowBloc>(),
      child: const _AuthFlowView(),
    );
  }
}

class _AuthFlowView extends StatelessWidget {
  const _AuthFlowView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: null,
      body: SafeArea(
        child: BlocListener<AuthFlowBloc, AuthFlowState>(
          listenWhen: (previous, current) =>
              (current.actionFailure != null &&
                  current.actionFailure != previous.actionFailure) ||
              (current.promptAccountCreation && !previous.promptAccountCreation),
          listener: (context, state) async {
            if (state.promptAccountCreation) {
              final bloc = context.read<AuthFlowBloc>();
              final createAccount = await showDialog<bool>(
                context: context,
                barrierDismissible: false,
                builder: (dialogContext) => AlertDialog(
                  title: Text(l10n.accountNotFoundTitle),
                  content: Text(l10n.accountNotFoundMessage),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      child: Text(l10n.noAction),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      child: Text(l10n.yesAction),
                    ),
                  ],
                ),
              );
              bloc.add(
                createAccount == true
                    ? const AuthFlowAccountCreationConfirmed()
                    : const AuthFlowAccountCreationDeclined(),
              );
              return;
            }

            final failure = state.actionFailure;
            if (failure != null) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(_messageFor(failure, l10n))));
            }
          },
          child: BlocBuilder<AuthFlowBloc, AuthFlowState>(
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (state.step != AuthFlowStep.landing)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => context.read<AuthFlowBloc>().add(const AuthFlowBackRequested()),
                          icon: const Icon(Icons.arrow_back_ios_new, size: 16),
                        ),
                      ),
                    Expanded(
                      // `LandingStep` fills the available height itself
                      // (via `Spacer`s, like the hero screen it replaces),
                      // so it can't be wrapped in a scroll view — the other
                      // steps are compact (`MainAxisSize.min`) and safe to
                      // center/scroll.
                      child: state.step == AuthFlowStep.landing
                          ? const LandingStep()
                          : Center(
                              child: SingleChildScrollView(
                                child: switch (state.step) {
                                  AuthFlowStep.landing => const LandingStep(),
                                  AuthFlowStep.createPhoneEntry => const PhoneEntryStep(),
                                  AuthFlowStep.createOtpEntry => const OtpEntryStep(),
                                  AuthFlowStep.signInChoice => const SignInChoiceStep(),
                                  AuthFlowStep.signInPhoneEntry => const PhoneEntryStep(),
                                  AuthFlowStep.signInOtpEntry => const OtpEntryStep(),
                                },
                              ),
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  String _messageFor(Failure failure, AppLocalizations l10n) {
    if (failure is BusinessRuleFailure) {
      return switch (failure.code) {
        'phone-account-exists' => l10n.phoneAccountExistsMessage,
        'orphan-oauth-account' => l10n.orphanOAuthAccountMessage,
        'invalid-verification-code' => l10n.invalidVerificationCodeMessage,
        'session-expired' => l10n.sessionExpiredMessage,
        'too-many-requests' || 'quota-exceeded' => l10n.tooManyRequestsMessage,
        'invalid-phone-number' => l10n.invalidPhoneNumberMessage,
        _ => l10n.genericErrorTitle,
      };
    }
    return l10n.genericErrorTitle;
  }
}
