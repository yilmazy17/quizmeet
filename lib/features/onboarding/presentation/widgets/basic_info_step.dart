import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../domain/entities/onboarding_draft.dart';
import '../../domain/entities/gender.dart';
import '../bloc/onboarding_bloc.dart';
import '../bloc/onboarding_event.dart';

class BasicInfoStep extends StatefulWidget {
  const BasicInfoStep({super.key});

  @override
  State<BasicInfoStep> createState() => _BasicInfoStepState();
}

class _BasicInfoStepState extends State<BasicInfoStep> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: context.read<OnboardingBloc>().state.draft.fullName,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final draft = context.watch<OnboardingBloc>().state.draft;

    return ListView(
      children: [
        Text(
          l10n.fullNameLabel,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: brand.muted),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          onChanged: (value) => context.read<OnboardingBloc>().add(
            OnboardingBasicInfoChanged(fullName: value),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          l10n.birthdayLabel,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: brand.muted),
        ),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: () async {
            final now = DateTime.now();
            final lastEligibleBirthday = latestEligibleBirthday(now);
            final savedBirthday = draft.birthday;
            final picked = await showDatePicker(
              context: context,
              initialDate:
                  savedBirthday != null &&
                      isEligibleOnboardingBirthday(savedBirthday, now)
                  ? savedBirthday
                  : lastEligibleBirthday,
              firstDate: DateTime(now.year - 100),
              lastDate: lastEligibleBirthday,
            );
            if (picked != null && context.mounted) {
              context.read<OnboardingBloc>().add(
                OnboardingBasicInfoChanged(birthday: picked),
              );
            }
          },
          child: InputDecorator(
            decoration: const InputDecoration(),
            child: Text(
              draft.birthday == null
                  ? l10n.birthdayPlaceholder
                  : '${draft.birthday!.day.toString().padLeft(2, '0')} / '
                        '${draft.birthday!.month.toString().padLeft(2, '0')} / '
                        '${draft.birthday!.year}',
              style: TextStyle(
                color: draft.birthday == null ? brand.muted : null,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          l10n.genderLabel,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: brand.muted),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            AppChip(
              label: l10n.genderMale,
              selected: draft.gender == Gender.male,
              onTap: () => context.read<OnboardingBloc>().add(
                const OnboardingBasicInfoChanged(gender: Gender.male),
              ),
            ),
            AppChip(
              label: l10n.genderFemale,
              selected: draft.gender == Gender.female,
              onTap: () => context.read<OnboardingBloc>().add(
                const OnboardingBasicInfoChanged(gender: Gender.female),
              ),
            ),
            AppChip(
              label: l10n.genderUnspecified,
              selected: draft.gender == Gender.unspecified,
              onTap: () => context.read<OnboardingBloc>().add(
                const OnboardingBasicInfoChanged(gender: Gender.unspecified),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
