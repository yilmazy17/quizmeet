# Graph Report - .  (2026-08-02)

## Corpus Check
- 247 files · ~74,832 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 3093 nodes · 4748 edges · 157 communities (130 shown, 27 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS · INFERRED: 6 edges (avg confidence: 0.8)
- Token cost: 297,260 input · 0 output

## Community Hubs (Navigation)
- Localization Core (ARB Generated)
- Localization Strings (English)
- Localization Strings (Turkish)
- Widget Test Suite
- Quiz Builder Presentation
- My Quizzes Presentation
- Browse Presentation
- Profile Presentation
- Auth Presentation
- Chat Presentation
- Browse Presentation
- Profile Data Layer
- Auth Presentation
- Location Presentation
- Onboarding Data Layer
- Theme & Design Tokens
- Shared UI Widgets
- Auth Data Layer
- Location Domain
- Browse Domain
- Cloud Functions Backend
- Quiz Builder Presentation
- Core Dependency Injection
- Chat Presentation
- Quiz Builder Presentation
- Premium Presentation
- Quiz Solve Presentation
- Chat Domain
- App Bootstrap & Routing
- Premium Presentation
- Onboarding Domain
- Quiz Builder Presentation
- Chat Presentation
- Profile Presentation
- Quiz Solve Presentation
- Profile Presentation
- Quiz Builder Data Layer
- Browse Dependency Injection
- Premium Data Layer
- Shared UI Widgets
- iOS Runner Tests
- Browse Data Layer
- Browse Presentation
- Cloud Functions Dependencies
- Quiz Builder Domain
- Quiz Builder Domain
- Auth Service (Firebase)
- Onboarding Presentation
- Premium Presentation
- Auth Presentation
- App Bootstrap & Routing
- Shared UI Widgets
- Chat Domain
- Location Presentation
- Theme & Design Tokens
- Auth Domain
- Quiz Builder Presentation
- Auth Domain
- Chat Data Layer
- Auth Presentation
- App Bootstrap & Routing
- Quiz Builder Data Layer
- Shared UI Widgets
- Location Presentation
- Onboarding Presentation
- Location Data Layer
- Chat Presentation
- Onboarding Presentation
- Profile Presentation
- Cloud Functions TS Config
- Theme & Design Tokens
- Browse Data Layer
- Premium Presentation
- Phone OTP Service
- Auth Presentation
- Profile Presentation
- Profile Presentation
- Premium Dependency Injection
- Chat Presentation
- Premium Presentation
- Quiz Builder Domain
- Onboarding Presentation
- Shared App Pages
- Onboarding Presentation
- Firestore Path Constants
- My Quizzes Presentation
- Location Domain
- Shared App Pages
- Shared UI Widgets
- Auth Presentation
- Chat Presentation
- Onboarding Presentation
- Premium Presentation
- Quiz Solve Presentation
- Purchases Service (RevenueCat)
- Premium Domain
- Quiz Solve Presentation
- Premium Domain
- Remote Config Service
- Onboarding Presentation
- App Bootstrap & Routing
- Storage Service (Firebase)
- App Bootstrap & Routing
- Error Handling
- Premium Presentation
- Quiz Solve Domain
- Settings Service
- Onboarding Presentation
- Core Utilities
- Premium Presentation
- Shared UI Widgets
- Quiz Solve Domain
- RevenueCat Setup Docs
- Routing Utilities
- Localization Core (ARB Generated)
- RevenueCat Setup Docs
- Quiz Solve Dependency Injection
- Onboarding Presentation
- Error Handling
- Core Utilities
- Onboarding Domain
- Quiz Solve Presentation
- App Logo Icon Asset
- Core Utilities
- Android MainActivity
- Brand Logo Lockup Assets
- L10n Generation Config
- Routing Utilities
- Lint Configuration
- Pubspec Dependencies
- RevenueCat Setup Docs
- Browse Tab Icon Asset
- Chat Tab Icon Asset
- Wordmark Logo Asset
- My Quizzes Tab Icon Asset
- Paywall Bolt Icon Asset
- Paywall Crown Icon Asset
- Paywall Retry Icon Asset
- Profile Tab Icon Asset
- DevTools Config
- Pubspec Dependencies
- Pubspec Dependencies
- Pubspec Dependencies
- Pubspec Dependencies
- Pubspec Dependencies
- Pubspec Dependencies
- Pubspec Dependencies
- Pubspec Dependencies
- Pubspec Dependencies
- Pubspec Dependencies
- Pubspec Dependencies
- Pubspec Dependencies
- Project README

## God Nodes (most connected - your core abstractions)
1. `QuizBuilderBloc` - 39 edges
2. `AuthFlowBloc` - 36 edges
3. `OnboardingBloc` - 33 edges
4. `_` - 30 edges
5. `ProfileBloc` - 28 edges
6. `PremiumBloc` - 24 edges
7. `_` - 22 edges
8. `Failure` - 21 edges
9. `AuthService` - 21 edges
10. `_` - 20 edges

## Surprising Connections (you probably didn't know these)
- `PremiumRepositoryImpl` --references--> `RevenueCat Offering "premium" (Monthly/Six Month/Annual packages)`  [EXTRACTED]
  lib/features/premium/data/repositories/premium_repository_impl.dart → REVENUECAT_SETUP.md
- `PremiumRepositoryImpl` --references--> `RevenueCat Offering "quiz_credit" (quiz_credit_1/5/10 custom packages)`  [EXTRACTED]
  lib/features/premium/data/repositories/premium_repository_impl.dart → REVENUECAT_SETUP.md
- `PremiumRepositoryImpl` --references--> `RevenueCat Offering "retry_credit" (retry_credit_1/5/10 custom packages)`  [EXTRACTED]
  lib/features/premium/data/repositories/premium_repository_impl.dart → REVENUECAT_SETUP.md
- `CategorySelectionStep onboarding copy (2 draft variants: original + Gemini)` --references--> `CategorySelectionStep`  [EXTRACTED]
  StepNotes.txt → lib/features/quiz_builder/presentation/widgets/category_selection_step.dart
- `ThresholdReviewStep onboarding copy (2 draft variants: original + Gemini)` --references--> `ThresholdReviewStep`  [EXTRACTED]
  StepNotes.txt → lib/features/quiz_builder/presentation/widgets/threshold_review_step.dart

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Quiz Builder Step-by-Step Wizard Flow (category select -> category list -> add question -> threshold review)** — lib_features_quiz_builder_presentation_widgets_category_selection_step_categoryselectionstep, lib_features_quiz_builder_presentation_widgets_category_list_step_categoryliststep, lib_features_quiz_builder_presentation_pages_add_question_page_addquestionpage, lib_features_quiz_builder_presentation_widgets_threshold_review_step_thresholdreviewstep [EXTRACTED 1.00]
- **Premium Fields Server-Only Write Lock Pattern (firestore.rules blocks client writes; revenueCatWebhook is sole writer, gated by shared secret)** — firestore_rules, functions_src_index_revenuecatwebhook, revenuecat_setup_premium_fields, revenuecat_setup_webhook_auth_header_secret, revenuecat_setup_entitlement_triviameet_premium [EXTRACTED 1.00]
- **RevenueCat Monetization Structure (1 entitlement + 3 offerings consumed by PremiumRepositoryImpl)** — revenuecat_setup_offering_premium, revenuecat_setup_offering_quiz_credit, revenuecat_setup_offering_retry_credit, revenuecat_setup_entitlement_triviameet_premium, lib_features_premium_data_repositories_premium_repository_impl_premiumrepositoryimpl [EXTRACTED 1.00]

## Communities (157 total, 27 thin omitted)

### Community 0 - "Localization Core (ARB Generated)"
Cohesion: 0.01
Nodes (258): app_localizations_en.dart, app_localizations_tr.dart, class, accountNotFoundMessage, accountNotFoundTitle, addQuestionAction, addQuestionPageTitle, appName (+250 more)

### Community 1 - "Localization Strings (English)"
Cohesion: 0.01
Nodes (245): app_localizations.dart, accountNotFoundMessage, accountNotFoundTitle, addQuestionAction, addQuestionPageTitle, appName, appTagline, authTermsNote (+237 more)

### Community 2 - "Localization Strings (Turkish)"
Cohesion: 0.01
Nodes (245): accountNotFoundMessage, accountNotFoundTitle, addQuestionAction, addQuestionPageTitle, appName, appTagline, authTermsNote, birthdayLabel (+237 more)

### Community 3 - "Widget Test Suite"
Cohesion: 0.03
Nodes (66): package:flutter_test/flutter_test.dart, package:triviameet/app.dart, package:triviameet/core/di/injector.dart, package:triviameet/core/utils/result.dart, package:triviameet/features/auth/domain/entities/app_user.dart, package:triviameet/features/auth/domain/entities/phone_verification_outcome.dart, package:triviameet/features/auth/domain/repositories/auth_repository.dart, package:triviameet/features/auth/presentation/bloc/auth_bloc.dart (+58 more)

### Community 4 - "Quiz Builder Presentation"
Cohesion: 0.06
Nodes (63): FadePageRoute, _handleSolveQuizTap, _onCategoryFocused, _onCategoryRemoved, _onCategoryToggled, _onPublishRequested, _onQuestionAdded, _onQuestionRemoved (+55 more)

### Community 5 - "My Quizzes Presentation"
Cohesion: 0.05
Nodes (50): ../bloc/my_quizzes_bloc.dart, ../bloc/my_quizzes_event.dart, ../bloc/my_quizzes_state.dart, data/repositories/my_quizzes_repository_impl.dart, ../../domain/repositories/my_quizzes_repository.dart, ../entities/my_quiz_summary.dart, MyQuizzesRepositoryImpl, activateQuiz (+42 more)

### Community 6 - "Browse Presentation"
Cohesion: 0.06
Nodes (51): Bloc, ../bloc/browse_bloc.dart, ../bloc/browse_event.dart, ../bloc/browse_state.dart, browse_event.dart, browse_state.dart, candidate_profile_preview_page.dart, ../../domain/repositories/browse_repository.dart (+43 more)

### Community 7 - "Profile Presentation"
Cohesion: 0.04
Nodes (49): ../bloc/profile_bloc.dart, ../bloc/profile_event.dart, ../bloc/profile_state.dart, accent, badgeText, birthday, _controller, createState (+41 more)

### Community 8 - "Auth Presentation"
Cohesion: 0.09
Nodes (46): auth_flow_event.dart, auth_flow_state.dart, ../../domain/entities/phone_verification_outcome.dart, AuthFlowBloc, _handlePhoneVerified, _isOrphanFailure, _onAccountCreationConfirmed, _onAccountCreationDeclined (+38 more)

### Community 9 - "Chat Presentation"
Cohesion: 0.05
Nodes (44): AutomaticKeepAliveClientMixin, ../bloc/chat_list_bloc.dart, ../bloc/chat_list_event.dart, ../bloc/chat_list_state.dart, chat_list_event.dart, chat_list_state.dart, chat_thread_page.dart, ../../domain/entities/chat_bucket.dart (+36 more)

### Community 10 - "Browse Presentation"
Cohesion: 0.06
Nodes (37): alreadyMatched, build, _buildMaybeBlurredPhoto, candidate, CandidateProfileBody, _CandidateProfileBodyState, CandidateProfilePreviewPage, _categories (+29 more)

### Community 11 - "Profile Data Layer"
Cohesion: 0.06
Nodes (34): ../entities/profile.dart, _authService, deleteAccount, _drinkingFromName, fetchProfile, _firestore, _functions, _genderFromName (+26 more)

### Community 12 - "Auth Presentation"
Cohesion: 0.08
Nodes (30): ../bloc/auth_flow_bloc.dart, ../bloc/auth_flow_event.dart, ../bloc/auth_flow_state.dart, Color, AuthFlowPage, _messageFor, _codeController, createState (+22 more)

### Community 13 - "Location Presentation"
Cohesion: 0.11
Nodes (32): ../../domain/entities/picked_location.dart, close, LocationPickerBloc, _onCameraIdle, _onConfirmRequested, _onCurrentLocationRequested, _onSearchChanged, _onSearchDebounceElapsed (+24 more)

### Community 14 - "Onboarding Data Layer"
Cohesion: 0.07
Nodes (28): dart:io, data/repositories/onboarding_repository_impl.dart, data/repositories/profile_repository_impl.dart, ../../domain/repositories/onboarding_repository.dart, domain/repositories/profile_repository.dart, ../entities/onboarding_draft.dart, _authService, checkOnboardingComplete (+20 more)

### Community 15 - "Theme & Design Tokens"
Cohesion: 0.07
Nodes (29): @immutable, app_colors.dart, app_radii.dart, BuildContext, Gradient, _, AppTheme, _build (+21 more)

### Community 16 - "Shared UI Widgets"
Cohesion: 0.07
Nodes (26): BorderRadius?, ../../core/theme/app_radii.dart, EdgeInsetsGeometry, IconData, build, icon, PaywallGradientIcon, AppAvatar (+18 more)

### Community 17 - "Auth Data Layer"
Cohesion: 0.07
Nodes (29): _authService, authStateChanges, _authStateController, confirmPhoneSignIn, currentUser, discardHeldPhoneCredential, _emit, _hasEmittedOnce (+21 more)

### Community 18 - "Location Domain"
Cohesion: 0.08
Nodes (25): displayName, latitude, longitude, PickedLocation, props, description, placeId, props (+17 more)

### Community 19 - "Browse Domain"
Cohesion: 0.07
Nodes (28): double?, activeQuizId, age, categoryIds, commonCategoryCount, displayName, distanceKm, drinking (+20 more)

### Community 20 - "Cloud Functions Backend"
Cohesion: 0.07
Nodes (27): firestore.rules (locks users/{uid} premium fields from client writes), db, deleteAccount, DeleteAccountResponse, GRANTING_EVENT_TYPES, QUIZ_CREDIT_QUANTITIES, resetQuizCooldowns, ResetQuizCooldownsRequest (+19 more)

### Community 21 - "Quiz Builder Presentation"
Cohesion: 0.12
Nodes (22): add_question_page.dart, ../bloc/quiz_builder_bloc.dart, ../bloc/quiz_builder_event.dart, ../bloc/quiz_builder_state.dart, core/router/fade_page_route.dart, ../../domain/entities/category.dart, ../../domain/entities/quiz_draft.dart, ../../../l10n/generated/app_localizations.dart (+14 more)

### Community 22 - "Core Dependency Injection"
Cohesion: 0.07
Nodes (26): ../../features/auth/auth_injector.dart, ../../features/browse/browse_injector.dart, ../../features/chat/chat_injector.dart, ../../features/location/location_injector.dart, ../../features/my_quizzes/my_quizzes_injector.dart, ../../features/onboarding/onboarding_injector.dart, ../../features/premium/premium_injector.dart, ../../features/profile/profile_injector.dart (+18 more)

### Community 23 - "Chat Presentation"
Cohesion: 0.08
Nodes (23): DateTime?, ChatMessage, createdAt, id, props, senderId, text, copyWith (+15 more)

### Community 24 - "Quiz Builder Presentation"
Cohesion: 0.10
Nodes (23): app_gate_cubit.dart, Cubit, ../cubit/link_accounts_cubit.dart, ../cubit/link_accounts_state.dart, ../../domain/entities/app_user.dart, AppGateCubit, AppGateState, LinkAccountsCubit (+15 more)

### Community 25 - "Premium Presentation"
Cohesion: 0.11
Nodes (22): ../bloc/premium_bloc.dart, ../bloc/premium_event.dart, ../bloc/premium_state.dart, candidateDisplayName, createState, PhotoUnlockPaywallPage, _selectedIndex, createState (+14 more)

### Community 26 - "Quiz Solve Presentation"
Cohesion: 0.08
Nodes (24): ../bloc/quiz_solve_bloc.dart, ../bloc/quiz_solve_event.dart, ../bloc/quiz_solve_state.dart, ../../../chat/presentation/pages/chat_thread_page.dart, code, createState, _ErrorView, _isProcessing (+16 more)

### Community 27 - "Chat Domain"
Cohesion: 0.08
Nodes (22): ../../../browse/domain/entities/browse_candidate.dart, chat_bucket.dart, BrowseCandidate, ChatBucket, attemptId, bucket, canSend, ChatThreadDetail (+14 more)

### Community 28 - "App Bootstrap & Routing"
Cohesion: 0.08
Nodes (25): core/router/go_router_refresh_stream.dart, features/auth/presentation/pages/auth_flow_page.dart, features/auth/presentation/pages/link_accounts_page.dart, features/browse/presentation/pages/browse_page.dart, features/chat/presentation/pages/chat_list_page.dart, features/location/presentation/pages/location_picker_page.dart, features/my_quizzes/presentation/pages/my_quizzes_page.dart, features/onboarding/presentation/pages/onboarding_page.dart (+17 more)

### Community 29 - "Premium Presentation"
Cohesion: 0.08
Nodes (22): ../../domain/entities/purchasable_plan.dart, badge, build, highlighted, onTap, plan, PlanOptionCard, subtitle (+14 more)

### Community 30 - "Onboarding Domain"
Cohesion: 0.08
Nodes (23): extended_info_options.dart, gender.dart, Gender, GenderFilter, birthday, copyWith, drinking, extendedInfo (+15 more)

### Community 31 - "Quiz Builder Presentation"
Cohesion: 0.08
Nodes (24): _applySuggestion, build, _canSave, categoryDisplayName, categorySelection, controller, _correctIndex, createState (+16 more)

### Community 32 - "Chat Presentation"
Cohesion: 0.08
Nodes (23): ../bloc/chat_thread_bloc.dart, ../bloc/chat_thread_event.dart, ../bloc/chat_thread_state.dart, ../bloc/pending_chat_message.dart, ../../../browse/presentation/pages/candidate_profile_preview_page.dart, attemptId, build, canSend (+15 more)

### Community 33 - "Profile Presentation"
Cohesion: 0.08
Nodes (22): ../../domain/entities/profile.dart, ExtendedInfoDraft, birthday, copyWith, extendedInfo, gender, locationDisplayName, name (+14 more)

### Community 34 - "Quiz Solve Presentation"
Cohesion: 0.08
Nodes (22): ../../domain/entities/quiz_to_solve.dart, attemptId, passed, props, questionCount, QuizAttemptResult, score, threshold (+14 more)

### Community 35 - "Profile Presentation"
Cohesion: 0.19
Nodes (24): ProfileBloc, ProfileBirthdayChanged, ProfileDeleteAccountRequested, ProfileEvent, ProfileExtendedInfoChanged, ProfileGenderChanged, ProfilePhotoPicked, ProfilePhotoRemoved (+16 more)

### Community 36 - "Quiz Builder Data Layer"
Cohesion: 0.09
Nodes (21): ../category_cache_service.dart, ../../domain/entities/quiz_attempt_result.dart, ../../domain/entities/quiz_question.dart, ../../domain/entities/seed_question_suggestion.dart, FirebaseFunctions, _authService, _categoryCache, fetchCategories (+13 more)

### Community 37 - "Browse Dependency Injection"
Cohesion: 0.10
Nodes (19): data/category_cache_service.dart, data/repositories/browse_repository_impl.dart, data/repositories/chat_repository_impl.dart, data/repositories/location_repository_impl.dart, data/repositories/quiz_builder_repository_impl.dart, ../../domain/repositories/location_repository.dart, domain/repositories/quiz_builder_repository.dart, setupBrowseInjector (+11 more)

### Community 38 - "Premium Data Layer"
Cohesion: 0.09
Nodes (22): _authService, fetchQuizCreditPlans, fetchRetryCreditPlans, fetchStatus, fetchSubscriptionPlans, _findPackage, _findPackageInAnyOffering, _firestore (+14 more)

### Community 39 - "Shared UI Widgets"
Cohesion: 0.09
Nodes (21): _EditableTextRow, _LanguageChips, _PremiumRow, ProfilePage, _ReadOnlyTextRow, _SectionLabel, _ThemeModeChips, SettingsCubit (+13 more)

### Community 40 - "iOS Runner Tests"
Cohesion: 0.10
Nodes (15): Any, Bool, Flutter, FlutterAppDelegate, FlutterImplicitEngineBridge, FlutterImplicitEngineDelegate, FlutterSceneDelegate, GoogleMaps (+7 more)

### Community 41 - "Browse Data Layer"
Cohesion: 0.11
Nodes (18): ../browse_candidate_mapper.dart, ../../../../core/error/friendly_error.dart, FirebaseFirestore, _authService, _candidatePoolLimit, fetchCandidates, _firestore, _maxResults (+10 more)

### Community 42 - "Browse Presentation"
Cohesion: 0.10
Nodes (18): ../../../../core/error/failure.dart, ../../domain/entities/browse_candidate.dart, copyWith, isLinkingApple, isLinkingGoogle, linkedProviders, notice, props (+10 more)

### Community 43 - "Cloud Functions Dependencies"
Cohesion: 0.10
Nodes (19): firebase-admin, firebase-functions, dependencies, firebase-admin, firebase-functions, devDependencies, typescript, engines (+11 more)

### Community 44 - "Quiz Builder Domain"
Cohesion: 0.10
Nodes (19): int get, categoryId, categorySelections, copyWith, correctOptionIndex, editingQuizId, everyCategoryHasAtLeastOneQuestion, hasAllCategorySelected (+11 more)

### Community 45 - "Quiz Builder Domain"
Cohesion: 0.12
Nodes (17): app_user.dart, Equatable, AppUser, isNewUser, PhoneVerificationOutcome, props, user, PlaceSuggestion (+9 more)

### Community 46 - "Auth Service (Firebase)"
Cohesion: 0.11
Nodes (18): dart:convert, applyDisplayNameIfMissing, authStateChanges, currentUser, deleteCurrentUser, _ensureGoogleSignInInitialized, _firebaseAuth, _generateNonce (+10 more)

### Community 47 - "Onboarding Presentation"
Cohesion: 0.11
Nodes (18): birthday, drinking, file, fromIndex, fullName, gender, height, interestedInGender (+10 more)

### Community 48 - "Premium Presentation"
Cohesion: 0.23
Nodes (18): PremiumBloc, plan, PremiumEvent, PremiumPurchaseRequested, PremiumRestoreRequested, PremiumRetryCreditPurchaseRequested, PremiumStarted, props (+10 more)

### Community 49 - "Auth Presentation"
Cohesion: 0.17
Nodes (16): auth_event.dart, auth_state.dart, AuthBloc, _authRepository, _authSubscription, close, _onSignOutRequested, _onStarted (+8 more)

### Community 50 - "App Bootstrap & Routing"
Cohesion: 0.12
Nodes (17): core/theme/app_theme.dart, features/auth/presentation/bloc/auth_event.dart, features/location/domain/repositories/location_repository.dart, features/onboarding/domain/repositories/onboarding_repository.dart, GoRouter, _appGateCubit, _authBloc, build (+9 more)

### Community 51 - "Shared UI Widgets"
Cohesion: 0.13
Nodes (14): ../../core/theme/quizmeet_colors.dart, build, PaywallBenefitRow, text, AppPrimaryButton, build, isLoading, label (+6 more)

### Community 52 - "Chat Domain"
Cohesion: 0.11
Nodes (16): ../../../core/utils/result.dart, ../entities/browse_candidate.dart, ../entities/chat_message.dart, ../entities/chat_thread_detail.dart, ../entities/chat_thread_summary.dart, BrowseRepositoryImpl, BrowseRepository, fetchCandidates (+8 more)

### Community 53 - "Location Presentation"
Cohesion: 0.11
Nodes (17): ../../domain/entities/place_suggestion.dart, actionFailure, canConfirm, copyWith, displayName, isComplete, isResolvingLocation, isSaving (+9 more)

### Community 54 - "Theme & Design Tokens"
Cohesion: 0.12
Nodes (18): _, AppColors, AppColorSet, bezel, bg, border, dark, error (+10 more)

### Community 55 - "Auth Domain"
Cohesion: 0.11
Nodes (16): AuthProviderType, displayName, email, linkedProviders, photoUrl, props, provider, uid (+8 more)

### Community 56 - "Quiz Builder Presentation"
Cohesion: 0.11
Nodes (17): actionFailure, canProceedFromCategoryList, canProceedFromCategorySelection, categories, copyWith, draft, focusedCategoryId, isComplete (+9 more)

### Community 57 - "Auth Domain"
Cohesion: 0.12
Nodes (16): AppUser? get, ../entities/app_user.dart, ../entities/phone_verification_outcome.dart, authStateChanges, confirmPhoneSignIn, currentUser, discardHeldPhoneCredential, linkAppleToCurrentUser (+8 more)

### Community 58 - "Chat Data Layer"
Cohesion: 0.12
Nodes (16): ../../../browse/data/browse_candidate_mapper.dart, FirebaseDatabase, _authService, _bucketFor, ChatRepositoryImpl, _database, fetchThreads, _firestore (+8 more)

### Community 59 - "Auth Presentation"
Cohesion: 0.12
Nodes (15): data/repositories/auth_repository_impl.dart, ../../domain/repositories/auth_repository.dart, setupAuthInjector, AuthRepositoryImpl, AuthRepository, linkApple, linkGoogle, _repository (+7 more)

### Community 60 - "App Bootstrap & Routing"
Cohesion: 0.12
Nodes (16): features/auth/domain/entities/app_user.dart, features/quiz_builder/domain/repositories/quiz_builder_repository.dart, AppGateStatus, _authBloc, _authSubscription, close, dismissAccountLinkPrompt, _handleAuthState (+8 more)

### Community 61 - "Quiz Builder Data Layer"
Cohesion: 0.12
Nodes (16): Future, _categories, _categoriesLoading, _categoriesSub, _categoryFromDoc, _firestore, _loadCategories, _loadSeedQuestionDocs (+8 more)

### Community 62 - "Shared UI Widgets"
Cohesion: 0.12
Nodes (16): activeColor, AppBottomNavItem, badgeCount, build, currentIndex, iconAsset, isPremium, item (+8 more)

### Community 63 - "Location Presentation"
Cohesion: 0.12
Nodes (15): ../bloc/location_picker_bloc.dart, ../bloc/location_picker_event.dart, ../bloc/location_picker_state.dart, CameraPosition?, GoogleMapController?, _controller, createState, dispose (+7 more)

### Community 64 - "Onboarding Presentation"
Cohesion: 0.17
Nodes (14): ../bloc/onboarding_bloc.dart, ../bloc/onboarding_event.dart, ../../domain/entities/gender.dart, OnboardingBasicInfoChanged, BasicInfoStep, _BasicInfoStepState, build, createState (+6 more)

### Community 65 - "Location Data Layer"
Cohesion: 0.12
Nodes (15): Client, _authService, _coordinatesLabel, _firestore, getCurrentDeviceLocation, hasSavedLocation, _httpClient, _placesApiKey (+7 more)

### Community 66 - "Chat Presentation"
Cohesion: 0.21
Nodes (15): ../../domain/entities/chat_message.dart, ../../domain/entities/chat_thread_detail.dart, ChatThreadBloc, attemptId, ChatThreadDetailReceived, ChatThreadEvent, ChatThreadMessagesReceived, ChatThreadSendRequested (+7 more)

### Community 67 - "Onboarding Presentation"
Cohesion: 0.13
Nodes (14): ../../domain/entities/onboarding_draft.dart, OnboardingDraft, actionFailure, canProceedFromCurrentStep, copyWith, currentStep, draft, isComplete (+6 more)

### Community 68 - "Profile Presentation"
Cohesion: 0.13
Nodes (14): File, birthday, drinking, file, gender, height, job, props (+6 more)

### Community 69 - "Cloud Functions TS Config"
Cohesion: 0.13
Nodes (14): compilerOptions, esModuleInterop, lib, module, outDir, resolveJsonModule, rootDir, skipLibCheck (+6 more)

### Community 70 - "Theme & Design Tokens"
Cohesion: 0.14
Nodes (15): _, AppRadii, AppSharpCorner, avatar, bubble, buttonPrimary, card, chatBubbleIn (+7 more)

### Community 71 - "Browse Data Layer"
Cohesion: 0.14
Nodes (13): ../../../core/utils/name_utils.dart, age, _ageFromBirthday, date, extendedInfo, mapUserDocToBrowseCandidate, name, now (+5 more)

### Community 72 - "Premium Presentation"
Cohesion: 0.14
Nodes (13): ../../domain/entities/premium_status.dart, actionFailure, copyWith, failure, isComplete, isLoading, isPurchasing, PremiumState (+5 more)

### Community 73 - "Phone OTP Service"
Cohesion: 0.15
Nodes (13): FirebaseAuth, int?, autoCredential, buildCredential, _firebaseAuth, FirebasePhoneOtpService, PhoneCodeSent, PhoneOtpService (+5 more)

### Community 74 - "Auth Presentation"
Cohesion: 0.14
Nodes (13): actionFailure, AuthFlowState, AuthFlowStep, canSendCode, canVerifyCode, copyWith, isComplete, isSubmitting (+5 more)

### Community 75 - "Profile Presentation"
Cohesion: 0.14
Nodes (14): _ChatThreadView, _LocationPickerView, _SearchBar, _MyQuizzesView, _DailyLimitView, _PhotoUnlockView, _QuizCreditsView, _RetryPaywallView (+6 more)

### Community 76 - "Profile Presentation"
Cohesion: 0.14
Nodes (13): _onBirthdayChanged, _onDeleteAccountRequested, _onExtendedInfoChanged, _onGenderChanged, _onPhotoPicked, _onPhotoRemoved, _onSignOutRequested, _onStarted (+5 more)

### Community 77 - "Premium Dependency Injection"
Cohesion: 0.17
Nodes (11): app.dart, core/error/error_reporter.dart, dart:ui, data/repositories/premium_repository_impl.dart, ../../domain/repositories/premium_repository.dart, firebase_options.dart, setupPremiumInjector, main (+3 more)

### Community 78 - "Chat Presentation"
Cohesion: 0.15
Nodes (12): chat_thread_event.dart, chat_thread_state.dart, _attemptId, _authService, close, _detailSubscription, _messagesSubscription, _onDetailReceived (+4 more)

### Community 79 - "Premium Presentation"
Cohesion: 0.15
Nodes (12): Duration?, createState, DailyLimitPaywallPage, dispose, _formatDuration, _openQuizCredits, _remaining, _selectedIndex (+4 more)

### Community 80 - "Quiz Builder Domain"
Cohesion: 0.15
Nodes (12): ../entities/category.dart, ../entities/quiz_draft.dart, ../entities/seed_question_suggestion.dart, QuizBuilderRepositoryImpl, fetchCategories, fetchSeedSuggestions, fetchSubcategories, hasActiveQuiz (+4 more)

### Community 81 - "Onboarding Presentation"
Cohesion: 0.17
Nodes (12): ../extended_info_labels.dart, build, createState, dispose, _emit, ExtendedInfoStep, _ExtendedInfoStepState, _heightController (+4 more)

### Community 82 - "Shared App Pages"
Cohesion: 0.17
Nodes (12): ../../../features/chat/domain/entities/chat_thread_summary.dart, ../../../features/chat/domain/repositories/chat_repository.dart, build, createState, _isPremiumStream, navigationShell, RootShellPage, _RootShellPageState (+4 more)

### Community 83 - "Onboarding Presentation"
Cohesion: 0.33
Nodes (13): OnboardingBloc, OnboardingEvent, OnboardingExtendedInfoChanged, OnboardingPhotoCleared, OnboardingPhotoPicked, OnboardingPhotosReordered, OnboardingPreferencesChanged, OnboardingStepBackRequested (+5 more)

### Community 84 - "Firestore Path Constants"
Cohesion: 0.17
Nodes (13): _, categories, chats, constants, databaseId, FirestorePaths, instance, quizAttempts (+5 more)

### Community 85 - "My Quizzes Presentation"
Cohesion: 0.17
Nodes (11): ../../domain/entities/my_quiz_summary.dart, actionFailure, busyQuizId, canAddMore, copyWith, failure, isLoading, MyQuizzesState (+3 more)

### Community 86 - "Location Domain"
Cohesion: 0.17
Nodes (11): ../entities/picked_location.dart, ../entities/place_suggestion.dart, LocationRepositoryImpl, getCurrentDeviceLocation, hasSavedLocation, LocationRepository, resolvePlace, reverseGeocode (+3 more)

### Community 87 - "Shared App Pages"
Cohesion: 0.18
Nodes (11): ../../../features/auth/presentation/bloc/auth_bloc.dart, ../../../features/auth/presentation/bloc/auth_state.dart, ../../../features/profile/domain/repositories/profile_repository.dart, build, createState, _precached, _precacheOwnPhotos, SplashPage (+3 more)

### Community 88 - "Shared UI Widgets"
Cohesion: 0.18
Nodes (11): ../../features/premium/domain/entities/premium_status.dart, ../../features/premium/domain/repositories/premium_repository.dart, build, createState, dispose, initState, _isPremium, PremiumStatusBuilder (+3 more)

### Community 89 - "Auth Presentation"
Cohesion: 0.18
Nodes (12): _, authenticated, authenticating, AuthState, AuthStatus, failure, initial, isAuthenticating (+4 more)

### Community 90 - "Chat Presentation"
Cohesion: 0.17
Nodes (11): actionFailure, ChatThreadState, copyWith, detail, isLoadingDetail, isSending, loadFailure, messages (+3 more)

### Community 91 - "Onboarding Presentation"
Cohesion: 0.17
Nodes (11): _onBasicInfoChanged, _onExtendedInfoChanged, _onPhotoCleared, _onPhotoPicked, _onPhotosReordered, _onPreferencesChanged, _onStepBack, _onStepNext (+3 more)

### Community 92 - "Premium Presentation"
Cohesion: 0.17
Nodes (11): createState, _openRetryCredits, questionCount, RetryPaywallPage, score, _selectedIndex, targetDisplayName, targetId (+3 more)

### Community 93 - "Quiz Solve Presentation"
Cohesion: 0.30
Nodes (12): QuizSolveBloc, QuizSolveEvent, QuizSolveNextRequested, QuizSolveOptionSelected, QuizSolveStarted, QuizSolveState, build, _FailedResultActions (+4 more)

### Community 94 - "Purchases Service (RevenueCat)"
Cohesion: 0.17
Nodes (11): _apiKey, configure, _configured, getOfferings, isUserCancelled, logIn, logOut, purchasePackage (+3 more)

### Community 95 - "Premium Domain"
Cohesion: 0.18
Nodes (10): bool get, dailySolveCount, dailySolveResetAt, extraQuizCredits, extraRetryCredits, isBlockedFromSolving, isPremium, kFreeDailySolveLimit (+2 more)

### Community 96 - "Quiz Solve Presentation"
Cohesion: 0.18
Nodes (10): dart:math, ../../domain/entities/submitted_answer.dart, domain/repositories/quiz_solve_repository.dart, _onNextRequested, _onOptionSelected, _onStarted, _random, _repository (+2 more)

### Community 97 - "Premium Domain"
Cohesion: 0.18
Nodes (10): ../entities/premium_status.dart, ../entities/purchasable_plan.dart, fetchQuizCreditPlans, fetchRetryCreditPlans, fetchStatus, fetchSubscriptionPlans, purchase, restorePurchases (+2 more)

### Community 98 - "Remote Config Service"
Cohesion: 0.18
Nodes (10): firestore_paths.dart, _cache, _doc, _firestore, getBool, _loadDoc, _loading, RemoteConfigService (+2 more)

### Community 99 - "Onboarding Presentation"
Cohesion: 0.18
Nodes (10): build, index, isMain, isUploading, onTap, _PhotoSlot, _reorder, _ReorderablePhotoSlot (+2 more)

### Community 100 - "App Bootstrap & Routing"
Cohesion: 0.18
Nodes (10): SettingsService, locale, props, _service, setLocale, setThemeMode, themeMode, Locale? (+2 more)

### Community 101 - "Storage Service (Firebase)"
Cohesion: 0.20
Nodes (9): dart:isolate, FirebaseStorage, _processImageInIsolate, _storage, uploadUserPhoto, package:firebase_storage/firebase_storage.dart, package:flutter_image_compress/flutter_image_compress.dart, package:flutter/services.dart (+1 more)

### Community 102 - "App Bootstrap & Routing"
Cohesion: 0.22
Nodes (9): _, capture, ErrorReporter, android, DefaultFirebaseOptions, ios, package:firebase_core/firebase_core.dart, package:flutter/foundation.dart (+1 more)

### Community 103 - "Error Handling"
Cohesion: 0.31
Nodes (9): BusinessRuleFailure, code, Failure, message, NetworkFailure, NotFoundFailure, PermissionFailure, props (+1 more)

### Community 104 - "Premium Presentation"
Cohesion: 0.20
Nodes (9): _badgeFor, build, onSelect, plans, selectedIndex, SubscriptionTierPicker, _titleFor, plan_tile.dart (+1 more)

### Community 105 - "Quiz Solve Domain"
Cohesion: 0.20
Nodes (9): props, questions, quizId, QuizToSolve, targetDisplayName, targetId, targetMainPhotoUrl, threshold (+1 more)

### Community 106 - "Settings Service"
Cohesion: 0.20
Nodes (9): _languageCodeKey, _prefs, readLocale, readThemeMode, _themeModeKey, writeLocale, writeThemeMode, package:shared_preferences/shared_preferences.dart (+1 more)

### Community 107 - "Onboarding Presentation"
Cohesion: 0.22
Nodes (8): ../bloc/onboarding_state.dart, OnboardingPage, _titleFor, ../../../../shared/widgets/step_progress_bar.dart, ../widgets/basic_info_step.dart, ../widgets/extended_info_step.dart, ../widgets/photos_step.dart, ../widgets/preferences_step.dart

### Community 108 - "Core Utilities"
Cohesion: 0.33
Nodes (8): ../error/failure.dart, Err, failure, Ok, Result, value, R, T

### Community 109 - "Premium Presentation"
Cohesion: 0.22
Nodes (8): _afterPurchaseFailure, _onPurchaseRequested, _onRestoreRequested, _onRetryCreditPurchaseRequested, _onStarted, _repository, premium_event.dart, premium_state.dart

### Community 110 - "Shared UI Widgets"
Cohesion: 0.22
Nodes (8): actions, build, isPremium, preferredSize, PremiumAppBar, title, PreferredSizeWidget, Size get

### Community 111 - "Quiz Solve Domain"
Cohesion: 0.25
Nodes (7): ../entities/quiz_attempt_result.dart, ../entities/quiz_to_solve.dart, ../entities/submitted_answer.dart, QuizSolveRepositoryImpl, loadQuiz, QuizSolveRepository, submitAttempt

### Community 112 - "RevenueCat Setup Docs"
Cohesion: 0.25
Nodes (8): iOS Launch Screen Assets customization instructions, PremiumRepositoryImpl, PremiumRepository, triviameet project manifest ("TriviaMeet - quiz-based matching, not swiping"), RevenueCat Entitlement "TriviaMeet Premium", RevenueCat Offering "premium" (Monthly/Six Month/Annual packages), RevenueCat Offering "quiz_credit" (quiz_credit_1/5/10 custom packages), RevenueCat Offering "retry_credit" (retry_credit_1/5/10 custom packages)

### Community 113 - "Routing Utilities"
Cohesion: 0.29
Nodes (6): ChangeNotifier, dart:async, dispose, GoRouterRefreshStream, _subscription, StreamSubscription

### Community 114 - "Localization Core (ARB Generated)"
Cohesion: 0.40
Nodes (6): AppLocalizations, _AppLocalizationsDelegate, AppLocalizationsEn, of, AppLocalizationsTr, LocalizationsDelegate

### Community 115 - "RevenueCat Setup Docs"
Cohesion: 0.40
Nodes (6): assets/paywall/ asset bundle declaration, purchases_flutter dependency (RevenueCat Flutter SDK, ^9.6.0), App Store Connect (iOS subscriptions/IAP + review), Bundle ID / package name com.softrick.quizmeet, Google Play Console (Android subscriptions/IAP + review), RevenueCat (IAP backend/SDK service)

### Community 116 - "Quiz Solve Dependency Injection"
Cohesion: 0.40
Nodes (4): ../../core/di/injector.dart, data/repositories/quiz_solve_repository_impl.dart, setupQuizSolveInjector, presentation/bloc/quiz_solve_bloc.dart

### Community 117 - "Onboarding Presentation"
Cohesion: 0.40
Nodes (4): ../../domain/entities/extended_info_options.dart, relationshipGoalLabel, smokingLabel, zodiacSignLabel

### Community 118 - "Error Handling"
Cohesion: 0.50
Nodes (5): error_reporter.dart, failure.dart, _, FriendlyError, from

### Community 119 - "Core Utilities"
Cohesion: 0.40
Nodes (4): Iterable, firstOrNull, IterableFirstOrNull, _FirstOrNullSafe

### Community 120 - "Onboarding Domain"
Cohesion: 0.40
Nodes (4): DrinkingStatus, RelationshipGoal, SmokingStatus, ZodiacSign

### Community 121 - "Quiz Solve Presentation"
Cohesion: 0.40
Nodes (4): displayIndex, props, targetDisplayName, targetId

### Community 122 - "App Logo Icon Asset"
Cohesion: 0.67
Nodes (4): TriviaMeet App Logo Icon, Orange Speech-Bubble Shape (#E8752E), Purple/Maroon Speech-Bubble Shape (#6E1F4A), QuizMeet / TriviaMeet Flutter App

### Community 123 - "Core Utilities"
Cohesion: 0.50
Nodes (3): firstNameOf, split, trimmed

### Community 125 - "Brand Logo Lockup Assets"
Cohesion: 1.00
Nodes (3): TriviaMeet Icon Mark, TriviaMeet Logo Lockup, TriviaMeet Wordmark

### Community 126 - "L10n Generation Config"
Cohesion: 0.67
Nodes (3): AppLocalizations (generated output class from arb-dir lib/l10n), l10n.yaml (Flutter gen-l10n localization config), flutter_localizations SDK dependency + generate:true

## Knowledge Gaps
- **2052 isolated node(s):** `name`, `private`, `build`, `build:watch`, `serve` (+2047 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **27 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `AuthService` connect `Browse Dependency Injection` to `Chat Presentation`, `Location Data Layer`, `Quiz Builder Data Layer`, `My Quizzes Presentation`, `Premium Data Layer`, `Browse Data Layer`, `Profile Data Layer`, `Premium Dependency Injection`, `Chat Presentation`, `Onboarding Data Layer`, `Auth Service (Firebase)`, `Auth Data Layer`, `Chat Data Layer`, `Auth Presentation`?**
  _High betweenness centrality (0.024) - this node is a cross-community bridge._
- **Why does `AppLocalizations` connect `Localization Core (ARB Generated)` to `Localization Core (ARB Generated)`, `Quiz Solve Presentation`?**
  _High betweenness centrality (0.020) - this node is a cross-community bridge._
- **Why does `_` connect `App Bootstrap & Routing` to `Quiz Builder Presentation`, `Quiz Builder Presentation`, `Purchases Service (RevenueCat)`, `Routing Utilities`?**
  _High betweenness centrality (0.017) - this node is a cross-community bridge._
- **What connects `name`, `private`, `build` to the rest of the system?**
  _2052 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Localization Core (ARB Generated)` be split into smaller, more focused modules?**
  _Cohesion score 0.007722007722007722 - nodes in this community are weakly interconnected._
- **Should `Localization Strings (English)` be split into smaller, more focused modules?**
  _Cohesion score 0.008130081300813009 - nodes in this community are weakly interconnected._
- **Should `Localization Strings (Turkish)` be split into smaller, more focused modules?**
  _Cohesion score 0.008130081300813009 - nodes in this community are weakly interconnected._