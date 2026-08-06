# Graph Report - quizmeet  (2026-08-05)

## Corpus Check
- 216 files · ~89,545 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 3579 nodes · 5454 edges · 173 communities (141 shown, 32 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS · INFERRED: 6 edges (avg confidence: 0.8)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `5c95ae9f`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- app_localizations.dart
- app_localizations_en.dart
- app_localizations_tr.dart
- widget_test.dart
- QuizBuilderBloc
- my_quizzes_page.dart
- notification_service.dart
- profile_page.dart
- QuizSolveBloc
- chat_list_page.dart
- candidate_profile_preview_page.dart
- profile_repository_impl.dart
- auth_flow_bloc.dart
- location_picker_page.dart
- quiz_builder_repository_impl.dart
- quizmeet_colors.dart
- report_modal.dart
- auth_repository_impl.dart
- List
- browse_candidate.dart
- index.ts
- category_selection_step.dart
- injector.dart
- my_quiz_summary.dart
- chat_repository_impl.dart
- ../../l10n/generated/app_localizations.dart
- quiz_solve_page.dart
- chat_thread_summary.dart
- _
- daily_limit_paywall_page.dart
- onboarding_draft.dart
- add_question_page.dart
- chat_thread_page.dart
- profile.dart
- quiz_solve_state.dart
- StatelessWidget
- ../../../core/utils/result.dart
- quiz_solve_bloc.dart
- premium_repository_impl.dart
- basic_info_step.dart
- AppDelegate
- browse_repository_impl.dart
- landing_step.dart
- package.json
- quiz_draft.dart
- retry_paywall_page.dart
- auth_service.dart
- onboarding_event.dart
- State
- auth_bloc.dart
- app.dart
- auth_flow_page.dart
- String?
- location_picker_state.dart
- _
- Equatable
- quiz_builder_state.dart
- auth_repository.dart
- subscription_tier_picker.dart
- LocationPickerBloc
- app_gate_cubit.dart
- category_cache_service.dart
- app_bottom_nav_bar.dart
- browse_page.dart
- extended_info_step.dart
- location_repository_impl.dart
- premium_repository.dart
- onboarding_state.dart
- profile_event.dart
- compilerOptions
- ../../core/di/injector.dart
- browse_candidate_mapper.dart
- premium_state.dart
- phone_otp_service.dart
- auth_flow_state.dart
- onboarding_tutorial_service.dart
- browse_state.dart
- AuthFlowBloc
- chat_thread_bloc.dart
- app_loading_indicator.dart
- quiz_builder_repository.dart
- quiz_builder_bloc.dart
- chat_list_bloc.dart
- remote_config_service.dart
- _
- my_quizzes_state.dart
- location_repository.dart
- splash_page.dart
- dart:async
- _
- chat_thread_state.dart
- quiz_builder_page.dart
- onboarding_bloc.dart
- plan_option_card.dart
- ../../../../shared/widgets/app_primary_button.dart
- location_picker_bloc.dart
- phone_entry_step.dart
- result.dart
- root_shell_page.dart
- profile_bloc.dart
- otp_entry_step.dart
- main.dart
- QuizBuilderThresholdChanged
- ../../core/theme/app_radii.dart
- storage_service.dart
- quiz_solve_repository_impl.dart
- auth_injector.dart
- ../../core/error/failure.dart
- quiz_to_solve.dart
- link_accounts_page.dart
- MyQuizzesBloc
- app_legal_notice.dart
- onboarding_page.dart
- quiz_solve_event.dart
- AppLocalizations
- RevenueCat (IAP backend/SDK service)
- onboarding_repository_impl.dart
- chat_repository.dart
- _
- Iterable
- settings_cubit.dart
- settings_service.dart
- TriviaMeet App Logo Icon
- name_utils.dart
- MainActivity
- TriviaMeet Icon Mark
- l10n.yaml (Flutter gen-l10n localization config)
- OnboardingBloc
- analysis_options.yaml (includes package:flutter_lints/flutter.yaml)
- image_picker dependency (^1.2.3, macOS variant transitively pulls path_provider_foundation)
- env.json (gitignored local config holding REVENUECAT_API_KEY)
- Browse Tab Icon
- Chat Tab Icon
- TriviaMeet Wordmark Logo
- My Quizzes Tab Icon (Speech Bubble with Question Mark)
- Bolt Icon
- Crown Icon (Paywall)
- Retry Icon (icon_retry.svg)
- Profile Tab Icon
- devtools_options.yaml (DevTools extension enablement settings)
- cloud_firestore dependency (^6.7.1)
- cloud_functions dependency (^6.1.1)
- firebase_auth dependency (^6.5.6)
- firebase_core dependency (^4.12.1)
- firebase_database dependency (^12.0.0)
- firebase_storage dependency (^13.4.5)
- flutter_bloc dependency (state management, ^9.1.1)
- geocoding dependency (^5.0.0)
- geolocator dependency (^14.0.3)
- get_it dependency (dependency injection, ^8.0.3)
- go_router dependency (routing, ^16.2.4)
- google_maps_flutter dependency (^2.18.0)
- quizmeet README (Flutter starter boilerplate)
- package:flutter_bloc/flutter_bloc.dart
- AGENTS.md
- CLAUDE.md
- _handleData
- Push Notification Contract
- my_quizzes_bloc.dart
- Failure
- FadePageRoute
- package:flutter/material.dart
- PremiumRepository
- package:go_router/go_router.dart
- chat_thread_event.dart
- Onboarding Tutorial Firestore Spec
- CandidateProfileBody
- _KeepAlivePageState
- _PhotoGallery

## God Nodes (most connected - your core abstractions)
1. `QuizBuilderBloc` - 40 edges
2. `AuthFlowBloc` - 36 edges
3. `OnboardingBloc` - 34 edges
4. `_` - 31 edges
5. `ProfileBloc` - 30 edges
6. `AuthService` - 25 edges
7. `PremiumBloc` - 24 edges
8. `_` - 22 edges
9. `Failure` - 21 edges
10. `_` - 20 edges

## Surprising Connections (you probably didn't know these)
- `CategorySelectionStep onboarding copy (2 draft variants: original + Gemini)` --references--> `CategorySelectionStep`  [EXTRACTED]
  StepNotes.txt → lib/features/quiz_builder/presentation/widgets/category_selection_step.dart
- `PremiumRepositoryImpl` --references--> `RevenueCat Offering "premium" (Monthly/Six Month/Annual packages)`  [EXTRACTED]
  lib/features/premium/data/repositories/premium_repository_impl.dart → REVENUECAT_SETUP.md
- `PremiumRepositoryImpl` --references--> `RevenueCat Offering "quiz_credit" (quiz_credit_1/5/10 custom packages)`  [EXTRACTED]
  lib/features/premium/data/repositories/premium_repository_impl.dart → REVENUECAT_SETUP.md
- `PremiumRepositoryImpl` --references--> `RevenueCat Offering "retry_credit" (retry_credit_1/5/10 custom packages)`  [EXTRACTED]
  lib/features/premium/data/repositories/premium_repository_impl.dart → REVENUECAT_SETUP.md
- `AddQuestionPage onboarding copy (2 draft variants: original + Gemini)` --references--> `AddQuestionPage`  [EXTRACTED]
  StepNotes.txt → lib/features/quiz_builder/presentation/pages/add_question_page.dart

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Quiz Builder Step-by-Step Wizard Flow (category select -> category list -> add question -> threshold review)** — lib_features_quiz_builder_presentation_widgets_category_selection_step_categoryselectionstep, lib_features_quiz_builder_presentation_widgets_category_list_step_categoryliststep, lib_features_quiz_builder_presentation_pages_add_question_page_addquestionpage, lib_features_quiz_builder_presentation_widgets_threshold_review_step_thresholdreviewstep [EXTRACTED 1.00]
- **Premium Fields Server-Only Write Lock Pattern (firestore.rules blocks client writes; revenueCatWebhook is sole writer, gated by shared secret)** — firestore_rules, functions_src_index_revenuecatwebhook, revenuecat_setup_premium_fields, revenuecat_setup_webhook_auth_header_secret, revenuecat_setup_entitlement_triviameet_premium [EXTRACTED 1.00]
- **RevenueCat Monetization Structure (1 entitlement + 3 offerings consumed by PremiumRepositoryImpl)** — revenuecat_setup_offering_premium, revenuecat_setup_offering_quiz_credit, revenuecat_setup_offering_retry_credit, revenuecat_setup_entitlement_triviameet_premium, lib_features_premium_data_repositories_premium_repository_impl_premiumrepositoryimpl [EXTRACTED 1.00]

## Communities (173 total, 32 thin omitted)

### Community 0 - "app_localizations.dart"
Cohesion: 0.01
Nodes (317): app_localizations_en.dart, app_localizations_tr.dart, class, accountNotFoundMessage, accountNotFoundTitle, addQuestionAction, addQuestionPageTitle, appName (+309 more)

### Community 1 - "app_localizations_en.dart"
Cohesion: 0.01
Nodes (304): accountNotFoundMessage, accountNotFoundTitle, addQuestionAction, addQuestionPageTitle, appName, appTagline, authLegalBetween, authLegalPrefix (+296 more)

### Community 2 - "app_localizations_tr.dart"
Cohesion: 0.01
Nodes (304): app_localizations.dart, accountNotFoundMessage, accountNotFoundTitle, addQuestionAction, addQuestionPageTitle, appName, appTagline, authLegalBetween (+296 more)

### Community 3 - "widget_test.dart"
Cohesion: 0.03
Nodes (69): package:flutter_test/flutter_test.dart, package:triviameet/app.dart, package:triviameet/core/di/injector.dart, package:triviameet/core/utils/result.dart, package:triviameet/features/auth/domain/entities/app_user.dart, package:triviameet/features/auth/domain/entities/phone_verification_outcome.dart, package:triviameet/features/auth/domain/repositories/auth_repository.dart, package:triviameet/features/auth/presentation/bloc/auth_bloc.dart (+61 more)

### Community 4 - "QuizBuilderBloc"
Cohesion: 0.16
Nodes (29): QuizBuilderBloc, categoryId, editingQuizId, language, localId, props, question, QuizBuilderCategoryFocused (+21 more)

### Community 5 - "my_quizzes_page.dart"
Cohesion: 0.09
Nodes (21): ../bloc/my_quizzes_bloc.dart, ../bloc/my_quizzes_event.dart, ../bloc/my_quizzes_state.dart, action, _categories, _CenteredMessage, createState, initState (+13 more)

### Community 6 - "notification_service.dart"
Cohesion: 0.06
Nodes (33): @pragma, FirebaseMessaging, FlutterLocalNotificationsPlugin, _appIsReady, attachRouter, _channel, _deviceDocument, dispose (+25 more)

### Community 7 - "profile_page.dart"
Cohesion: 0.03
Nodes (65): ../../../auth/domain/entities/app_user.dart, ../../../auth/presentation/cubit/link_accounts_cubit.dart, ../../../auth/presentation/cubit/link_accounts_state.dart, ../bloc/profile_bloc.dart, ../bloc/profile_event.dart, ../bloc/profile_state.dart, accent, badgeText (+57 more)

### Community 8 - "QuizSolveBloc"
Cohesion: 0.38
Nodes (12): QuizSolveBloc, QuizSolveAbandonRequested, QuizSolveEvent, QuizSolveNextRequested, QuizSolveOptionSelected, QuizSolveStarted, build, _confirmAbandon (+4 more)

### Community 9 - "chat_list_page.dart"
Cohesion: 0.11
Nodes (19): AutomaticKeepAliveClientMixin, ../bloc/chat_list_bloc.dart, ../bloc/chat_list_event.dart, ../bloc/chat_list_state.dart, action, _CenteredMessage, ChatListPage, createState (+11 more)

### Community 10 - "candidate_profile_preview_page.dart"
Cohesion: 0.06
Nodes (34): alreadyMatched, build, _buildMaybeBlurredPhoto, candidate, CandidateProfilePreviewPage, _categories, child, _controller (+26 more)

### Community 11 - "profile_repository_impl.dart"
Cohesion: 0.06
Nodes (34): ../entities/profile.dart, _authService, deleteAccount, _drinkingFromName, fetchProfile, _firestore, _functions, _genderFromName (+26 more)

### Community 12 - "auth_flow_bloc.dart"
Cohesion: 0.11
Nodes (18): auth_flow_event.dart, auth_flow_state.dart, ../../domain/entities/phone_verification_outcome.dart, _handlePhoneVerified, _isOrphanFailure, _onAccountCreationConfirmed, _onAccountCreationDeclined, _onAppleSignInRequested (+10 more)

### Community 13 - "location_picker_page.dart"
Cohesion: 0.12
Nodes (17): ../bloc/location_picker_bloc.dart, ../bloc/location_picker_event.dart, ../bloc/location_picker_state.dart, CameraPosition?, GoogleMapController?, _controller, createState, dispose (+9 more)

### Community 14 - "quiz_builder_repository_impl.dart"
Cohesion: 0.10
Nodes (20): ../category_cache_service.dart, data/category_cache_service.dart, data/onboarding_tutorial_service.dart, data/repositories/quiz_builder_repository_impl.dart, ../../domain/entities/seed_question_suggestion.dart, domain/repositories/quiz_builder_repository.dart, CategoryCacheService, OnboardingTutorialService (+12 more)

### Community 15 - "quizmeet_colors.dart"
Cohesion: 0.05
Nodes (44): @immutable, app_colors.dart, app_radii.dart, BuildContext, Gradient, _, AppRadii, AppSharpCorner (+36 more)

### Community 16 - "report_modal.dart"
Cohesion: 0.06
Nodes (38): app_primary_button.dart, ../domain/moderation_types.dart, ../domain/repositories/moderation_repository.dart, ModerationRepositoryImpl, FeedbackType, ReportSource, ReportType, value (+30 more)

### Community 17 - "auth_repository_impl.dart"
Cohesion: 0.06
Nodes (32): _authService, authStateChanges, _authStateController, confirmPhoneSignIn, currentUser, discardHeldPhoneCredential, _emit, _hasEmittedOnce (+24 more)

### Community 18 - "List"
Cohesion: 0.06
Nodes (30): chat_message.dart, ChatMessagePage, hasMore, messages, props, displayName, latitude, longitude (+22 more)

### Community 19 - "browse_candidate.dart"
Cohesion: 0.07
Nodes (28): double?, activeQuizId, age, categoryIds, commonCategoryCount, displayName, distanceKm, drinking (+20 more)

### Community 20 - "index.ts"
Cohesion: 0.05
Nodes (37): firestore.rules (locks users/{uid} premium fields from client writes), db, deleteAccount, DeleteAccountResponse, GRANTING_EVENT_TYPES, initializeNewUserCredits, INVALID_TOKEN_CODES, NotificationLanguage (+29 more)

### Community 21 - "category_selection_step.dart"
Cohesion: 0.13
Nodes (20): add_question_page.dart, ../bloc/quiz_builder_bloc.dart, ../bloc/quiz_builder_event.dart, ../bloc/quiz_builder_state.dart, core/router/fade_page_route.dart, ../../domain/entities/category.dart, ../../domain/entities/quiz_draft.dart, QuizCategorySelection (+12 more)

### Community 22 - "injector.dart"
Cohesion: 0.07
Nodes (27): ../../features/auth/auth_injector.dart, ../../features/browse/browse_injector.dart, ../../features/chat/chat_injector.dart, ../../features/location/location_injector.dart, ../../features/my_quizzes/my_quizzes_injector.dart, ../../features/onboarding/onboarding_injector.dart, ../../features/premium/premium_injector.dart, ../../features/profile/profile_injector.dart (+19 more)

### Community 23 - "my_quiz_summary.dart"
Cohesion: 0.07
Nodes (24): DateTime?, ChatMessage, createdAt, id, props, senderId, text, copyWith (+16 more)

### Community 24 - "chat_repository_impl.dart"
Cohesion: 0.08
Nodes (25): ../../../browse/data/browse_candidate_mapper.dart, FirebaseDatabase, _authService, _bucketFor, _database, fetchThreads, _firestore, _functions (+17 more)

### Community 25 - "../../l10n/generated/app_localizations.dart"
Cohesion: 0.09
Nodes (23): ../bloc/premium_bloc.dart, ../bloc/premium_state.dart, ../../l10n/generated/app_localizations.dart, relationshipGoalLabel, smokingLabel, zodiacSignLabel, createState, QuizCreditsPaywallPage (+15 more)

### Community 26 - "quiz_solve_page.dart"
Cohesion: 0.06
Nodes (31): ../bloc/quiz_solve_bloc.dart, ../bloc/quiz_solve_event.dart, ../bloc/quiz_solve_state.dart, ../../../chat/presentation/pages/chat_thread_page.dart, _allowPop, code, createState, enforceAttemptLimits (+23 more)

### Community 27 - "chat_thread_summary.dart"
Cohesion: 0.08
Nodes (22): ../../../browse/domain/entities/browse_candidate.dart, chat_bucket.dart, BrowseCandidate, ChatBucket, attemptId, bucket, canSend, ChatThreadDetail (+14 more)

### Community 28 - "_"
Cohesion: 0.08
Nodes (26): core/router/go_router_refresh_stream.dart, features/auth/presentation/pages/auth_flow_page.dart, features/auth/presentation/pages/link_accounts_page.dart, features/browse/presentation/pages/browse_page.dart, features/chat/presentation/pages/chat_list_page.dart, features/chat/presentation/pages/chat_thread_page.dart, features/location/presentation/pages/location_picker_page.dart, features/my_quizzes/presentation/pages/my_quizzes_page.dart (+18 more)

### Community 29 - "daily_limit_paywall_page.dart"
Cohesion: 0.14
Nodes (13): Duration?, createState, DailyLimitPaywallPage, _DailyLimitView, dispose, _formatDuration, _openQuizCredits, _remaining (+5 more)

### Community 30 - "onboarding_draft.dart"
Cohesion: 0.08
Nodes (23): extended_info_options.dart, gender.dart, Gender, GenderFilter, birthday, copyWith, drinking, extendedInfo (+15 more)

### Community 31 - "add_question_page.dart"
Cohesion: 0.07
Nodes (27): AddQuestionPage, _AddQuestionPageState, _applySuggestion, build, _canSave, categoryDisplayName, categorySelection, controller (+19 more)

### Community 32 - "chat_thread_page.dart"
Cohesion: 0.07
Nodes (27): ../bloc/chat_thread_bloc.dart, ../bloc/chat_thread_event.dart, ../bloc/chat_thread_state.dart, ../bloc/pending_chat_message.dart, ../../../browse/presentation/pages/candidate_profile_preview_page.dart, attemptId, build, canSend (+19 more)

### Community 33 - "profile.dart"
Cohesion: 0.09
Nodes (21): ../../domain/entities/profile.dart, ExtendedInfoDraft, birthday, copyWith, extendedInfo, gender, locationDisplayName, name (+13 more)

### Community 34 - "quiz_solve_state.dart"
Cohesion: 0.08
Nodes (24): attemptId, passed, props, questionCount, QuizAttemptResult, score, threshold, actionFailure (+16 more)

### Community 35 - "StatelessWidget"
Cohesion: 0.13
Nodes (35): ProfileBloc, ProfileBirthdayChanged, ProfileDeleteAccountRequested, ProfileEvent, ProfileExtendedInfoChanged, ProfileGenderChanged, ProfilePhotoPicked, ProfilePhotoRemoved (+27 more)

### Community 36 - "../../../core/utils/result.dart"
Cohesion: 0.11
Nodes (15): ../../../core/utils/result.dart, ../entities/my_quiz_summary.dart, ../entities/quiz_attempt_result.dart, ../entities/quiz_to_solve.dart, ../entities/submitted_answer.dart, MyQuizzesRepositoryImpl, activateQuiz, deleteQuiz (+7 more)

### Community 37 - "quiz_solve_bloc.dart"
Cohesion: 0.17
Nodes (11): dart:math, ../../domain/entities/submitted_answer.dart, _onAbandonRequested, _onNextRequested, _onOptionSelected, _onStarted, _random, _remoteConfigService (+3 more)

### Community 38 - "premium_repository_impl.dart"
Cohesion: 0.05
Nodes (40): data/repositories/premium_repository_impl.dart, _authService, fetchQuizCreditPlans, fetchRetryCreditPlans, fetchStatus, fetchSubscriptionPlans, _findPackage, _findPackageInAnyOffering (+32 more)

### Community 39 - "basic_info_step.dart"
Cohesion: 0.17
Nodes (14): ../bloc/onboarding_bloc.dart, ../bloc/onboarding_event.dart, ../../domain/entities/gender.dart, OnboardingBasicInfoChanged, BasicInfoStep, _BasicInfoStepState, build, createState (+6 more)

### Community 40 - "AppDelegate"
Cohesion: 0.10
Nodes (15): Any, Bool, Flutter, FlutterAppDelegate, FlutterImplicitEngineBridge, FlutterImplicitEngineDelegate, FlutterSceneDelegate, GoogleMaps (+7 more)

### Community 41 - "browse_repository_impl.dart"
Cohesion: 0.06
Nodes (33): ../browse_candidate_mapper.dart, data/repositories/browse_repository_impl.dart, data/repositories/quiz_solve_repository_impl.dart, ../../domain/repositories/browse_repository.dart, domain/repositories/quiz_solve_repository.dart, ../entities/browse_candidate.dart, setupBrowseInjector, _authService (+25 more)

### Community 42 - "landing_step.dart"
Cohesion: 0.25
Nodes (8): Future, _AppVersionLabel, _AppVersionLabelState, createState, _packageInfo, package:package_info_plus/package_info_plus.dart, PackageInfo, ../../../../shared/widgets/quizmeet_logo.dart

### Community 43 - "package.json"
Cohesion: 0.10
Nodes (19): firebase-admin, firebase-functions, dependencies, firebase-admin, firebase-functions, devDependencies, typescript, engines (+11 more)

### Community 44 - "quiz_draft.dart"
Cohesion: 0.10
Nodes (20): int get, categoryId, categorySelections, copyWith, correctOptionIndex, editingQuizId, everyCategoryHasAtLeastOneQuestion, hasAllCategorySelected (+12 more)

### Community 45 - "retry_paywall_page.dart"
Cohesion: 0.09
Nodes (22): ../bloc/premium_event.dart, candidateDisplayName, createState, PhotoUnlockPaywallPage, _PhotoUnlockView, _selectedIndex, createState, _openRetryCredits (+14 more)

### Community 46 - "auth_service.dart"
Cohesion: 0.10
Nodes (19): applyDisplayNameIfMissing, authStateChanges, currentUser, deleteCurrentUser, _ensureGoogleSignInInitialized, _firebaseAuth, _generateNonce, getGoogleCredential (+11 more)

### Community 47 - "onboarding_event.dart"
Cohesion: 0.11
Nodes (18): birthday, drinking, file, fromIndex, fullName, gender, height, interestedInGender (+10 more)

### Community 48 - "State"
Cohesion: 0.14
Nodes (29): ../../domain/repositories/premium_repository.dart, _afterPurchaseFailure, _onPurchaseRequested, _onRestoreRequested, _onRetryCreditPurchaseRequested, _onStarted, PremiumBloc, _repository (+21 more)

### Community 49 - "auth_bloc.dart"
Cohesion: 0.17
Nodes (16): auth_event.dart, auth_state.dart, AuthBloc, _authRepository, _authSubscription, close, _onSignOutRequested, _onStarted (+8 more)

### Community 50 - "app.dart"
Cohesion: 0.09
Nodes (23): core/theme/app_theme.dart, dart:ui, features/auth/presentation/bloc/auth_event.dart, GoRouter?, _appGateCubit, _authBloc, build, createState (+15 more)

### Community 51 - "auth_flow_page.dart"
Cohesion: 0.14
Nodes (13): ../bloc/auth_flow_bloc.dart, ../bloc/auth_flow_event.dart, ../bloc/auth_flow_state.dart, Color, AuthFlowPage, _messageFor, color, _ProviderDot (+5 more)

### Community 52 - "String?"
Cohesion: 0.11
Nodes (16): AuthProviderType, displayName, email, linkedProviders, photoUrl, props, provider, uid (+8 more)

### Community 53 - "location_picker_state.dart"
Cohesion: 0.11
Nodes (17): ../../domain/entities/place_suggestion.dart, actionFailure, canConfirm, copyWith, displayName, isComplete, isResolvingLocation, isSaving (+9 more)

### Community 54 - "_"
Cohesion: 0.12
Nodes (18): _, AppColors, AppColorSet, bezel, bg, border, dark, error (+10 more)

### Community 55 - "Equatable"
Cohesion: 0.12
Nodes (17): app_user.dart, Equatable, AppUser, isNewUser, PhoneVerificationOutcome, props, user, Category (+9 more)

### Community 56 - "quiz_builder_state.dart"
Cohesion: 0.11
Nodes (17): actionFailure, canProceedFromCategoryList, canProceedFromCategorySelection, categories, copyWith, draft, focusedCategoryId, isComplete (+9 more)

### Community 57 - "auth_repository.dart"
Cohesion: 0.09
Nodes (22): AppUser? get, ../entities/app_user.dart, ../entities/phone_verification_outcome.dart, AuthRepositoryImpl, AuthRepository, authStateChanges, confirmPhoneSignIn, currentUser (+14 more)

### Community 58 - "subscription_tier_picker.dart"
Cohesion: 0.20
Nodes (9): _badgeFor, build, onSelect, plans, selectedIndex, SubscriptionTierPicker, _titleFor, plan_tile.dart (+1 more)

### Community 59 - "LocationPickerBloc"
Cohesion: 0.26
Nodes (17): LocationPickerBloc, latitude, LocationPickerCameraIdle, LocationPickerConfirmRequested, LocationPickerCurrentLocationRequested, LocationPickerEvent, LocationPickerSearchChanged, LocationPickerSearchDebounceElapsed (+9 more)

### Community 60 - "app_gate_cubit.dart"
Cohesion: 0.11
Nodes (18): features/auth/domain/entities/app_user.dart, features/location/domain/repositories/location_repository.dart, features/onboarding/domain/repositories/onboarding_repository.dart, features/quiz_builder/domain/repositories/quiz_builder_repository.dart, AppGateStatus, _authBloc, _authSubscription, close (+10 more)

### Community 61 - "category_cache_service.dart"
Cohesion: 0.12
Nodes (16): _categories, _categoriesLoading, _categoriesSub, _categoryFromDoc, _firestore, _handleWatchError, _loadCategories, _loadSeedQuestionDocs (+8 more)

### Community 62 - "app_bottom_nav_bar.dart"
Cohesion: 0.11
Nodes (17): activeColor, AppBottomNavBar, AppBottomNavItem, badgeCount, build, currentIndex, iconAsset, isPremium (+9 more)

### Community 63 - "browse_page.dart"
Cohesion: 0.05
Nodes (61): ../bloc/browse_bloc.dart, ../bloc/browse_event.dart, ../bloc/browse_state.dart, browse_event.dart, browse_state.dart, candidate_profile_preview_page.dart, BrowseBloc, _onAgeRangeChanged (+53 more)

### Community 64 - "extended_info_step.dart"
Cohesion: 0.15
Nodes (13): ../../domain/entities/extended_info_options.dart, ../extended_info_labels.dart, build, createState, dispose, _emit, ExtendedInfoStep, _ExtendedInfoStepState (+5 more)

### Community 65 - "location_repository_impl.dart"
Cohesion: 0.07
Nodes (28): Client, ../../core/error/friendly_error.dart, dart:convert, FirebaseFirestore, _authService, _coordinatesLabel, _firestore, getCurrentDeviceLocation (+20 more)

### Community 66 - "premium_repository.dart"
Cohesion: 0.18
Nodes (10): ../entities/premium_status.dart, ../entities/purchasable_plan.dart, fetchQuizCreditPlans, fetchRetryCreditPlans, fetchStatus, fetchSubscriptionPlans, purchase, restorePurchases (+2 more)

### Community 67 - "onboarding_state.dart"
Cohesion: 0.14
Nodes (13): OnboardingDraft, actionFailure, canProceedFromCurrentStep, copyWith, currentStep, draft, isComplete, isLastStep (+5 more)

### Community 68 - "profile_event.dart"
Cohesion: 0.12
Nodes (18): File, DrinkingStatus, RelationshipGoal, SmokingStatus, ZodiacSign, birthday, drinking, file (+10 more)

### Community 69 - "compilerOptions"
Cohesion: 0.13
Nodes (14): compilerOptions, esModuleInterop, lib, module, outDir, resolveJsonModule, rootDir, skipLibCheck (+6 more)

### Community 70 - "../../core/di/injector.dart"
Cohesion: 0.10
Nodes (23): ../../core/di/injector.dart, data/repositories/chat_repository_impl.dart, data/repositories/location_repository_impl.dart, data/repositories/my_quizzes_repository_impl.dart, data/repositories/onboarding_repository_impl.dart, data/repositories/profile_repository_impl.dart, ../../domain/repositories/chat_repository.dart, ../../domain/repositories/onboarding_repository.dart (+15 more)

### Community 71 - "browse_candidate_mapper.dart"
Cohesion: 0.13
Nodes (14): ../../../core/utils/name_utils.dart, ../../domain/entities/browse_candidate.dart, age, _ageFromBirthday, date, extendedInfo, mapUserDocToBrowseCandidate, name (+6 more)

### Community 72 - "premium_state.dart"
Cohesion: 0.14
Nodes (13): ../../domain/entities/premium_status.dart, actionFailure, copyWith, failure, isComplete, isLoading, isPurchasing, PremiumState (+5 more)

### Community 73 - "phone_otp_service.dart"
Cohesion: 0.15
Nodes (13): FirebaseAuth, int?, autoCredential, buildCredential, _firebaseAuth, FirebasePhoneOtpService, PhoneCodeSent, PhoneOtpService (+5 more)

### Community 74 - "auth_flow_state.dart"
Cohesion: 0.14
Nodes (13): actionFailure, AuthFlowState, AuthFlowStep, canSendCode, canVerifyCode, copyWith, isComplete, isSubmitting (+5 more)

### Community 75 - "onboarding_tutorial_service.dart"
Cohesion: 0.15
Nodes (12): ../../domain/entities/onboarding_tutorial_content.dart, _authService, contentFor, _documentId, _englishFallbacks, _fallback, markForDisplay, _nonEmptyString (+4 more)

### Community 76 - "browse_state.dart"
Cohesion: 0.09
Nodes (20): BrowseState, candidates, copyWith, currentCandidateIndex, failure, isLoading, maxAgeYears, maxDistanceKm (+12 more)

### Community 77 - "AuthFlowBloc"
Cohesion: 0.23
Nodes (21): AuthFlowBloc, AuthFlowAccountCreationConfirmed, AuthFlowAccountCreationDeclined, AuthFlowAppleSignInRequested, AuthFlowBackRequested, AuthFlowCreateAccountTapped, AuthFlowEvent, AuthFlowGoogleSignInRequested (+13 more)

### Community 78 - "chat_thread_bloc.dart"
Cohesion: 0.12
Nodes (15): chat_thread_event.dart, chat_thread_state.dart, _attemptId, _authService, close, _compareMessages, _detailSubscription, _messagesSubscription (+7 more)

### Community 79 - "app_loading_indicator.dart"
Cohesion: 0.25
Nodes (7): AppLoadingIndicator, AppLoadingOverlay, build, child, isLoading, label, size

### Community 80 - "quiz_builder_repository.dart"
Cohesion: 0.15
Nodes (12): ../entities/category.dart, ../entities/quiz_draft.dart, ../entities/seed_question_suggestion.dart, QuizBuilderRepositoryImpl, fetchCategories, fetchSeedSuggestions, fetchSubcategories, hasActiveQuiz (+4 more)

### Community 81 - "quiz_builder_bloc.dart"
Cohesion: 0.11
Nodes (17): _onCategoryFocused, _onCategoryRemoved, _onCategoryToggled, _onLanguageChanged, _onPublishRequested, _onQuestionAdded, _onQuestionRemoved, _onQuestionUpdated (+9 more)

### Community 82 - "chat_list_bloc.dart"
Cohesion: 0.19
Nodes (14): Bloc, chat_list_event.dart, chat_list_state.dart, ../../domain/entities/chat_thread_summary.dart, ChatListBloc, _onRefresh, _onStarted, _repository (+6 more)

### Community 83 - "remote_config_service.dart"
Cohesion: 0.15
Nodes (12): auth_service.dart, firestore_paths.dart, _authService, _cache, _doc, _firestore, getBool, getDocument (+4 more)

### Community 84 - "_"
Cohesion: 0.14
Nodes (15): _, announcements, categories, chats, constants, databaseId, feedbacks, FirestorePaths (+7 more)

### Community 85 - "my_quizzes_state.dart"
Cohesion: 0.09
Nodes (21): bool get, ../../domain/entities/my_quiz_summary.dart, actionFailure, busyQuizId, canAddMore, copyWith, failure, isLoading (+13 more)

### Community 86 - "location_repository.dart"
Cohesion: 0.17
Nodes (11): ../entities/picked_location.dart, ../entities/place_suggestion.dart, LocationRepositoryImpl, getCurrentDeviceLocation, hasSavedLocation, LocationRepository, resolvePlace, reverseGeocode (+3 more)

### Community 87 - "splash_page.dart"
Cohesion: 0.18
Nodes (11): ../../../features/auth/presentation/bloc/auth_bloc.dart, ../../../features/auth/presentation/bloc/auth_state.dart, ../../../features/profile/domain/repositories/profile_repository.dart, build, createState, _precached, _precacheOwnPhotos, SplashPage (+3 more)

### Community 88 - "dart:async"
Cohesion: 0.12
Nodes (16): ChangeNotifier, dart:async, ../../features/premium/domain/entities/premium_status.dart, dispose, GoRouterRefreshStream, _subscription, build, createState (+8 more)

### Community 89 - "_"
Cohesion: 0.18
Nodes (12): _, authenticated, authenticating, AuthState, AuthStatus, failure, initial, isAuthenticating (+4 more)

### Community 90 - "chat_thread_state.dart"
Cohesion: 0.12
Nodes (16): ../../domain/entities/chat_message.dart, actionFailure, ChatThreadState, copyWith, detail, hasMoreMessages, isLoadingDetail, isLoadingOlderMessages (+8 more)

### Community 91 - "quiz_builder_page.dart"
Cohesion: 0.12
Nodes (16): createState, editingQuizId, initState, onPublished, QuizBuilderPage, _QuizBuilderView, _QuizBuilderViewState, _showTutorial (+8 more)

### Community 92 - "onboarding_bloc.dart"
Cohesion: 0.13
Nodes (16): _onBasicInfoChanged, _onExtendedInfoChanged, _onPhotoCleared, _onPhotoPicked, _onPhotosReordered, _onPreferencesChanged, _onStepBack, _onStepNext (+8 more)

### Community 93 - "plan_option_card.dart"
Cohesion: 0.08
Nodes (23): ../../domain/entities/purchasable_plan.dart, identifier, period, PlanPeriod, priceString, props, PurchasablePlan, quantity (+15 more)

### Community 94 - "../../../../shared/widgets/app_primary_button.dart"
Cohesion: 0.33
Nodes (7): _, build, content, OnboardingTutorialSheet, show, _TutorialSheetBody, ../../../../shared/widgets/app_primary_button.dart

### Community 95 - "location_picker_bloc.dart"
Cohesion: 0.12
Nodes (15): ../../domain/entities/picked_location.dart, ../../domain/repositories/location_repository.dart, close, _onCameraIdle, _onConfirmRequested, _onCurrentLocationRequested, _onSearchChanged, _onSearchDebounceElapsed (+7 more)

### Community 96 - "phone_entry_step.dart"
Cohesion: 0.18
Nodes (12): AuthFlowSendCodeRequested, build, createState, dispose, initState, _isValid, _parseInitial, _phoneController (+4 more)

### Community 97 - "result.dart"
Cohesion: 0.29
Nodes (8): ../error/failure.dart, Err, failure, Ok, Result, value, R, T

### Community 98 - "root_shell_page.dart"
Cohesion: 0.15
Nodes (13): ../../../features/chat/domain/entities/chat_thread_summary.dart, ../../../features/chat/domain/repositories/chat_repository.dart, ../../features/premium/domain/repositories/premium_repository.dart, build, createState, _isPremiumStream, navigationShell, RootShellPage (+5 more)

### Community 99 - "profile_bloc.dart"
Cohesion: 0.14
Nodes (13): domain/repositories/profile_repository.dart, _onBirthdayChanged, _onDeleteAccountRequested, _onExtendedInfoChanged, _onGenderChanged, _onPhotoPicked, _onPhotoRemoved, _onSignOutRequested (+5 more)

### Community 100 - "otp_entry_step.dart"
Cohesion: 0.21
Nodes (11): AuthFlowOtpCodeChanged, AuthFlowVerifyCodeRequested, build, _codeController, createState, dispose, initState, OtpEntryStep (+3 more)

### Community 101 - "main.dart"
Cohesion: 0.12
Nodes (17): app.dart, ../core/error/error_reporter.dart, firebase_options.dart, _, capture, ErrorReporter, android, DefaultFirebaseOptions (+9 more)

### Community 102 - "QuizBuilderThresholdChanged"
Cohesion: 0.22
Nodes (9): QuizBuilderThresholdChanged, CategoryListStep, build, ThresholdReviewStep, AddQuestionPage onboarding copy (2 draft variants: original + Gemini), CategorySelectionStep onboarding copy (2 draft variants: original + Gemini), CategoryListStep onboarding copy (2 draft variants: original + Gemini), Gemini-revised copy variant (AI rewrite of original step copy, marked by "Gemini" heading) (+1 more)

### Community 103 - "../../core/theme/app_radii.dart"
Cohesion: 0.05
Nodes (37): BorderRadius?, ../../core/theme/app_radii.dart, EdgeInsetsGeometry, IconData, build, icon, PaywallGradientIcon, AppAvatar (+29 more)

### Community 104 - "storage_service.dart"
Cohesion: 0.20
Nodes (9): dart:isolate, FirebaseStorage, _processImageInIsolate, _storage, uploadUserPhoto, package:firebase_storage/firebase_storage.dart, package:flutter_image_compress/flutter_image_compress.dart, package:flutter/services.dart (+1 more)

### Community 105 - "quiz_solve_repository_impl.dart"
Cohesion: 0.15
Nodes (12): ../../domain/entities/quiz_attempt_result.dart, ../../domain/entities/quiz_question.dart, ../../domain/entities/quiz_to_solve.dart, FirebaseFunctions, _firestore, _functions, loadQuiz, QuizSolveRepositoryImpl (+4 more)

### Community 106 - "auth_injector.dart"
Cohesion: 0.25
Nodes (7): data/repositories/auth_repository_impl.dart, ../../domain/repositories/auth_repository.dart, setupAuthInjector, presentation/bloc/auth_bloc.dart, presentation/bloc/auth_flow_bloc.dart, presentation/cubit/link_accounts_cubit.dart, ../../../../services/phone_otp_service.dart

### Community 107 - "../../core/error/failure.dart"
Cohesion: 0.10
Nodes (18): ../../core/error/failure.dart, ../../domain/entities/chat_bucket.dart, copyWith, isLinkingApple, isLinkingGoogle, linkedProviders, notice, props (+10 more)

### Community 108 - "quiz_to_solve.dart"
Cohesion: 0.20
Nodes (9): props, questions, quizId, QuizToSolve, targetDisplayName, targetId, targetMainPhotoUrl, threshold (+1 more)

### Community 109 - "link_accounts_page.dart"
Cohesion: 0.18
Nodes (14): app_gate_cubit.dart, Cubit, ../cubit/link_accounts_cubit.dart, ../cubit/link_accounts_state.dart, ../../domain/entities/app_user.dart, AppGateCubit, AppGateState, LinkAccountsCubit (+6 more)

### Community 110 - "MyQuizzesBloc"
Cohesion: 0.32
Nodes (13): MyQuizzesBloc, MyQuizzesActivateRequested, MyQuizzesDeleteRequested, MyQuizzesEvent, MyQuizzesRefreshRequested, MyQuizzesStarted, props, quizId (+5 more)

### Community 111 - "app_legal_notice.dart"
Cohesion: 0.17
Nodes (12): AppLegalNotice, _AppLegalNoticeState, build, createState, dispose, initState, _openLegalPage, _privacyRecognizer (+4 more)

### Community 112 - "onboarding_page.dart"
Cohesion: 0.22
Nodes (8): ../bloc/onboarding_state.dart, OnboardingPage, _titleFor, ../../../../shared/widgets/step_progress_bar.dart, ../widgets/basic_info_step.dart, ../widgets/extended_info_step.dart, ../widgets/photos_step.dart, ../widgets/preferences_step.dart

### Community 113 - "quiz_solve_event.dart"
Cohesion: 0.25
Nodes (7): Completer, completion, displayIndex, isRetry, props, targetDisplayName, targetId

### Community 114 - "AppLocalizations"
Cohesion: 0.40
Nodes (6): AppLocalizations, _AppLocalizationsDelegate, AppLocalizationsEn, of, AppLocalizationsTr, LocalizationsDelegate

### Community 115 - "RevenueCat (IAP backend/SDK service)"
Cohesion: 0.40
Nodes (6): assets/paywall/ asset bundle declaration, purchases_flutter dependency (RevenueCat Flutter SDK, ^9.6.0), App Store Connect (iOS subscriptions/IAP + review), Bundle ID / package name com.softrick.quizmeet, Google Play Console (Android subscriptions/IAP + review), RevenueCat (IAP backend/SDK service)

### Community 116 - "onboarding_repository_impl.dart"
Cohesion: 0.11
Nodes (18): dart:io, ../../domain/entities/onboarding_draft.dart, ../entities/onboarding_draft.dart, _authService, checkOnboardingComplete, _firestore, OnboardingRepositoryImpl, _orNull (+10 more)

### Community 117 - "chat_repository.dart"
Cohesion: 0.13
Nodes (14): ../entities/chat_message.dart, ../entities/chat_message_page.dart, ../entities/chat_thread_detail.dart, ../entities/chat_thread_summary.dart, ChatRepositoryImpl, ChatRepository, fetchThreads, loadOlderMessages (+6 more)

### Community 118 - "_"
Cohesion: 0.50
Nodes (5): error_reporter.dart, failure.dart, _, FriendlyError, from

### Community 119 - "Iterable"
Cohesion: 0.40
Nodes (4): Iterable, firstOrNull, IterableFirstOrNull, _FirstOrNullSafe

### Community 120 - "settings_cubit.dart"
Cohesion: 0.18
Nodes (10): SettingsService, locale, props, _service, setLocale, setThemeMode, themeMode, Locale? (+2 more)

### Community 121 - "settings_service.dart"
Cohesion: 0.20
Nodes (9): _languageCodeKey, _prefs, readLocale, readThemeMode, _themeModeKey, writeLocale, writeThemeMode, package:shared_preferences/shared_preferences.dart (+1 more)

### Community 122 - "TriviaMeet App Logo Icon"
Cohesion: 0.67
Nodes (4): TriviaMeet App Logo Icon, Orange Speech-Bubble Shape (#E8752E), Purple/Maroon Speech-Bubble Shape (#6E1F4A), QuizMeet / TriviaMeet Flutter App

### Community 123 - "name_utils.dart"
Cohesion: 0.50
Nodes (3): firstNameOf, split, trimmed

### Community 125 - "TriviaMeet Icon Mark"
Cohesion: 1.00
Nodes (3): TriviaMeet Icon Mark, TriviaMeet Logo Lockup, TriviaMeet Wordmark

### Community 126 - "l10n.yaml (Flutter gen-l10n localization config)"
Cohesion: 0.67
Nodes (3): AppLocalizations (generated output class from arb-dir lib/l10n), l10n.yaml (Flutter gen-l10n localization config), flutter_localizations SDK dependency + generate:true

### Community 127 - "OnboardingBloc"
Cohesion: 0.18
Nodes (19): OnboardingBloc, OnboardingEvent, OnboardingExtendedInfoChanged, OnboardingPhotoCleared, OnboardingPhotoPicked, OnboardingPhotosReordered, OnboardingPreferencesChanged, build (+11 more)

### Community 157 - "package:flutter_bloc/flutter_bloc.dart"
Cohesion: 0.25
Nodes (7): linkApple, linkGoogle, _repository, unlinkApple, unlinkGoogle, link_accounts_state.dart, package:flutter_bloc/flutter_bloc.dart

### Community 160 - "_handleData"
Cohesion: 0.50
Nodes (4): _openChatList, _handleData, AppRoutePaths.home, AppRoutePaths.homeChat

### Community 161 - "Push Notification Contract"
Cohesion: 0.50
Nodes (3): Admin announcements, Push Notification Contract, Report result

### Community 162 - "my_quizzes_bloc.dart"
Cohesion: 0.25
Nodes (7): ../../domain/repositories/my_quizzes_repository.dart, _onActivateRequested, _onDeleteRequested, _onLoad, _repository, my_quizzes_event.dart, my_quizzes_state.dart

### Community 163 - "Failure"
Cohesion: 0.31
Nodes (9): BusinessRuleFailure, code, Failure, message, NetworkFailure, NotFoundFailure, PermissionFailure, props (+1 more)

### Community 164 - "FadePageRoute"
Cohesion: 0.29
Nodes (7): FadePageRoute, _handleSolveQuizTap, QuizBuilderQuestionRemoved, build, CategoryQuestionsReviewPage, build, PageRouteBuilder

### Community 165 - "package:flutter/material.dart"
Cohesion: 0.09
Nodes (21): ../../core/theme/quizmeet_colors.dart, build, PaywallBenefitRow, text, build, NotImplementedPage, title, actions (+13 more)

### Community 166 - "PremiumRepository"
Cohesion: 0.25
Nodes (8): iOS Launch Screen Assets customization instructions, PremiumRepositoryImpl, PremiumRepository, triviameet project manifest ("TriviaMeet - quiz-based matching, not swiping"), RevenueCat Entitlement "TriviaMeet Premium", RevenueCat Offering "premium" (Monthly/Six Month/Annual packages), RevenueCat Offering "quiz_credit" (quiz_credit_1/5/10 custom packages), RevenueCat Offering "retry_credit" (retry_credit_1/5/10 custom packages)

### Community 168 - "chat_thread_event.dart"
Cohesion: 0.18
Nodes (20): ../../domain/entities/chat_message_page.dart, ../../domain/entities/chat_thread_detail.dart, ChatThreadBloc, attemptId, ChatThreadDetailReceived, ChatThreadEvent, ChatThreadMessagesReceived, ChatThreadOlderMessagesRequested (+12 more)

### Community 169 - "Onboarding Tutorial Firestore Spec"
Cohesion: 0.25
Nodes (7): Admin panel validation, App resolution and fallback behavior, Document schema, Example Admin SDK write, Field definitions, Firestore location, Onboarding Tutorial Firestore Spec

## Knowledge Gaps
- **2432 isolated node(s):** `name`, `private`, `build`, `build:watch`, `serve` (+2427 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **32 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `AuthService` connect `../../core/di/injector.dart` to `chat_thread_page.dart`, `location_repository_impl.dart`, `premium_repository_impl.dart`, `browse_repository_impl.dart`, `auth_injector.dart`, `profile_repository_impl.dart`, `onboarding_tutorial_service.dart`, `chat_thread_bloc.dart`, `quiz_builder_repository_impl.dart`, `auth_service.dart`, `auth_repository_impl.dart`, `remote_config_service.dart`, `onboarding_repository_impl.dart`, `injector.dart`, `chat_repository_impl.dart`?**
  _High betweenness centrality (0.028) - this node is a cross-community bridge._
- **Why does `AppLocalizations` connect `AppLocalizations` to `app_localizations.dart`, `quiz_solve_page.dart`?**
  _High betweenness centrality (0.015) - this node is a cross-community bridge._
- **Why does `_` connect `_` to `chat_repository_impl.dart`, `remote_config_service.dart`, `main.dart`?**
  _High betweenness centrality (0.013) - this node is a cross-community bridge._
- **What connects `name`, `private`, `build` to the rest of the system?**
  _2432 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `app_localizations.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.006289308176100629 - nodes in this community are weakly interconnected._
- **Should `app_localizations_en.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.006557377049180328 - nodes in this community are weakly interconnected._
- **Should `app_localizations_tr.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.006557377049180328 - nodes in this community are weakly interconnected._