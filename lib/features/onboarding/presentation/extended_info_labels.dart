import '../../../l10n/generated/app_localizations.dart';
import '../domain/entities/extended_info_options.dart';

/// Shared label formatting for the extended-info enums — used by
/// onboarding's own edit step and anywhere else these fields are displayed
/// (e.g. `CandidateProfilePreviewPage`), so the wording only lives in one
/// place.
String relationshipGoalLabel(AppLocalizations l10n, RelationshipGoal goal) =>
    switch (goal) {
      RelationshipGoal.serious => l10n.relationshipGoalSerious,
      RelationshipGoal.casual => l10n.relationshipGoalCasual,
      RelationshipGoal.notSureYet => l10n.relationshipGoalNotSureYet,
    };

String smokingLabel(AppLocalizations l10n, SmokingStatus status) =>
    switch (status) {
      SmokingStatus.notUsing => l10n.smokingNotUsing,
      SmokingStatus.social => l10n.smokingSocial,
      SmokingStatus.regular => l10n.smokingRegular,
    };

String drinkingLabel(AppLocalizations l10n, DrinkingStatus status) =>
    switch (status) {
      DrinkingStatus.notUsing => l10n.drinkingNotUsing,
      DrinkingStatus.social => l10n.drinkingSocial,
      DrinkingStatus.regular => l10n.drinkingRegular,
    };

String zodiacSignLabel(AppLocalizations l10n, ZodiacSign sign) =>
    switch (sign) {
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
