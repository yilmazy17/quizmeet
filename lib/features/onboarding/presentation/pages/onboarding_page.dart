import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app_gate_cubit.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/step_progress_bar.dart';
import '../bloc/onboarding_bloc.dart';
import '../bloc/onboarding_event.dart';
import '../bloc/onboarding_state.dart';
import '../widgets/basic_info_step.dart';
import '../widgets/extended_info_step.dart';
import '../widgets/photos_step.dart';
import '../widgets/preferences_step.dart';

/// `2. Onboarding` in the design system: basic info -> preferences ->
/// photos -> optional extended info, one `OnboardingBloc` for the whole
/// wizard since every step contributes to the same draft submitted at the
/// end.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<OnboardingBloc>(),
      child: const _OnboardingView(),
    );
  }
}

class _OnboardingView extends StatelessWidget {
  const _OnboardingView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<OnboardingBloc, OnboardingState>(
          listenWhen: (previous, current) =>
              (current.actionFailure != null &&
                  current.actionFailure != previous.actionFailure) ||
              (current.isComplete && !previous.isComplete),
          listener: (context, state) {
            if (state.isComplete) {
              context.read<AppGateCubit>().refresh();
              return;
            }
            if (state.actionFailure != null) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l10n.genericErrorTitle)));
            }
          },
          builder: (context, state) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 72,
                            child: state.currentStep > 0
                                ? Align(
                                    alignment: Alignment.centerLeft,
                                    child: IconButton(
                                      padding: EdgeInsets.zero,
                                      onPressed: () =>
                                          context.read<OnboardingBloc>().add(
                                            const OnboardingStepBackRequested(),
                                          ),
                                      icon: const Icon(
                                        Icons.arrow_back_ios_new,
                                        size: 16,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          Expanded(
                            child: Text(
                              l10n.onboardingStepIndicator(
                                state.currentStep + 1,
                                kOnboardingStepCount,
                              ),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(color: brand.muted),
                            ),
                          ),
                          SizedBox(
                            width: 72,
                            child: state.isLastStep
                                ? TextButton(
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      alignment: Alignment.centerRight,
                                    ),
                                    onPressed: () =>
                                        context.read<OnboardingBloc>().add(
                                          const OnboardingStepNextRequested(),
                                        ),
                                    child: Text(
                                      l10n.skipAction,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _titleFor(state.currentStep, l10n),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      StepProgressBar(
                        current: state.currentStep,
                        total: kOnboardingStepCount,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: switch (state.currentStep) {
                      0 => const BasicInfoStep(),
                      1 => const PreferencesStep(),
                      2 => const PhotosStep(),
                      _ => const ExtendedInfoStep(),
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                  child: AppPrimaryButton(
                    label: state.isLastStep
                        ? l10n.saveAndContinueAction
                        : l10n.continueAction,
                    isLoading: state.isSubmitting,
                    onPressed: state.canProceedFromCurrentStep
                        ? () => context.read<OnboardingBloc>().add(
                            const OnboardingStepNextRequested(),
                          )
                        : null,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _titleFor(int step, AppLocalizations l10n) => switch (step) {
    0 => l10n.onboardingStep1Title,
    1 => l10n.onboardingStep2Title,
    2 => l10n.onboardingStep3Title,
    _ => l10n.onboardingStep4Title,
  };
}
