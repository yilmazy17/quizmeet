import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../domain/entities/extended_info_options.dart';
import '../bloc/onboarding_bloc.dart';
import '../bloc/onboarding_event.dart';
import '../extended_info_labels.dart';

class ExtendedInfoStep extends StatefulWidget {
  const ExtendedInfoStep({super.key});

  @override
  State<ExtendedInfoStep> createState() => _ExtendedInfoStepState();
}

class _ExtendedInfoStepState extends State<ExtendedInfoStep> {
  late final TextEditingController _jobController;
  late final TextEditingController _schoolController;
  late final TextEditingController _heightController;
  late final TextEditingController _religionController;

  @override
  void initState() {
    super.initState();
    final info = context.read<OnboardingBloc>().state.draft.extendedInfo;
    _jobController = TextEditingController(text: info.job);
    _schoolController = TextEditingController(text: info.school);
    _heightController = TextEditingController(
      text: info.height?.toString() ?? '',
    );
    _religionController = TextEditingController(text: info.religion);
  }

  @override
  void dispose() {
    _jobController.dispose();
    _schoolController.dispose();
    _heightController.dispose();
    _religionController.dispose();
    super.dispose();
  }

  void _emit(OnboardingExtendedInfoChanged event) =>
      context.read<OnboardingBloc>().add(event);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final labelStyle = Theme.of(
      context,
    ).textTheme.labelSmall?.copyWith(color: brand.muted);
    final draft = context.watch<OnboardingBloc>().state.draft.extendedInfo;

    return ListView(
      children: [
        Text(l10n.jobLabel, style: labelStyle),
        const SizedBox(height: 6),
        TextField(
          controller: _jobController,
          decoration: InputDecoration(hintText: l10n.jobPlaceholder),
          onChanged: (value) =>
              _emit(OnboardingExtendedInfoChanged(job: value)),
        ),
        const SizedBox(height: 16),
        Text(l10n.schoolLabel, style: labelStyle),
        const SizedBox(height: 6),
        TextField(
          controller: _schoolController,
          decoration: InputDecoration(hintText: l10n.schoolPlaceholder),
          onChanged: (value) =>
              _emit(OnboardingExtendedInfoChanged(school: value)),
        ),
        const SizedBox(height: 16),
        Text(l10n.heightLabel, style: labelStyle),
        const SizedBox(height: 6),
        TextField(
          controller: _heightController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(hintText: l10n.heightPlaceholder),
          onChanged: (value) =>
              _emit(OnboardingExtendedInfoChanged(height: int.tryParse(value))),
        ),
        const SizedBox(height: 16),
        Text(l10n.relationshipGoalLabel, style: labelStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            AppChip(
              label: l10n.relationshipGoalSerious,
              selected: draft.relationshipGoal == RelationshipGoal.serious,
              onTap: () => _emit(
                const OnboardingExtendedInfoChanged(
                  relationshipGoal: RelationshipGoal.serious,
                ),
              ),
            ),
            AppChip(
              label: l10n.relationshipGoalCasual,
              selected: draft.relationshipGoal == RelationshipGoal.casual,
              onTap: () => _emit(
                const OnboardingExtendedInfoChanged(
                  relationshipGoal: RelationshipGoal.casual,
                ),
              ),
            ),
            AppChip(
              label: l10n.relationshipGoalNotSureYet,
              selected: draft.relationshipGoal == RelationshipGoal.notSureYet,
              onTap: () => _emit(
                const OnboardingExtendedInfoChanged(
                  relationshipGoal: RelationshipGoal.notSureYet,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.smokingLabel, style: labelStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            AppChip(
              label: l10n.smokingNotUsing,
              selected: draft.smoking == SmokingStatus.notUsing,
              onTap: () => _emit(
                const OnboardingExtendedInfoChanged(
                  smoking: SmokingStatus.notUsing,
                ),
              ),
            ),
            AppChip(
              label: l10n.smokingSocial,
              selected: draft.smoking == SmokingStatus.social,
              onTap: () => _emit(
                const OnboardingExtendedInfoChanged(
                  smoking: SmokingStatus.social,
                ),
              ),
            ),
            AppChip(
              label: l10n.smokingRegular,
              selected: draft.smoking == SmokingStatus.regular,
              onTap: () => _emit(
                const OnboardingExtendedInfoChanged(
                  smoking: SmokingStatus.regular,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.drinkingLabel, style: labelStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            AppChip(
              label: l10n.drinkingNotUsing,
              selected: draft.drinking == DrinkingStatus.notUsing,
              onTap: () => _emit(
                const OnboardingExtendedInfoChanged(
                  drinking: DrinkingStatus.notUsing,
                ),
              ),
            ),
            AppChip(
              label: l10n.drinkingSocial,
              selected: draft.drinking == DrinkingStatus.social,
              onTap: () => _emit(
                const OnboardingExtendedInfoChanged(
                  drinking: DrinkingStatus.social,
                ),
              ),
            ),
            AppChip(
              label: l10n.drinkingRegular,
              selected: draft.drinking == DrinkingStatus.regular,
              onTap: () => _emit(
                const OnboardingExtendedInfoChanged(
                  drinking: DrinkingStatus.regular,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.religionLabel, style: labelStyle),
        const SizedBox(height: 6),
        TextField(
          controller: _religionController,
          decoration: InputDecoration(hintText: l10n.religionPlaceholder),
          onChanged: (value) =>
              _emit(OnboardingExtendedInfoChanged(religion: value)),
        ),
        const SizedBox(height: 16),
        Text(l10n.zodiacSignLabel, style: labelStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: ZodiacSign.values.map((sign) {
            return AppChip(
              label: zodiacSignLabel(l10n, sign),
              selected: draft.zodiacSign == sign,
              onTap: () =>
                  _emit(OnboardingExtendedInfoChanged(zodiacSign: sign)),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
