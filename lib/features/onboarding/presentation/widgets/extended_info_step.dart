import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../domain/entities/extended_info_options.dart';
import '../bloc/onboarding_bloc.dart';
import '../bloc/onboarding_event.dart';

class ExtendedInfoStep extends StatefulWidget {
  const ExtendedInfoStep({super.key});

  @override
  State<ExtendedInfoStep> createState() => _ExtendedInfoStepState();
}

class _ExtendedInfoStepState extends State<ExtendedInfoStep> {
  late final TextEditingController _jobController;
  late final TextEditingController _schoolController;
  late final TextEditingController _cityController;
  late final TextEditingController _heightController;
  late final TextEditingController _religionController;

  @override
  void initState() {
    super.initState();
    final info = context.read<OnboardingBloc>().state.draft.extendedInfo;
    _jobController = TextEditingController(text: info.job);
    _schoolController = TextEditingController(text: info.school);
    _cityController = TextEditingController(text: info.city);
    _heightController = TextEditingController(text: info.height?.toString() ?? '');
    _religionController = TextEditingController(text: info.religion);
  }

  @override
  void dispose() {
    _jobController.dispose();
    _schoolController.dispose();
    _cityController.dispose();
    _heightController.dispose();
    _religionController.dispose();
    super.dispose();
  }

  void _emit(OnboardingExtendedInfoChanged event) => context.read<OnboardingBloc>().add(event);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final labelStyle = Theme.of(context).textTheme.labelSmall?.copyWith(color: brand.muted);
    final draft = context.watch<OnboardingBloc>().state.draft.extendedInfo;

    return ListView(
      children: [
        Text(l10n.jobLabel, style: labelStyle),
        const SizedBox(height: 6),
        TextField(
          controller: _jobController,
          decoration: InputDecoration(hintText: l10n.jobPlaceholder),
          onChanged: (value) => _emit(OnboardingExtendedInfoChanged(job: value)),
        ),
        const SizedBox(height: 16),
        Text(l10n.schoolLabel, style: labelStyle),
        const SizedBox(height: 6),
        TextField(
          controller: _schoolController,
          decoration: InputDecoration(hintText: l10n.schoolPlaceholder),
          onChanged: (value) => _emit(OnboardingExtendedInfoChanged(school: value)),
        ),
        const SizedBox(height: 16),
        Text(l10n.cityLabel, style: labelStyle),
        const SizedBox(height: 6),
        TextField(
          controller: _cityController,
          decoration: InputDecoration(hintText: l10n.cityPlaceholder),
          onChanged: (value) => _emit(OnboardingExtendedInfoChanged(city: value)),
        ),
        const SizedBox(height: 16),
        Text(l10n.heightLabel, style: labelStyle),
        const SizedBox(height: 6),
        TextField(
          controller: _heightController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(hintText: l10n.heightPlaceholder),
          onChanged: (value) => _emit(OnboardingExtendedInfoChanged(height: int.tryParse(value))),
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
              onTap: () => _emit(const OnboardingExtendedInfoChanged(relationshipGoal: RelationshipGoal.serious)),
            ),
            AppChip(
              label: l10n.relationshipGoalCasual,
              selected: draft.relationshipGoal == RelationshipGoal.casual,
              onTap: () => _emit(const OnboardingExtendedInfoChanged(relationshipGoal: RelationshipGoal.casual)),
            ),
            AppChip(
              label: l10n.relationshipGoalNotSureYet,
              selected: draft.relationshipGoal == RelationshipGoal.notSureYet,
              onTap: () => _emit(const OnboardingExtendedInfoChanged(relationshipGoal: RelationshipGoal.notSureYet)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.smokingDrinkingLabel, style: labelStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            AppChip(
              label: l10n.smokingDrinkingNotUsing,
              selected: draft.smokingDrinking == SmokingDrinkingStatus.notUsing,
              onTap: () =>
                  _emit(const OnboardingExtendedInfoChanged(smokingDrinking: SmokingDrinkingStatus.notUsing)),
            ),
            AppChip(
              label: l10n.smokingDrinkingSocial,
              selected: draft.smokingDrinking == SmokingDrinkingStatus.social,
              onTap: () => _emit(const OnboardingExtendedInfoChanged(smokingDrinking: SmokingDrinkingStatus.social)),
            ),
            AppChip(
              label: l10n.smokingDrinkingRegular,
              selected: draft.smokingDrinking == SmokingDrinkingStatus.regular,
              onTap: () => _emit(const OnboardingExtendedInfoChanged(smokingDrinking: SmokingDrinkingStatus.regular)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.religionLabel, style: labelStyle),
        const SizedBox(height: 6),
        TextField(
          controller: _religionController,
          decoration: InputDecoration(hintText: l10n.religionPlaceholder),
          onChanged: (value) => _emit(OnboardingExtendedInfoChanged(religion: value)),
        ),
        const SizedBox(height: 16),
        Text(l10n.zodiacSignLabel, style: labelStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: ZodiacSign.values.map((sign) {
            return AppChip(
              label: _zodiacLabel(l10n, sign),
              selected: draft.zodiacSign == sign,
              onTap: () => _emit(OnboardingExtendedInfoChanged(zodiacSign: sign)),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  String _zodiacLabel(AppLocalizations l10n, ZodiacSign sign) => switch (sign) {
        ZodiacSign.aries => l10n.zodiacAries,
        ZodiacSign.taurus => l10n.zodiacTaurus,
        ZodiacSign.gemini => l10n.zodiacGemini,
        ZodiacSign.cancer => l10n.zodiacCancer,
        ZodiacSign.leo => l10n.zodiacLeo,
        ZodiacSign.virgo => l10n.zodiacVirgo,
        ZodiacSign.libra => l10n.zodiacLibra,
        ZodiacSign.scorpio => l10n.zodiacScorpio,
        ZodiacSign.sagittarius => l10n.zodiacSagittarius,
        ZodiacSign.capricorn => l10n.zodiacCapricorn,
        ZodiacSign.aquarius => l10n.zodiacAquarius,
        ZodiacSign.pisces => l10n.zodiacPisces,
      };
}
