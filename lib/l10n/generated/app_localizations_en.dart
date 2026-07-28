// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Quizmeet';

  @override
  String get appTagline => 'Meet through questions, not photos';

  @override
  String get loading => 'Loading...';

  @override
  String get genericErrorTitle => 'Something went wrong';

  @override
  String get retry => 'Retry';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get authTermsNote => 'By continuing, you agree to our Terms of Use.';

  @override
  String get signOut => 'Sign out';

  @override
  String signedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String onboardingStepIndicator(int current, int total) {
    return '$current / $total';
  }

  @override
  String get continueAction => 'Continue';

  @override
  String get saveAndContinueAction => 'Save and continue';

  @override
  String get skipAction => 'Skip →';

  @override
  String get onboardingStep1Title => 'Let\'s get to know you';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get birthdayLabel => 'Birthday';

  @override
  String get birthdayPlaceholder => 'DD / MM / YYYY';

  @override
  String get genderLabel => 'Your gender';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderUnspecified => 'Prefer not to say';

  @override
  String get genderEveryone => 'Everyone';

  @override
  String get onboardingStep2Title => 'Who do you want to match with?';

  @override
  String get interestedInGenderLabel => 'Who do you want to see';

  @override
  String get meetableByGenderLabel => 'Who can see you';

  @override
  String get onboardingStep3Title => 'Add 5 photos';

  @override
  String get onboardingStep3Subtitle =>
      'Your first photo will be your main photo';

  @override
  String get mainPhotoLabel => 'Main photo';

  @override
  String get onboardingStep4Title => 'Tell us about yourself';

  @override
  String get onboardingStep4Subtitle =>
      'This becomes visible to people who pass your quiz or reply to your message';

  @override
  String get jobLabel => 'Job / occupation';

  @override
  String get jobPlaceholder => 'e.g. Graphic Designer';

  @override
  String get schoolLabel => 'School / university';

  @override
  String get schoolPlaceholder => 'e.g. Boğaziçi University';

  @override
  String get cityLabel => 'City';

  @override
  String get cityPlaceholder => 'e.g. Istanbul';

  @override
  String get heightLabel => 'Height (cm)';

  @override
  String get heightPlaceholder => 'e.g. 172';

  @override
  String get relationshipGoalLabel => 'Relationship goal';

  @override
  String get relationshipGoalSerious => 'Serious';

  @override
  String get relationshipGoalCasual => 'Casual';

  @override
  String get relationshipGoalNotSureYet => 'Not sure yet';

  @override
  String get smokingDrinkingLabel => 'Smoking / drinking';

  @override
  String get smokingDrinkingNotUsing => 'Don\'t use';

  @override
  String get smokingDrinkingSocial => 'Socially';

  @override
  String get smokingDrinkingRegular => 'Regularly';

  @override
  String get religionLabel => 'Religion / beliefs';

  @override
  String get religionPlaceholder => 'Optional';

  @override
  String get zodiacSignLabel => 'Zodiac sign';

  @override
  String get zodiacAries => 'Aries';

  @override
  String get zodiacTaurus => 'Taurus';

  @override
  String get zodiacGemini => 'Gemini';

  @override
  String get zodiacCancer => 'Cancer';

  @override
  String get zodiacLeo => 'Leo';

  @override
  String get zodiacVirgo => 'Virgo';

  @override
  String get zodiacLibra => 'Libra';

  @override
  String get zodiacScorpio => 'Scorpio';

  @override
  String get zodiacSagittarius => 'Sagittarius';

  @override
  String get zodiacCapricorn => 'Capricorn';

  @override
  String get zodiacAquarius => 'Aquarius';

  @override
  String get zodiacPisces => 'Pisces';
}
