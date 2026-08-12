// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'TriviaMeet';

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
  String get authLegalPrefix =>
      'By signing in or creating an account, you agree to our ';

  @override
  String get authTermsOfUseLabel => 'Terms of Use';

  @override
  String get authLegalBetween => ' and acknowledge that you have read our ';

  @override
  String get authPrivacyPolicyLabel => 'Privacy Policy';

  @override
  String get authLegalSuffix => '.';

  @override
  String get landingCreateAccountAction => 'Create Account';

  @override
  String get landingSignInAction => 'Sign In';

  @override
  String get phoneNumberLabel => 'Phone number';

  @override
  String get sendCodeAction => 'Send code';

  @override
  String get otpCodeLabel => 'Verification code';

  @override
  String get verifyCodeAction => 'Verify';

  @override
  String get resendCodeAction => 'Resend code';

  @override
  String get continueWithPhoneNumber => 'Continue with phone number';

  @override
  String get linkAccountsTitle => 'Link your account';

  @override
  String get linkAccountsSubtitle =>
      'Optional — add a faster way to sign in later.';

  @override
  String get linkWithGoogleAction => 'Link with Google';

  @override
  String get linkWithAppleAction => 'Link with Apple';

  @override
  String get linkedWithGoogleAction => 'Linked with Google';

  @override
  String get linkedWithAppleAction => 'Linked with Apple';

  @override
  String get phoneAccountExistsMessage =>
      'You already have an account with this number. Try signing in instead.';

  @override
  String get orphanOAuthAccountMessage =>
      'This account isn\'t linked to any TriviaMeet account. Please sign in with your phone number.';

  @override
  String get credentialAlreadyLinkedMessage =>
      'This account is already linked to another account.';

  @override
  String get accountNotFoundTitle => 'No account found';

  @override
  String get accountNotFoundMessage =>
      'We couldn\'t find an account for this number. Would you like to create one?';

  @override
  String get yesAction => 'Yes';

  @override
  String get noAction => 'No';

  @override
  String get invalidVerificationCodeMessage =>
      'That code isn\'t correct. Please try again.';

  @override
  String get sessionExpiredMessage =>
      'This code has expired. Please request a new one.';

  @override
  String get tooManyRequestsMessage =>
      'Too many attempts. Please try again later.';

  @override
  String get invalidPhoneNumberMessage => 'Please enter a valid phone number.';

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
  String get saveAction => 'Save';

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
  String get meetableByGenderLabel => 'Who would you like to connect with';

  @override
  String get onboardingStep3Title => 'Add your photos';

  @override
  String get onboardingStep3Subtitle =>
      'Add 1 to 5 photos. Your first photo will be your main photo.';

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
  String get smokingLabel => 'Smoking';

  @override
  String get smokingNotUsing => 'Don\'t use';

  @override
  String get smokingSocial => 'Socially';

  @override
  String get smokingRegular => 'Regularly';

  @override
  String get drinkingLabel => 'Drinking alcohol ';

  @override
  String get drinkingNotUsing => 'Don\'t use';

  @override
  String get drinkingSocial => 'Socially';

  @override
  String get drinkingRegular => 'Regularly';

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
  String get quizBuilderStep1Title => 'Add a question to an interest';

  @override
  String get quizLanguageLabel => 'Quiz Language';

  @override
  String get quizLanguageHelper =>
      'Sample questions are shown in the language you select';

  @override
  String get quizBuilderLanguageLockedHint =>
      'Changing the language now will reset your quiz and start it over from scratch';

  @override
  String get quizBuilderLanguageResetTitle => 'Reset your quiz?';

  @override
  String get quizBuilderLanguageResetMessage =>
      'Changing the language will clear every question you\'ve added so far. This can\'t be undone.';

  @override
  String get quizBuilderLanguageResetConfirmAction => 'Reset';

  @override
  String get quizLanguageTurkish => 'Turkish';

  @override
  String get quizLanguageEnglish => 'English';

  @override
  String quizBuilderSelectedCount(int count) {
    return '$count / 5 added';
  }

  @override
  String get quizBuilderPickCategoryHint =>
      'Pick a category above to write its question';

  @override
  String get quizBuilderCategoryDropdownHint => 'Please select...';

  @override
  String get quizBuilderSubcategoryDropdownHint => 'Detail';

  @override
  String quizBuilderSelectedLabel(String category) {
    return 'Selected: $category';
  }

  @override
  String get quizBuilderPreviousQuestionsLabel =>
      'Previous questions (tap to edit)';

  @override
  String get quizBuilderStep2Subtitle =>
      'Pick a category (and subcategory) and write its question together — add between 5 and 15 interests';

  @override
  String get addAnotherQuestionAction => '+ Add another question';

  @override
  String get editQuestionPageTitle => 'Edit question';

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
  String quizBuilderMinThresholdWarning(int min, int total) {
    return 'For the best experience, the passing threshold can\'t be set lower than $min out of $total.';
  }

  @override
  String get publishQuizAction => 'Publish your quiz';

  @override
  String get deleteAction => 'Delete';

  @override
  String get browsePageTitle => 'Discover';

  @override
  String get chatTabLabel => 'Chat';

  @override
  String get chatThreadChatTabLabel => 'Chat';

  @override
  String get chatThreadProfileTabLabel => 'Profile';

  @override
  String get chatThreadQuizTabLabel => 'Quiz';

  @override
  String chatQuizReviewSubtitleAsSolver(String name) {
    return 'The quiz you solved to match with $name';
  }

  @override
  String chatQuizReviewSubtitleAsTarget(String name) {
    return 'Your quiz that $name solved to match with you';
  }

  @override
  String chatQuizReviewQuestionNumber(int number) {
    return 'Question $number';
  }

  @override
  String get chatQuizReviewEmptyMessage =>
      'This quiz has no questions to show.';

  @override
  String get chatQuoteQuestionLabel => 'Question';

  @override
  String get chatQuoteYouLabel => 'You';

  @override
  String get chatQuoteQuestionAction => 'Quote';

  @override
  String get chatQuoteQuestionAttachedMessage =>
      'Question added — write your message and send.';

  @override
  String get chatEmptyTitle => 'No matches yet';

  @override
  String get chatEmptySubtitle =>
      'Solve someone\'s quiz in Discover to start a match';

  @override
  String get chatFirstTouchSectionTitle => 'First Touch';

  @override
  String get chatIncomingFirstTouchSectionTitle => 'Reply Needed';

  @override
  String get chatFirstTouchPendingSectionTitle => 'Waiting for reply';

  @override
  String get chatOpenSectionTitle => 'Chat';

  @override
  String get chatFirstTouchHint => 'You matched! Send the first message.';

  @override
  String get chatIncomingFirstTouchHint =>
      'They sent you a message — reply to open the chat.';

  @override
  String get chatWaitingForReplyHint =>
      'You\'ll be able to send another message once they reply.';

  @override
  String get chatMessageHint => 'Message...';

  @override
  String get chatMessageSentLabel => 'Sent';

  @override
  String get chatMessageFailedLabel => 'Failed to send';

  @override
  String get myQuizzesTabLabel => 'My Quizzes';

  @override
  String get myQuizzesActiveBadge => 'Active';

  @override
  String get myQuizzesActivateAction => 'Activate';

  @override
  String get myQuizzesEditAction => 'Edit';

  @override
  String get myQuizzesCreateNewAction => 'Create a new quiz';

  @override
  String get myQuizzesEmptyTitle => 'No quiz yet';

  @override
  String get myQuizzesEmptySubtitle =>
      'Create a quiz so people can discover you';

  @override
  String get myQuizzesLimitReachedMessage =>
      'You can have up to 3 quizzes. Delete one to add a new one.';

  @override
  String get myQuizzesDeleteConfirmTitle => 'Delete this quiz?';

  @override
  String get myQuizzesDeleteConfirmBody =>
      'This permanently deletes the quiz and its questions.';

  @override
  String get myQuizzesCannotDeleteActiveMessage =>
      'You can\'t delete your active quiz — activate another one first.';

  @override
  String myQuizzesQuestionCount(int count) {
    return '$count questions';
  }

  @override
  String myQuizzesThresholdLabel(int threshold, int count) {
    return 'Pass with $threshold/$count';
  }

  @override
  String get quizAttemptsTabLabel => 'Attempts';

  @override
  String get quizAttemptsEmptyTitle => 'No attempts yet';

  @override
  String get quizAttemptsEmptySubtitle =>
      'People who try and don\'t pass your quiz will show up here';

  @override
  String quizAttemptsTriedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tried $count times',
      one: 'Tried 1 time',
    );
    return '$_temp0';
  }

  @override
  String get quizAttemptsRemoveAction => 'Remove';

  @override
  String get quizAttemptsLockedHint =>
      'Solve or remove the first card to unlock this one';

  @override
  String get profileTabLabel => 'Profile';

  @override
  String get profileEditAction => 'Edit profile';

  @override
  String get profileEditPageTitle => 'Edit profile';

  @override
  String get profileAboutSectionTitle => 'About';

  @override
  String get profileLocationLabel => 'Location';

  @override
  String get profileNoLocationSet => 'Not set';

  @override
  String get profileChangeLocationAction => 'Change';

  @override
  String get profileConnectedAccountsTitle => 'Connected accounts';

  @override
  String get profileGoogleAccountLabel => 'Google account';

  @override
  String get profileAppleAccountLabel => 'Apple account';

  @override
  String get profileAccountLinkedStatus => 'Linked';

  @override
  String get profileAccountNotLinkedStatus => 'Not linked';

  @override
  String get cannotUnlinkLastProviderMessage =>
      'You cannot remove your only sign-in method, as you would lose access to your account.';

  @override
  String get profileThemeLabel => 'Theme';

  @override
  String get profileThemeSystem => 'Device';

  @override
  String get profileThemeLight => 'Light';

  @override
  String get profileThemeDark => 'Dark';

  @override
  String get profileLanguageLabel => 'Language';

  @override
  String get profileLanguageSystem => 'Device';

  @override
  String get profileLanguageEnglish => 'English';

  @override
  String get profileLanguageTurkish => 'Türkçe';

  @override
  String get profileSignOutAction => 'Sign out';

  @override
  String get profileSignOutConfirmTitle => 'Sign out?';

  @override
  String get profileSignOutConfirmBody =>
      'You\'ll need to sign in again to come back.';

  @override
  String get profileDeleteAccountAction => 'Delete account';

  @override
  String get profileDeleteAccountConfirmTitle => 'Delete your account?';

  @override
  String get profileDeleteAccountConfirmBody =>
      'This permanently deletes your profile, quizzes, matches, messages, and photos. This can\'t be undone.';

  @override
  String get profilePhotosPendingMessage =>
      'Your photos are being reviewed. Once at least one is approved, other people can discover your profile.';

  @override
  String profilePhotosVisibleMessage(int verifiedCount) {
    return '$verifiedCount approved photo(s) are visible to other people.';
  }

  @override
  String profilePhotosVisibleWithPendingMessage(
    int verifiedCount,
    int pendingCount,
  ) {
    return '$verifiedCount approved photo(s) are visible. $pendingCount photo(s) are still being reviewed.';
  }

  @override
  String get photoStatusPending => 'Under review';

  @override
  String get profileSendFeedbackAction => 'Send feedback';

  @override
  String get feedbackModalTitle => 'Send feedback';

  @override
  String get feedbackCategoryLabel => 'Category';

  @override
  String get feedbackMessageLabel => 'Your feedback';

  @override
  String get feedbackMessageHelper => '10–2000 characters';

  @override
  String get feedbackValidationMessage =>
      'Please enter between 10 and 2000 characters.';

  @override
  String get feedbackSubmitAction => 'Send';

  @override
  String get feedbackSuccessMessage => 'Thanks — your feedback was sent.';

  @override
  String get feedbackTypeGeneral => 'General';

  @override
  String get feedbackTypeBug => 'Bug report';

  @override
  String get feedbackTypeFeatureRequest => 'Feature request';

  @override
  String get feedbackTypeExperience => 'App experience';

  @override
  String get feedbackTypeOther => 'Other';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get chatOptionsTooltip => 'Chat options';

  @override
  String get chatUnmatchAction => 'Unmatch';

  @override
  String get chatUnmatchConfirmTitle => 'Unmatch this person?';

  @override
  String get chatUnmatchConfirmBody =>
      'This ends the match and removes the conversation from Chat.';

  @override
  String get chatUnmatchSuccessMessage => 'Match ended.';

  @override
  String get reportUserAction => 'Report user';

  @override
  String get reportProfileAction => 'Report profile';

  @override
  String get reportModalTitle => 'Submit a report';

  @override
  String get reportReasonLabel => 'Reason';

  @override
  String get reportExplanationLabel => 'Additional details (optional)';

  @override
  String get reportSubmitAction => 'Report';

  @override
  String get reportSuccessMessage => 'Your report was submitted.';

  @override
  String get quizSolveReportStoppedMessage =>
      'Your report was submitted and the quiz was stopped.';

  @override
  String get reportTypeHarassment => 'Harassment';

  @override
  String get reportTypeInappropriateContent => 'Inappropriate content';

  @override
  String get reportTypeImpersonation => 'Impersonation';

  @override
  String get reportTypeFakeAccount => 'Fake account';

  @override
  String get reportTypeSpam => 'Spam';

  @override
  String get reportTypeScam => 'Scam or fraud';

  @override
  String get reportTypeHateSpeech => 'Hate speech';

  @override
  String get reportTypeOther => 'Other';

  @override
  String get notImplementedMessage => 'Not implemented yet';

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
  String get browseDistanceFilterLabel => 'Distance';

  @override
  String browseDistanceValueKm(int km) {
    return '$km km';
  }

  @override
  String browseDistanceRangeValue(int min, int max) {
    return '$min-$max km';
  }

  @override
  String get browseAgeFilterLabel => 'Age';

  @override
  String get browseQuizLanguagesFilterLabel => 'Quiz Languages';

  @override
  String get browseQuizLanguagesAll => 'Turkish + English';

  @override
  String browseAgeValueYears(int age) {
    return '$age';
  }

  @override
  String browseAgeRangeValue(int min, int max) {
    return '$min-$max';
  }

  @override
  String get browseFilterDoneAction => 'Done';

  @override
  String get browseInterestsLabel => 'Interests';

  @override
  String browseHeightValue(int height) {
    return '$height cm';
  }

  @override
  String browseSolveQuizAction(String name) {
    return 'Solve $name\'s quiz';
  }

  @override
  String get browseTryNextPersonAction => 'Try next person';

  @override
  String get browseSolveQuizShortAction => 'Solve Quiz';

  @override
  String get browseNextAction => 'Next';

  @override
  String browseDistanceAwayLabel(int km) {
    return '$km km away';
  }

  @override
  String quizSolvePageTitle(String name) {
    return '$name\'s quiz';
  }

  @override
  String quizSolveQuestionCounter(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get quizSolveSubmitAction => 'Submit answers';

  @override
  String get quizSolveDoneAction => 'Done';

  @override
  String get quizSolveRetryAction => 'Retry';

  @override
  String quizSolveMessageAction(String name) {
    return 'Message $name';
  }

  @override
  String get quizSolveKeepSolvingAction => 'Keep solving quizzes';

  @override
  String get quizSolvePassedTitle => 'You matched!';

  @override
  String quizSolveFailedMessage(String name, int remaining) {
    return 'You failed $name\'s quiz. But $remaining more correct answers would get you there. Want to try again?';
  }

  @override
  String quizSolveScoreSummary(int score, int total, int threshold) {
    return '$score/$total correct — $threshold needed to match';
  }

  @override
  String get quizSolveAttemptPendingMessage =>
      'You already have an answer waiting on this person\'s reply.';

  @override
  String get quizSolveMaxAttemptsMessage =>
      'You\'ve used all your attempts on this person\'s quiz.';

  @override
  String get quizSolveCooldownMessage =>
      'You can try this person\'s quiz again later.';

  @override
  String get quizSolveAlreadyMatchedMessage =>
      'You\'re already matched with this person — check Chat.';

  @override
  String get quizSolveQuizUnavailableMessage =>
      'This quiz isn\'t available anymore.';

  @override
  String get quizSolveExitConfirmTitle => 'Leave this quiz?';

  @override
  String get quizSolveExitConfirmBody =>
      'If you leave now, you\'ll lose this quiz attempt and it will count as failed.';

  @override
  String get quizSolveExitConfirmAction => 'Leave and use attempt';

  @override
  String get locationPickerTitle => 'Where are you?';

  @override
  String get locationSearchHint => 'Search for a place...';

  @override
  String get useCurrentLocationAction => 'Use current location';

  @override
  String get confirmLocationAction => 'Confirm location';

  @override
  String get resolvingLocationLabel => 'Finding your location...';

  @override
  String get locationPermissionDeniedMessage =>
      'Location permission is needed for this. Please allow it in your device settings.';

  @override
  String get locationServicesDisabledMessage =>
      'Location services are turned off on this device.';

  @override
  String get notNowAction => 'Not now';

  @override
  String get paywallUnavailableMessage =>
      'Plans aren\'t available right now — try again later.';

  @override
  String get restorePurchasesAction => 'Restore purchases';

  @override
  String get subscriptionRenewalNote => 'Auto-renewable • Cancel anytime';

  @override
  String get planMonthlyTitle => '1 Month';

  @override
  String planMonthlyPriceLabel(String price) {
    return '$price / month';
  }

  @override
  String get planSemiAnnualTitle => '6 Months';

  @override
  String planSemiAnnualPriceLabel(String price) {
    return '$price / 6 months';
  }

  @override
  String get planSemiAnnualBadge => 'SAVE 33%';

  @override
  String get planAnnualTitle => '12 Months';

  @override
  String planAnnualPriceLabel(String price) {
    return '$price / year';
  }

  @override
  String get planAnnualBadge => 'SAVE 50%';

  @override
  String get subscribeAction => 'Subscribe';

  @override
  String get changePlanAction => 'Change my plan';

  @override
  String get photoPaywallTapToUnlock => 'Tap to view';

  @override
  String photoPaywallTitle(String name) {
    return 'View $name\'s Photos';
  }

  @override
  String get photoPaywallSubtitle =>
      'Unlock every photo of everyone you discover with a subscription — no quiz required.';

  @override
  String get photoPaywallBenefit1 =>
      'See everyone\'s photos without solving their quiz';

  @override
  String get photoPaywallBenefit2 => 'Unlimited profile previews';

  @override
  String get candidatePhotosUnderVerificationTitle =>
      'Photos are under verification';

  @override
  String get candidatePhotosUnderVerificationSubtitle =>
      'Their photos aren\'t visible yet — check back once they\'re approved.';

  @override
  String get dailyLimitPaywallTitle => 'You\'re Out of Daily Quizzes';

  @override
  String dailyLimitPaywallSubtitle(int limit) {
    return 'You\'ve used today\'s $limit free quiz attempts. Go Premium to solve without limits.';
  }

  @override
  String get dailyLimitTodayLabel => 'Today';

  @override
  String dailyLimitUsedCount(int used, int limit) {
    return '$used / $limit used';
  }

  @override
  String dailyLimitResetCountdown(String time) {
    return 'Your new attempts renew in $time';
  }

  @override
  String get dailyLimitBuyCreditsPrompt =>
      'Just need a few more? Buy quiz attempts instead';

  @override
  String get retryPaywallTitle => 'You Didn\'t Pass This Quiz';

  @override
  String retryPaywallSubtitle(
    int score,
    int total,
    String name,
    int threshold,
  ) {
    return 'You got $score/$total correct on $name\'s quiz; you need at least $threshold/$total to pass. Use one of the options below to try again.';
  }

  @override
  String get retryBuyCreditsPrompt =>
      'Just this one person? Buy a one-time retry instead';

  @override
  String get premiumPaywallTitle => 'Go Premium';

  @override
  String get premiumPaywallSubtitle =>
      'Unlimited quiz solves, everyone\'s photos without solving, and unlimited retries.';

  @override
  String get premiumHeroTagline => 'More visibility, less waiting';

  @override
  String get premiumBenefitUnlimitedSolve => 'Unlimited quiz solving';

  @override
  String get premiumBenefitUnlimitedRetries =>
      'One extra retry attempt with every person';

  @override
  String get quizCreditsPaywallTitle => 'Buy Quiz Attempts';

  @override
  String get quizCreditsPaywallSubtitle =>
      'Out of daily attempts? Buy as many quiz attempts as you want without a subscription — they never expire.';

  @override
  String quizCreditsPlanTitle(num quantity) {
    String _temp0 = intl.Intl.pluralLogic(
      quantity,
      locale: localeName,
      other: '$quantity Quiz Attempts',
      one: '1 Quiz Attempt',
    );
    return '$_temp0';
  }

  @override
  String get quizCreditsMostPopular => 'MOST POPULAR';

  @override
  String get quizCreditsOneTimeNote => 'One-time purchase, not a subscription';

  @override
  String get purchaseAction => 'Purchase';

  @override
  String get retryCreditsPaywallTitle => 'Buy Retry Attempts';

  @override
  String get retryCreditsPaywallSubtitle =>
      'Want to retry people you didn\'t pass? Buy retry attempts without a subscription — they never expire.';

  @override
  String retryCreditsPlanTitle(num quantity) {
    String _temp0 = intl.Intl.pluralLogic(
      quantity,
      locale: localeName,
      other: '$quantity Retry Attempts',
      one: '1 Retry Attempt',
    );
    return '$_temp0';
  }

  @override
  String get profilePremiumSectionTitle => 'Premium';

  @override
  String get profilePremiumActiveLabel => 'Premium active';

  @override
  String get profilePremiumRowSubtitle => 'Ad-free, unlimited play experience';

  @override
  String profileQuizCreditsBalance(int count) {
    return '$count quiz credits';
  }

  @override
  String profileRetryCreditsBalance(int count) {
    return '$count retry credits';
  }
}
