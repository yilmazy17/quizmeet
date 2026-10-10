import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../domain/entities/gender.dart';
import '../bloc/onboarding_bloc.dart';
import '../bloc/onboarding_event.dart';

class PreferencesStep extends StatelessWidget {
  const PreferencesStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final labelStyle = Theme.of(
      context,
    ).textTheme.labelSmall?.copyWith(color: brand.muted);
    final draft = context.watch<OnboardingBloc>().state.draft;

    return ListView(
      children: [
        Text(l10n.interestedInGenderLabel, style: labelStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            AppChip(
              label: l10n.genderMale,
              selected: draft.interestedInGender == GenderFilter.male,
              onTap: () => context.read<OnboardingBloc>().add(
                const OnboardingPreferencesChanged(
                  interestedInGender: GenderFilter.male,
                ),
              ),
            ),
            AppChip(
              label: l10n.genderFemale,
              selected: draft.interestedInGender == GenderFilter.female,
              onTap: () => context.read<OnboardingBloc>().add(
                const OnboardingPreferencesChanged(
                  interestedInGender: GenderFilter.female,
                ),
              ),
            ),
            AppChip(
              label: l10n.genderEveryone,
              selected: draft.interestedInGender == GenderFilter.everyone,
              onTap: () => context.read<OnboardingBloc>().add(
                const OnboardingPreferencesChanged(
                  interestedInGender: GenderFilter.everyone,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(l10n.meetableByGenderLabel, style: labelStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            AppChip(
              label: l10n.genderMale,
              selected: draft.meetableByGender == GenderFilter.male,
              onTap: () => context.read<OnboardingBloc>().add(
                const OnboardingPreferencesChanged(
                  meetableByGender: GenderFilter.male,
                ),
              ),
            ),
            AppChip(
              label: l10n.genderFemale,
              selected: draft.meetableByGender == GenderFilter.female,
              onTap: () => context.read<OnboardingBloc>().add(
                const OnboardingPreferencesChanged(
                  meetableByGender: GenderFilter.female,
                ),
              ),
            ),
            AppChip(
              label: l10n.genderEveryone,
              selected: draft.meetableByGender == GenderFilter.everyone,
              onTap: () => context.read<OnboardingBloc>().add(
                const OnboardingPreferencesChanged(
                  meetableByGender: GenderFilter.everyone,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
