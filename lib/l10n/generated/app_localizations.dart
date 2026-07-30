import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// Brand name, not translated but kept as a string resource for consistency.
  ///
  /// In en, this message translates to:
  /// **'Quizmeet'**
  String get appName;

  /// Subtitle shown under the wordmark on the splash/sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Meet through questions, not photos'**
  String get appTagline;

  /// Generic loading indicator label shown while an async operation is in flight.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// Fallback error title shown when a request fails without a more specific message.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get genericErrorTitle;

  /// Button label to retry a failed action.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Google OAuth sign-in button label.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// Apple sign-in button label.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// Fine print shown under the sign-in buttons.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to our Terms of Use.'**
  String get authTermsNote;

  /// No description provided for @landingCreateAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get landingCreateAccountAction;

  /// No description provided for @landingSignInAction.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get landingSignInAction;

  /// No description provided for @phoneNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumberLabel;

  /// No description provided for @sendCodeAction.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCodeAction;

  /// No description provided for @otpCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get otpCodeLabel;

  /// No description provided for @verifyCodeAction.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyCodeAction;

  /// No description provided for @resendCodeAction.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCodeAction;

  /// No description provided for @continueWithPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Continue with phone number'**
  String get continueWithPhoneNumber;

  /// No description provided for @linkAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Link your account'**
  String get linkAccountsTitle;

  /// No description provided for @linkAccountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional — add a faster way to sign in later.'**
  String get linkAccountsSubtitle;

  /// No description provided for @linkWithGoogleAction.
  ///
  /// In en, this message translates to:
  /// **'Link with Google'**
  String get linkWithGoogleAction;

  /// No description provided for @linkWithAppleAction.
  ///
  /// In en, this message translates to:
  /// **'Link with Apple'**
  String get linkWithAppleAction;

  /// No description provided for @linkedWithGoogleAction.
  ///
  /// In en, this message translates to:
  /// **'Linked with Google'**
  String get linkedWithGoogleAction;

  /// No description provided for @linkedWithAppleAction.
  ///
  /// In en, this message translates to:
  /// **'Linked with Apple'**
  String get linkedWithAppleAction;

  /// No description provided for @phoneAccountExistsMessage.
  ///
  /// In en, this message translates to:
  /// **'You already have an account with this number. Try signing in instead.'**
  String get phoneAccountExistsMessage;

  /// No description provided for @orphanOAuthAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'This account isn\'t linked to any TriviaMeet account. Please sign in with your phone number.'**
  String get orphanOAuthAccountMessage;

  /// No description provided for @credentialAlreadyLinkedMessage.
  ///
  /// In en, this message translates to:
  /// **'This account is already linked to another account.'**
  String get credentialAlreadyLinkedMessage;

  /// No description provided for @accountNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'No account found'**
  String get accountNotFoundTitle;

  /// No description provided for @accountNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find an account for this number. Would you like to create one?'**
  String get accountNotFoundMessage;

  /// No description provided for @yesAction.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yesAction;

  /// No description provided for @noAction.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get noAction;

  /// No description provided for @invalidVerificationCodeMessage.
  ///
  /// In en, this message translates to:
  /// **'That code isn\'t correct. Please try again.'**
  String get invalidVerificationCodeMessage;

  /// No description provided for @sessionExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Please request a new one.'**
  String get sessionExpiredMessage;

  /// No description provided for @tooManyRequestsMessage.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get tooManyRequestsMessage;

  /// No description provided for @invalidPhoneNumberMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number.'**
  String get invalidPhoneNumberMessage;

  /// Sign out button label.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// Placeholder home screen greeting shown after sign-in, before onboarding is built.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String signedInAs(String name);

  /// Step progress indicator, e.g. "1 / 4".
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String onboardingStepIndicator(int current, int total);

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @saveAndContinueAction.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get saveAndContinueAction;

  /// No description provided for @skipAction.
  ///
  /// In en, this message translates to:
  /// **'Skip →'**
  String get skipAction;

  /// No description provided for @onboardingStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get to know you'**
  String get onboardingStep1Title;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @birthdayLabel.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get birthdayLabel;

  /// No description provided for @birthdayPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'DD / MM / YYYY'**
  String get birthdayPlaceholder;

  /// No description provided for @genderLabel.
  ///
  /// In en, this message translates to:
  /// **'Your gender'**
  String get genderLabel;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderUnspecified.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get genderUnspecified;

  /// No description provided for @genderEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get genderEveryone;

  /// No description provided for @onboardingStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Who do you want to match with?'**
  String get onboardingStep2Title;

  /// No description provided for @interestedInGenderLabel.
  ///
  /// In en, this message translates to:
  /// **'Who do you want to see'**
  String get interestedInGenderLabel;

  /// No description provided for @meetableByGenderLabel.
  ///
  /// In en, this message translates to:
  /// **'Who can see you'**
  String get meetableByGenderLabel;

  /// No description provided for @onboardingStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Add 5 photos'**
  String get onboardingStep3Title;

  /// No description provided for @onboardingStep3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Your first photo will be your main photo'**
  String get onboardingStep3Subtitle;

  /// No description provided for @mainPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Main photo'**
  String get mainPhotoLabel;

  /// No description provided for @onboardingStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself'**
  String get onboardingStep4Title;

  /// No description provided for @onboardingStep4Subtitle.
  ///
  /// In en, this message translates to:
  /// **'This becomes visible to people who pass your quiz or reply to your message'**
  String get onboardingStep4Subtitle;

  /// No description provided for @jobLabel.
  ///
  /// In en, this message translates to:
  /// **'Job / occupation'**
  String get jobLabel;

  /// No description provided for @jobPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Graphic Designer'**
  String get jobPlaceholder;

  /// No description provided for @schoolLabel.
  ///
  /// In en, this message translates to:
  /// **'School / university'**
  String get schoolLabel;

  /// No description provided for @schoolPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Boğaziçi University'**
  String get schoolPlaceholder;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @cityPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Istanbul'**
  String get cityPlaceholder;

  /// No description provided for @heightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get heightLabel;

  /// No description provided for @heightPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. 172'**
  String get heightPlaceholder;

  /// No description provided for @relationshipGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Relationship goal'**
  String get relationshipGoalLabel;

  /// No description provided for @relationshipGoalSerious.
  ///
  /// In en, this message translates to:
  /// **'Serious'**
  String get relationshipGoalSerious;

  /// No description provided for @relationshipGoalCasual.
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get relationshipGoalCasual;

  /// No description provided for @relationshipGoalNotSureYet.
  ///
  /// In en, this message translates to:
  /// **'Not sure yet'**
  String get relationshipGoalNotSureYet;

  /// No description provided for @smokingDrinkingLabel.
  ///
  /// In en, this message translates to:
  /// **'Smoking / drinking'**
  String get smokingDrinkingLabel;

  /// No description provided for @smokingDrinkingNotUsing.
  ///
  /// In en, this message translates to:
  /// **'Don\'t use'**
  String get smokingDrinkingNotUsing;

  /// No description provided for @smokingDrinkingSocial.
  ///
  /// In en, this message translates to:
  /// **'Socially'**
  String get smokingDrinkingSocial;

  /// No description provided for @smokingDrinkingRegular.
  ///
  /// In en, this message translates to:
  /// **'Regularly'**
  String get smokingDrinkingRegular;

  /// No description provided for @religionLabel.
  ///
  /// In en, this message translates to:
  /// **'Religion / beliefs'**
  String get religionLabel;

  /// No description provided for @religionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get religionPlaceholder;

  /// No description provided for @zodiacSignLabel.
  ///
  /// In en, this message translates to:
  /// **'Zodiac sign'**
  String get zodiacSignLabel;

  /// No description provided for @zodiacAries.
  ///
  /// In en, this message translates to:
  /// **'Aries'**
  String get zodiacAries;

  /// No description provided for @zodiacTaurus.
  ///
  /// In en, this message translates to:
  /// **'Taurus'**
  String get zodiacTaurus;

  /// No description provided for @zodiacGemini.
  ///
  /// In en, this message translates to:
  /// **'Gemini'**
  String get zodiacGemini;

  /// No description provided for @zodiacCancer.
  ///
  /// In en, this message translates to:
  /// **'Cancer'**
  String get zodiacCancer;

  /// No description provided for @zodiacLeo.
  ///
  /// In en, this message translates to:
  /// **'Leo'**
  String get zodiacLeo;

  /// No description provided for @zodiacVirgo.
  ///
  /// In en, this message translates to:
  /// **'Virgo'**
  String get zodiacVirgo;

  /// No description provided for @zodiacLibra.
  ///
  /// In en, this message translates to:
  /// **'Libra'**
  String get zodiacLibra;

  /// No description provided for @zodiacScorpio.
  ///
  /// In en, this message translates to:
  /// **'Scorpio'**
  String get zodiacScorpio;

  /// No description provided for @zodiacSagittarius.
  ///
  /// In en, this message translates to:
  /// **'Sagittarius'**
  String get zodiacSagittarius;

  /// No description provided for @zodiacCapricorn.
  ///
  /// In en, this message translates to:
  /// **'Capricorn'**
  String get zodiacCapricorn;

  /// No description provided for @zodiacAquarius.
  ///
  /// In en, this message translates to:
  /// **'Aquarius'**
  String get zodiacAquarius;

  /// No description provided for @zodiacPisces.
  ///
  /// In en, this message translates to:
  /// **'Pisces'**
  String get zodiacPisces;

  /// No description provided for @quizBuilderStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Pick 5 interests'**
  String get quizBuilderStep1Title;

  /// No description provided for @quizBuilderSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} / 5 selected'**
  String quizBuilderSelectedCount(int count);

  /// No description provided for @quizBuilderPickCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Use the menu above to add a category'**
  String get quizBuilderPickCategoryHint;

  /// No description provided for @quizBuilderCategoryDropdownHint.
  ///
  /// In en, this message translates to:
  /// **'Please select...'**
  String get quizBuilderCategoryDropdownHint;

  /// No description provided for @quizBuilderDetailAction.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get quizBuilderDetailAction;

  /// No description provided for @quizBuilderSelectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected: {category}'**
  String quizBuilderSelectedLabel(String category);

  /// No description provided for @quizBuilderStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Add your questions'**
  String get quizBuilderStep2Title;

  /// No description provided for @quizBuilderStep2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Every category needs at least 1 question — feel free to add more than one to any category'**
  String get quizBuilderStep2Subtitle;

  /// No description provided for @questionsAddedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} questions added'**
  String questionsAddedCount(int count);

  /// No description provided for @addQuestionAction.
  ///
  /// In en, this message translates to:
  /// **'+ Add'**
  String get addQuestionAction;

  /// No description provided for @noQuestionsYetWarning.
  ///
  /// In en, this message translates to:
  /// **'No questions yet — at least 1 required'**
  String get noQuestionsYetWarning;

  /// No description provided for @addQuestionPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a question'**
  String get addQuestionPageTitle;

  /// No description provided for @suggestAnotherQuestion.
  ///
  /// In en, this message translates to:
  /// **'↻ Suggest another question'**
  String get suggestAnotherQuestion;

  /// No description provided for @writeYourOwnQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'No suggestion yet — write your own question'**
  String get writeYourOwnQuestionHint;

  /// No description provided for @questionTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get questionTextLabel;

  /// No description provided for @optionLabel.
  ///
  /// In en, this message translates to:
  /// **'Option {number}'**
  String optionLabel(int number);

  /// No description provided for @markCorrectAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an option to mark it as the correct answer'**
  String get markCorrectAnswerHint;

  /// No description provided for @saveQuestionAction.
  ///
  /// In en, this message translates to:
  /// **'Save question'**
  String get saveQuestionAction;

  /// No description provided for @saveAndAddAnotherAction.
  ///
  /// In en, this message translates to:
  /// **'Save and add another to {category}'**
  String saveAndAddAnotherAction(String category);

  /// No description provided for @quizBuilderStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Set your passing threshold'**
  String get quizBuilderStep3Title;

  /// No description provided for @quizBuilderStep3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'The other person needs to get at least this many out of {total} right'**
  String quizBuilderStep3Subtitle(int total);

  /// No description provided for @myQuestionsLabel.
  ///
  /// In en, this message translates to:
  /// **'My questions'**
  String get myQuestionsLabel;

  /// No description provided for @totalQuestionsIndicator.
  ///
  /// In en, this message translates to:
  /// **'Total {count} questions'**
  String totalQuestionsIndicator(int count);

  /// No description provided for @publishQuizAction.
  ///
  /// In en, this message translates to:
  /// **'Publish your quiz'**
  String get publishQuizAction;

  /// No description provided for @questionCountForCategory.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String questionCountForCategory(int count);

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @browsePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get browsePageTitle;

  /// No description provided for @browseEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No one to show right now'**
  String get browseEmptyTitle;

  /// No description provided for @browseEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check back later, or adjust your quiz categories to widen your matches'**
  String get browseEmptySubtitle;

  /// No description provided for @commonInterestsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} shared interests'**
  String commonInterestsCount(int count);

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryAction;

  /// No description provided for @quizSolveComingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiz solving is coming soon'**
  String get quizSolveComingSoonTitle;

  /// No description provided for @quizSolveComingSoonMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be able to solve {name}\'s quiz here shortly.'**
  String quizSolveComingSoonMessage(String name);

  /// No description provided for @locationPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Where are you?'**
  String get locationPickerTitle;

  /// No description provided for @locationSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a place...'**
  String get locationSearchHint;

  /// No description provided for @useCurrentLocationAction.
  ///
  /// In en, this message translates to:
  /// **'Use current location'**
  String get useCurrentLocationAction;

  /// No description provided for @confirmLocationAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm location'**
  String get confirmLocationAction;

  /// No description provided for @resolvingLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Finding your location...'**
  String get resolvingLocationLabel;

  /// No description provided for @locationPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Location permission is needed for this. Please allow it in your device settings.'**
  String get locationPermissionDeniedMessage;

  /// No description provided for @locationServicesDisabledMessage.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off on this device.'**
  String get locationServicesDisabledMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
