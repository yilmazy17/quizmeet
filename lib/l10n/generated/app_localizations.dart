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
  /// **'TriviaMeet'**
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

  /// Text before the Terms of Use link on the landing page.
  ///
  /// In en, this message translates to:
  /// **'By signing in or creating an account, you agree to our '**
  String get authLegalPrefix;

  /// Clickable Terms of Use link label.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get authTermsOfUseLabel;

  /// Text between the Terms of Use and Privacy Policy links.
  ///
  /// In en, this message translates to:
  /// **' and acknowledge that you have read our '**
  String get authLegalBetween;

  /// Clickable Privacy Policy link label.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get authPrivacyPolicyLabel;

  /// Text after the Privacy Policy link on the landing page.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get authLegalSuffix;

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

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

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
  /// **'Who would you like to connect with'**
  String get meetableByGenderLabel;

  /// No description provided for @onboardingStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Add your photos'**
  String get onboardingStep3Title;

  /// No description provided for @onboardingStep3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Add 1 to 5 photos. Your first photo will be your main photo.'**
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

  /// No description provided for @smokingLabel.
  ///
  /// In en, this message translates to:
  /// **'Smoking'**
  String get smokingLabel;

  /// No description provided for @smokingNotUsing.
  ///
  /// In en, this message translates to:
  /// **'Don\'t use'**
  String get smokingNotUsing;

  /// No description provided for @smokingSocial.
  ///
  /// In en, this message translates to:
  /// **'Socially'**
  String get smokingSocial;

  /// No description provided for @smokingRegular.
  ///
  /// In en, this message translates to:
  /// **'Regularly'**
  String get smokingRegular;

  /// No description provided for @drinkingLabel.
  ///
  /// In en, this message translates to:
  /// **'Drinking alcohol '**
  String get drinkingLabel;

  /// No description provided for @drinkingNotUsing.
  ///
  /// In en, this message translates to:
  /// **'Don\'t use'**
  String get drinkingNotUsing;

  /// No description provided for @drinkingSocial.
  ///
  /// In en, this message translates to:
  /// **'Socially'**
  String get drinkingSocial;

  /// No description provided for @drinkingRegular.
  ///
  /// In en, this message translates to:
  /// **'Regularly'**
  String get drinkingRegular;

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
  /// **'Add a question to an interest'**
  String get quizBuilderStep1Title;

  /// No description provided for @quizLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Quiz Language'**
  String get quizLanguageLabel;

  /// No description provided for @quizLanguageHelper.
  ///
  /// In en, this message translates to:
  /// **'Sample questions are shown in the language you select'**
  String get quizLanguageHelper;

  /// No description provided for @quizBuilderLanguageLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Changing the language now will reset your quiz and start it over from scratch'**
  String get quizBuilderLanguageLockedHint;

  /// No description provided for @quizBuilderLanguageResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your quiz?'**
  String get quizBuilderLanguageResetTitle;

  /// No description provided for @quizBuilderLanguageResetMessage.
  ///
  /// In en, this message translates to:
  /// **'Changing the language will clear every question you\'ve added so far. This can\'t be undone.'**
  String get quizBuilderLanguageResetMessage;

  /// No description provided for @quizBuilderLanguageResetConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get quizBuilderLanguageResetConfirmAction;

  /// No description provided for @quizLanguageTurkish.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get quizLanguageTurkish;

  /// No description provided for @quizLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get quizLanguageEnglish;

  /// No description provided for @quizBuilderSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} / 5 added'**
  String quizBuilderSelectedCount(int count);

  /// No description provided for @quizBuilderPickCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a category above to write its question'**
  String get quizBuilderPickCategoryHint;

  /// No description provided for @quizBuilderCategoryDropdownHint.
  ///
  /// In en, this message translates to:
  /// **'Please select...'**
  String get quizBuilderCategoryDropdownHint;

  /// No description provided for @quizBuilderSubcategoryDropdownHint.
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get quizBuilderSubcategoryDropdownHint;

  /// No description provided for @quizBuilderSelectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected: {category}'**
  String quizBuilderSelectedLabel(String category);

  /// No description provided for @quizBuilderPreviousQuestionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Previous questions (tap to edit)'**
  String get quizBuilderPreviousQuestionsLabel;

  /// No description provided for @quizBuilderStep2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a category (and subcategory) and write its question together — add between 5 and 15 interests'**
  String get quizBuilderStep2Subtitle;

  /// No description provided for @addAnotherQuestionAction.
  ///
  /// In en, this message translates to:
  /// **'+ Add another question'**
  String get addAnotherQuestionAction;

  /// No description provided for @editQuestionPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit question'**
  String get editQuestionPageTitle;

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

  /// No description provided for @quizBuilderMinThresholdWarning.
  ///
  /// In en, this message translates to:
  /// **'For the best experience, the passing threshold can\'t be set lower than {min} out of {total}.'**
  String quizBuilderMinThresholdWarning(int min, int total);

  /// No description provided for @publishQuizAction.
  ///
  /// In en, this message translates to:
  /// **'Publish your quiz'**
  String get publishQuizAction;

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

  /// No description provided for @chatTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTabLabel;

  /// No description provided for @chatThreadChatTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatThreadChatTabLabel;

  /// No description provided for @chatThreadProfileTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get chatThreadProfileTabLabel;

  /// No description provided for @chatThreadQuizTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get chatThreadQuizTabLabel;

  /// No description provided for @chatQuizReviewSubtitleAsSolver.
  ///
  /// In en, this message translates to:
  /// **'The quiz you solved to match with {name}'**
  String chatQuizReviewSubtitleAsSolver(String name);

  /// No description provided for @chatQuizReviewSubtitleAsTarget.
  ///
  /// In en, this message translates to:
  /// **'Your quiz that {name} solved to match with you'**
  String chatQuizReviewSubtitleAsTarget(String name);

  /// No description provided for @chatQuizReviewQuestionNumber.
  ///
  /// In en, this message translates to:
  /// **'Question {number}'**
  String chatQuizReviewQuestionNumber(int number);

  /// No description provided for @chatQuizReviewEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'This quiz has no questions to show.'**
  String get chatQuizReviewEmptyMessage;

  /// No description provided for @chatQuoteQuestionLabel.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get chatQuoteQuestionLabel;

  /// No description provided for @chatQuoteYouLabel.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get chatQuoteYouLabel;

  /// No description provided for @chatQuoteQuestionAction.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get chatQuoteQuestionAction;

  /// No description provided for @chatQuoteQuestionAttachedMessage.
  ///
  /// In en, this message translates to:
  /// **'Question added — write your message and send.'**
  String get chatQuoteQuestionAttachedMessage;

  /// No description provided for @chatEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches yet'**
  String get chatEmptyTitle;

  /// No description provided for @chatEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Solve someone\'s quiz in Discover to start a match'**
  String get chatEmptySubtitle;

  /// No description provided for @chatFirstTouchSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'First Touch'**
  String get chatFirstTouchSectionTitle;

  /// No description provided for @chatIncomingFirstTouchSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Reply Needed'**
  String get chatIncomingFirstTouchSectionTitle;

  /// No description provided for @chatFirstTouchPendingSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for reply'**
  String get chatFirstTouchPendingSectionTitle;

  /// No description provided for @chatOpenSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatOpenSectionTitle;

  /// No description provided for @chatFirstTouchHint.
  ///
  /// In en, this message translates to:
  /// **'You matched! Send the first message.'**
  String get chatFirstTouchHint;

  /// No description provided for @chatIncomingFirstTouchHint.
  ///
  /// In en, this message translates to:
  /// **'They sent you a message — reply to open the chat.'**
  String get chatIncomingFirstTouchHint;

  /// No description provided for @chatWaitingForReplyHint.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be able to send another message once they reply.'**
  String get chatWaitingForReplyHint;

  /// No description provided for @chatMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Message...'**
  String get chatMessageHint;

  /// No description provided for @chatMessageSentLabel.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get chatMessageSentLabel;

  /// No description provided for @chatMessageFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'Failed to send'**
  String get chatMessageFailedLabel;

  /// No description provided for @myQuizzesTabLabel.
  ///
  /// In en, this message translates to:
  /// **'My Quizzes'**
  String get myQuizzesTabLabel;

  /// No description provided for @myQuizzesActiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get myQuizzesActiveBadge;

  /// No description provided for @myQuizzesActivateAction.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get myQuizzesActivateAction;

  /// No description provided for @myQuizzesEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get myQuizzesEditAction;

  /// No description provided for @myQuizzesCreateNewAction.
  ///
  /// In en, this message translates to:
  /// **'Create a new quiz'**
  String get myQuizzesCreateNewAction;

  /// No description provided for @myQuizzesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No quiz yet'**
  String get myQuizzesEmptyTitle;

  /// No description provided for @myQuizzesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a quiz so people can discover you'**
  String get myQuizzesEmptySubtitle;

  /// No description provided for @myQuizzesLimitReachedMessage.
  ///
  /// In en, this message translates to:
  /// **'You can have up to 3 quizzes. Delete one to add a new one.'**
  String get myQuizzesLimitReachedMessage;

  /// No description provided for @myQuizzesDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this quiz?'**
  String get myQuizzesDeleteConfirmTitle;

  /// No description provided for @myQuizzesDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes the quiz and its questions.'**
  String get myQuizzesDeleteConfirmBody;

  /// No description provided for @myQuizzesCannotDeleteActiveMessage.
  ///
  /// In en, this message translates to:
  /// **'You can\'t delete your active quiz — activate another one first.'**
  String get myQuizzesCannotDeleteActiveMessage;

  /// No description provided for @myQuizzesQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String myQuizzesQuestionCount(int count);

  /// No description provided for @myQuizzesThresholdLabel.
  ///
  /// In en, this message translates to:
  /// **'Pass with {threshold}/{count}'**
  String myQuizzesThresholdLabel(int threshold, int count);

  /// No description provided for @quizAttemptsTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Attempts'**
  String get quizAttemptsTabLabel;

  /// No description provided for @quizAttemptsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No attempts yet'**
  String get quizAttemptsEmptyTitle;

  /// No description provided for @quizAttemptsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'People who try and don\'t pass your quiz will show up here'**
  String get quizAttemptsEmptySubtitle;

  /// No description provided for @quizAttemptsTriedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {Tried 1 time} other {Tried {count} times}}'**
  String quizAttemptsTriedCount(int count);

  /// No description provided for @quizAttemptsRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get quizAttemptsRemoveAction;

  /// No description provided for @quizAttemptsLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Solve or remove the first card to unlock this one'**
  String get quizAttemptsLockedHint;

  /// No description provided for @profileTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTabLabel;

  /// No description provided for @profileEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditAction;

  /// No description provided for @profileEditPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditPageTitle;

  /// No description provided for @profileAboutSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get profileAboutSectionTitle;

  /// No description provided for @profileLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get profileLocationLabel;

  /// No description provided for @profileNoLocationSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get profileNoLocationSet;

  /// No description provided for @profileChangeLocationAction.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get profileChangeLocationAction;

  /// No description provided for @profileConnectedAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Connected accounts'**
  String get profileConnectedAccountsTitle;

  /// No description provided for @profileGoogleAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Google account'**
  String get profileGoogleAccountLabel;

  /// No description provided for @profileAppleAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Apple account'**
  String get profileAppleAccountLabel;

  /// No description provided for @profileAccountLinkedStatus.
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get profileAccountLinkedStatus;

  /// No description provided for @profileAccountNotLinkedStatus.
  ///
  /// In en, this message translates to:
  /// **'Not linked'**
  String get profileAccountNotLinkedStatus;

  /// No description provided for @cannotUnlinkLastProviderMessage.
  ///
  /// In en, this message translates to:
  /// **'You cannot remove your only sign-in method, as you would lose access to your account.'**
  String get cannotUnlinkLastProviderMessage;

  /// No description provided for @profileThemeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get profileThemeLabel;

  /// No description provided for @profileThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get profileThemeSystem;

  /// No description provided for @profileThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get profileThemeLight;

  /// No description provided for @profileThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get profileThemeDark;

  /// No description provided for @profileLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguageLabel;

  /// No description provided for @profileLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get profileLanguageSystem;

  /// No description provided for @profileLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get profileLanguageEnglish;

  /// No description provided for @profileLanguageTurkish.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get profileLanguageTurkish;

  /// No description provided for @profileSignOutAction.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOutAction;

  /// No description provided for @profileSignOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get profileSignOutConfirmTitle;

  /// No description provided for @profileSignOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need to sign in again to come back.'**
  String get profileSignOutConfirmBody;

  /// No description provided for @profileDeleteAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get profileDeleteAccountAction;

  /// No description provided for @profileDeleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get profileDeleteAccountConfirmTitle;

  /// No description provided for @profileDeleteAccountConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your profile, quizzes, matches, messages, and photos. This can\'t be undone.'**
  String get profileDeleteAccountConfirmBody;

  /// No description provided for @profilePhotosPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your photos are being reviewed. Once at least one is approved, other people can discover your profile.'**
  String get profilePhotosPendingMessage;

  /// No description provided for @profilePhotosVisibleMessage.
  ///
  /// In en, this message translates to:
  /// **'{verifiedCount} approved photo(s) are visible to other people.'**
  String profilePhotosVisibleMessage(int verifiedCount);

  /// No description provided for @profilePhotosVisibleWithPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'{verifiedCount} approved photo(s) are visible. {pendingCount} photo(s) are still being reviewed.'**
  String profilePhotosVisibleWithPendingMessage(
    int verifiedCount,
    int pendingCount,
  );

  /// No description provided for @photoStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get photoStatusPending;

  /// No description provided for @profileSendFeedbackAction.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get profileSendFeedbackAction;

  /// No description provided for @feedbackModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackModalTitle;

  /// No description provided for @feedbackCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get feedbackCategoryLabel;

  /// No description provided for @feedbackMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Your feedback'**
  String get feedbackMessageLabel;

  /// No description provided for @feedbackMessageHelper.
  ///
  /// In en, this message translates to:
  /// **'10–2000 characters'**
  String get feedbackMessageHelper;

  /// No description provided for @feedbackValidationMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter between 10 and 2000 characters.'**
  String get feedbackValidationMessage;

  /// No description provided for @feedbackSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSubmitAction;

  /// No description provided for @feedbackSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Thanks — your feedback was sent.'**
  String get feedbackSuccessMessage;

  /// No description provided for @feedbackTypeGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get feedbackTypeGeneral;

  /// No description provided for @feedbackTypeBug.
  ///
  /// In en, this message translates to:
  /// **'Bug report'**
  String get feedbackTypeBug;

  /// No description provided for @feedbackTypeFeatureRequest.
  ///
  /// In en, this message translates to:
  /// **'Feature request'**
  String get feedbackTypeFeatureRequest;

  /// No description provided for @feedbackTypeExperience.
  ///
  /// In en, this message translates to:
  /// **'App experience'**
  String get feedbackTypeExperience;

  /// No description provided for @feedbackTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get feedbackTypeOther;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @chatOptionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Chat options'**
  String get chatOptionsTooltip;

  /// No description provided for @chatUnmatchAction.
  ///
  /// In en, this message translates to:
  /// **'Unmatch'**
  String get chatUnmatchAction;

  /// No description provided for @chatUnmatchConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Unmatch this person?'**
  String get chatUnmatchConfirmTitle;

  /// No description provided for @chatUnmatchConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This ends the match and removes the conversation from Chat.'**
  String get chatUnmatchConfirmBody;

  /// No description provided for @chatUnmatchSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Match ended.'**
  String get chatUnmatchSuccessMessage;

  /// No description provided for @reportUserAction.
  ///
  /// In en, this message translates to:
  /// **'Report user'**
  String get reportUserAction;

  /// No description provided for @reportProfileAction.
  ///
  /// In en, this message translates to:
  /// **'Report profile'**
  String get reportProfileAction;

  /// No description provided for @reportModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit a report'**
  String get reportModalTitle;

  /// No description provided for @reportReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reportReasonLabel;

  /// No description provided for @reportExplanationLabel.
  ///
  /// In en, this message translates to:
  /// **'Additional details (optional)'**
  String get reportExplanationLabel;

  /// No description provided for @reportSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportSubmitAction;

  /// No description provided for @reportSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your report was submitted.'**
  String get reportSuccessMessage;

  /// No description provided for @quizSolveReportStoppedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your report was submitted and the quiz was stopped.'**
  String get quizSolveReportStoppedMessage;

  /// No description provided for @reportTypeHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment'**
  String get reportTypeHarassment;

  /// No description provided for @reportTypeInappropriateContent.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get reportTypeInappropriateContent;

  /// No description provided for @reportTypeImpersonation.
  ///
  /// In en, this message translates to:
  /// **'Impersonation'**
  String get reportTypeImpersonation;

  /// No description provided for @reportTypeFakeAccount.
  ///
  /// In en, this message translates to:
  /// **'Fake account'**
  String get reportTypeFakeAccount;

  /// No description provided for @reportTypeSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get reportTypeSpam;

  /// No description provided for @reportTypeScam.
  ///
  /// In en, this message translates to:
  /// **'Scam or fraud'**
  String get reportTypeScam;

  /// No description provided for @reportTypeHateSpeech.
  ///
  /// In en, this message translates to:
  /// **'Hate speech'**
  String get reportTypeHateSpeech;

  /// No description provided for @reportTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportTypeOther;

  /// No description provided for @notImplementedMessage.
  ///
  /// In en, this message translates to:
  /// **'Not implemented yet'**
  String get notImplementedMessage;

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

  /// No description provided for @browseDistanceFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get browseDistanceFilterLabel;

  /// No description provided for @browseDistanceValueKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String browseDistanceValueKm(int km);

  /// No description provided for @browseDistanceRangeValue.
  ///
  /// In en, this message translates to:
  /// **'{min}-{max} km'**
  String browseDistanceRangeValue(int min, int max);

  /// No description provided for @browseAgeFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get browseAgeFilterLabel;

  /// No description provided for @browseQuizLanguagesFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Quiz Languages'**
  String get browseQuizLanguagesFilterLabel;

  /// No description provided for @browseQuizLanguagesAll.
  ///
  /// In en, this message translates to:
  /// **'Turkish + English'**
  String get browseQuizLanguagesAll;

  /// No description provided for @browseAgeValueYears.
  ///
  /// In en, this message translates to:
  /// **'{age}'**
  String browseAgeValueYears(int age);

  /// No description provided for @browseAgeRangeValue.
  ///
  /// In en, this message translates to:
  /// **'{min}-{max}'**
  String browseAgeRangeValue(int min, int max);

  /// No description provided for @browseFilterDoneAction.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get browseFilterDoneAction;

  /// No description provided for @browseInterestsLabel.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get browseInterestsLabel;

  /// No description provided for @browseHeightValue.
  ///
  /// In en, this message translates to:
  /// **'{height} cm'**
  String browseHeightValue(int height);

  /// No description provided for @browseSolveQuizAction.
  ///
  /// In en, this message translates to:
  /// **'Solve {name}\'s quiz'**
  String browseSolveQuizAction(String name);

  /// No description provided for @browseTryNextPersonAction.
  ///
  /// In en, this message translates to:
  /// **'Try next person'**
  String get browseTryNextPersonAction;

  /// No description provided for @browseSolveQuizShortAction.
  ///
  /// In en, this message translates to:
  /// **'Solve Quiz'**
  String get browseSolveQuizShortAction;

  /// No description provided for @browseNextAction.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get browseNextAction;

  /// No description provided for @browseDistanceAwayLabel.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String browseDistanceAwayLabel(int km);

  /// No description provided for @quizSolvePageTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s quiz'**
  String quizSolvePageTitle(String name);

  /// No description provided for @quizSolveQuestionCounter.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String quizSolveQuestionCounter(int current, int total);

  /// No description provided for @quizSolveSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Submit answers'**
  String get quizSolveSubmitAction;

  /// No description provided for @quizSolveDoneAction.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get quizSolveDoneAction;

  /// No description provided for @quizSolveRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get quizSolveRetryAction;

  /// No description provided for @quizSolveMessageAction.
  ///
  /// In en, this message translates to:
  /// **'Message {name}'**
  String quizSolveMessageAction(String name);

  /// No description provided for @quizSolveKeepSolvingAction.
  ///
  /// In en, this message translates to:
  /// **'Keep solving quizzes'**
  String get quizSolveKeepSolvingAction;

  /// No description provided for @quizSolvePassedTitle.
  ///
  /// In en, this message translates to:
  /// **'You matched!'**
  String get quizSolvePassedTitle;

  /// No description provided for @quizSolveFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'You failed {name}\'s quiz. But {remaining} more correct answers would get you there. Want to try again?'**
  String quizSolveFailedMessage(String name, int remaining);

  /// No description provided for @quizSolveScoreSummary.
  ///
  /// In en, this message translates to:
  /// **'{score}/{total} correct — {threshold} needed to match'**
  String quizSolveScoreSummary(int score, int total, int threshold);

  /// No description provided for @quizSolveAttemptPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'You already have an answer waiting on this person\'s reply.'**
  String get quizSolveAttemptPendingMessage;

  /// No description provided for @quizSolveMaxAttemptsMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used all your attempts on this person\'s quiz.'**
  String get quizSolveMaxAttemptsMessage;

  /// No description provided for @quizSolveCooldownMessage.
  ///
  /// In en, this message translates to:
  /// **'You can try this person\'s quiz again later.'**
  String get quizSolveCooldownMessage;

  /// No description provided for @quizSolveAlreadyMatchedMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'re already matched with this person — check Chat.'**
  String get quizSolveAlreadyMatchedMessage;

  /// No description provided for @quizSolveQuizUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'This quiz isn\'t available anymore.'**
  String get quizSolveQuizUnavailableMessage;

  /// No description provided for @quizSolveExitConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this quiz?'**
  String get quizSolveExitConfirmTitle;

  /// No description provided for @quizSolveExitConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'If you leave now, you\'ll lose this quiz attempt and it will count as failed.'**
  String get quizSolveExitConfirmBody;

  /// No description provided for @quizSolveExitConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Leave and use attempt'**
  String get quizSolveExitConfirmAction;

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

  /// No description provided for @notNowAction.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNowAction;

  /// No description provided for @paywallUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Plans aren\'t available right now — try again later.'**
  String get paywallUnavailableMessage;

  /// No description provided for @restorePurchasesAction.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchasesAction;

  /// No description provided for @subscriptionRenewalNote.
  ///
  /// In en, this message translates to:
  /// **'Auto-renewable • Cancel anytime'**
  String get subscriptionRenewalNote;

  /// No description provided for @planMonthlyTitle.
  ///
  /// In en, this message translates to:
  /// **'1 Month'**
  String get planMonthlyTitle;

  /// No description provided for @planMonthlyPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'{price} / month'**
  String planMonthlyPriceLabel(String price);

  /// No description provided for @planSemiAnnualTitle.
  ///
  /// In en, this message translates to:
  /// **'6 Months'**
  String get planSemiAnnualTitle;

  /// No description provided for @planSemiAnnualPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'{price} / 6 months'**
  String planSemiAnnualPriceLabel(String price);

  /// No description provided for @planSemiAnnualBadge.
  ///
  /// In en, this message translates to:
  /// **'SAVE 33%'**
  String get planSemiAnnualBadge;

  /// No description provided for @planAnnualTitle.
  ///
  /// In en, this message translates to:
  /// **'12 Months'**
  String get planAnnualTitle;

  /// No description provided for @planAnnualPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'{price} / year'**
  String planAnnualPriceLabel(String price);

  /// No description provided for @planAnnualBadge.
  ///
  /// In en, this message translates to:
  /// **'SAVE 50%'**
  String get planAnnualBadge;

  /// No description provided for @subscribeAction.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscribeAction;

  /// No description provided for @changePlanAction.
  ///
  /// In en, this message translates to:
  /// **'Change my plan'**
  String get changePlanAction;

  /// No description provided for @photoPaywallTapToUnlock.
  ///
  /// In en, this message translates to:
  /// **'Tap to view'**
  String get photoPaywallTapToUnlock;

  /// No description provided for @photoPaywallTitle.
  ///
  /// In en, this message translates to:
  /// **'View {name}\'s Photos'**
  String photoPaywallTitle(String name);

  /// No description provided for @photoPaywallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock every photo of everyone you discover with a subscription — no quiz required.'**
  String get photoPaywallSubtitle;

  /// No description provided for @photoPaywallBenefit1.
  ///
  /// In en, this message translates to:
  /// **'See everyone\'s photos without solving their quiz'**
  String get photoPaywallBenefit1;

  /// No description provided for @photoPaywallBenefit2.
  ///
  /// In en, this message translates to:
  /// **'Unlimited profile previews'**
  String get photoPaywallBenefit2;

  /// No description provided for @candidatePhotosUnderVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos are under verification'**
  String get candidatePhotosUnderVerificationTitle;

  /// No description provided for @candidatePhotosUnderVerificationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Their photos aren\'t visible yet — check back once they\'re approved.'**
  String get candidatePhotosUnderVerificationSubtitle;

  /// No description provided for @dailyLimitPaywallTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re Out of Daily Quizzes'**
  String get dailyLimitPaywallTitle;

  /// No description provided for @dailyLimitPaywallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used today\'s {limit} free quiz attempts. Go Premium to solve without limits.'**
  String dailyLimitPaywallSubtitle(int limit);

  /// No description provided for @dailyLimitTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dailyLimitTodayLabel;

  /// No description provided for @dailyLimitUsedCount.
  ///
  /// In en, this message translates to:
  /// **'{used} / {limit} used'**
  String dailyLimitUsedCount(int used, int limit);

  /// No description provided for @dailyLimitResetCountdown.
  ///
  /// In en, this message translates to:
  /// **'Your new attempts renew in {time}'**
  String dailyLimitResetCountdown(String time);

  /// No description provided for @dailyLimitBuyCreditsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Just need a few more? Buy quiz attempts instead'**
  String get dailyLimitBuyCreditsPrompt;

  /// No description provided for @retryPaywallTitle.
  ///
  /// In en, this message translates to:
  /// **'You Didn\'t Pass This Quiz'**
  String get retryPaywallTitle;

  /// No description provided for @retryPaywallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You got {score}/{total} correct on {name}\'s quiz; you need at least {threshold}/{total} to pass. Use one of the options below to try again.'**
  String retryPaywallSubtitle(int score, int total, String name, int threshold);

  /// No description provided for @retryBuyCreditsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Just this one person? Buy a one-time retry instead'**
  String get retryBuyCreditsPrompt;

  /// No description provided for @premiumPaywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Go Premium'**
  String get premiumPaywallTitle;

  /// No description provided for @premiumPaywallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlimited quiz solves, everyone\'s photos without solving, and unlimited retries.'**
  String get premiumPaywallSubtitle;

  /// No description provided for @premiumHeroTagline.
  ///
  /// In en, this message translates to:
  /// **'More visibility, less waiting'**
  String get premiumHeroTagline;

  /// No description provided for @premiumBenefitUnlimitedSolve.
  ///
  /// In en, this message translates to:
  /// **'Unlimited quiz solving'**
  String get premiumBenefitUnlimitedSolve;

  /// No description provided for @premiumBenefitUnlimitedRetries.
  ///
  /// In en, this message translates to:
  /// **'One extra retry attempt with every person'**
  String get premiumBenefitUnlimitedRetries;

  /// No description provided for @quizCreditsPaywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy Quiz Attempts'**
  String get quizCreditsPaywallTitle;

  /// No description provided for @quizCreditsPaywallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Out of daily attempts? Buy as many quiz attempts as you want without a subscription — they never expire.'**
  String get quizCreditsPaywallSubtitle;

  /// No description provided for @quizCreditsPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'{quantity, plural, one{1 Quiz Attempt} other{{quantity} Quiz Attempts}}'**
  String quizCreditsPlanTitle(num quantity);

  /// No description provided for @quizCreditsMostPopular.
  ///
  /// In en, this message translates to:
  /// **'MOST POPULAR'**
  String get quizCreditsMostPopular;

  /// No description provided for @quizCreditsOneTimeNote.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase, not a subscription'**
  String get quizCreditsOneTimeNote;

  /// No description provided for @purchaseAction.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get purchaseAction;

  /// No description provided for @retryCreditsPaywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy Retry Attempts'**
  String get retryCreditsPaywallTitle;

  /// No description provided for @retryCreditsPaywallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Want to retry people you didn\'t pass? Buy retry attempts without a subscription — they never expire.'**
  String get retryCreditsPaywallSubtitle;

  /// No description provided for @retryCreditsPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'{quantity, plural, one{1 Retry Attempt} other{{quantity} Retry Attempts}}'**
  String retryCreditsPlanTitle(num quantity);

  /// No description provided for @profilePremiumSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get profilePremiumSectionTitle;

  /// No description provided for @profilePremiumActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Premium active'**
  String get profilePremiumActiveLabel;

  /// No description provided for @profilePremiumRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ad-free, unlimited play experience'**
  String get profilePremiumRowSubtitle;

  /// No description provided for @profileQuizCreditsBalance.
  ///
  /// In en, this message translates to:
  /// **'{count} quiz credits'**
  String profileQuizCreditsBalance(int count);

  /// No description provided for @profileRetryCreditsBalance.
  ///
  /// In en, this message translates to:
  /// **'{count} retry credits'**
  String profileRetryCreditsBalance(int count);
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
