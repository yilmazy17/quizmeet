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

  @override
  String get quizBuilderStep1Title => 'Pick 5 interests';

  @override
  String quizBuilderSelectedCount(int count) {
    return '$count / 5 selected';
  }

  @override
  String get quizBuilderPickCategoryHint =>
      'Pick a category above to see its subcategories';

  @override
  String quizBuilderSelectedLabel(String category) {
    return 'Selected: $category';
  }

  @override
  String get quizBuilderStep2Title => 'Add your questions';

  @override
  String get quizBuilderStep2Subtitle =>
      'Every category needs at least 1 question — feel free to add more than one to any category';

  @override
  String questionsAddedCount(int count) {
    return '$count questions added';
  }

  @override
  String get addQuestionAction => '+ Add';

  @override
  String get noQuestionsYetWarning => 'No questions yet — at least 1 required';

  @override
  String get addQuestionPageTitle => 'Add a question';

  @override
  String get suggestAnotherQuestion => '↻ Suggest another question';

  @override
  String get writeYourOwnQuestionHint =>
      'No suggestion yet — write your own question';

  @override
  String get questionTextLabel => 'Question';

  @override
  String optionLabel(int number) {
    return 'Option $number';
  }

  @override
  String get markCorrectAnswerHint =>
      'Tap an option to mark it as the correct answer';

  @override
  String get saveQuestionAction => 'Save question';

  @override
  String saveAndAddAnotherAction(String category) {
    return 'Save and add another to $category';
  }

  @override
  String get quizBuilderStep3Title => 'Set your passing threshold';

  @override
  String quizBuilderStep3Subtitle(int total) {
    return 'The other person needs to get at least this many out of $total right';
  }

  @override
  String get myQuestionsLabel => 'My questions';

  @override
  String totalQuestionsIndicator(int count) {
    return 'Total $count questions';
  }

  @override
  String get publishQuizAction => 'Publish your quiz';

  @override
  String questionCountForCategory(int count) {
    return '$count questions';
  }

  @override
  String get deleteAction => 'Delete';

  @override
  String get browsePageTitle => 'Discover';

  @override
  String get browseEmptyTitle => 'No one to show right now';

  @override
  String get browseEmptySubtitle =>
      'Check back later, or adjust your quiz categories to widen your matches';

  @override
  String commonInterestsCount(int count) {
    return '$count shared interests';
  }

  @override
  String get retryAction => 'Retry';

  @override
  String get quizSolveComingSoonTitle => 'Quiz solving is coming soon';

  @override
  String quizSolveComingSoonMessage(String name) {
    return 'You\'ll be able to solve $name\'s quiz here shortly.';
  }
}
