# Graph Report - quizmeet  (2026-08-11)

## Corpus Check
- 228 files · ~103,859 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 3983 nodes · 6031 edges · 174 communities (143 shown, 31 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS · INFERRED: 6 edges (avg confidence: 0.8)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `f08eaf1c`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- app_localizations.dart
- app_localizations_tr.dart
- app_localizations_en.dart
- widget_test.dart
- profile_page.dart
- browse_page.dart
- location_picker_page.dart
- quizmeet_colors.dart
- candidate_profile_preview_page.dart
- ../../core/di/injector.dart
- profile_repository_impl.dart
- index.ts
- _
- report_modal.dart
- auth_repository_impl.dart
- notification_service.dart
- my_quizzes_page.dart
- List
- profile.dart
- quiz_solve_page.dart
- profile_repository.dart
- premium_repository.dart
- chat_thread_page.dart
- browse_candidate.dart
- onboarding_draft.dart
- injector.dart
- quiz_builder_bloc.dart
- AuthService
- chat_repository_impl.dart
- chat_thread_summary.dart
- ProfileBloc
- quiz_builder_repository_impl.dart
- profile_bloc_test.dart
- category_cache_service.dart
- app.dart
- premium_repository_impl.dart
- zoomable_photo_viewer.dart
- ../../../../shared/widgets/app_primary_button.dart
- my_quizzes_state.dart
- BrowseBloc
- chat_repository.dart
- AuthFlowBloc
- AppDelegate
- onboarding_bloc.dart
- quiz_solve_bloc.dart
- chat_thread_event.dart
- app_gate_cubit.dart
- quiz_draft.dart
- interest_question_step.dart
- user_photo.dart
- dart:async
- browse_bloc.dart
- package.json
- onboarding_event.dart
- StatelessWidget
- quiz_builder_state.dart
- quiz_solve_state.dart
- auth_service.dart
- profile_bloc.dart
- auth_repository.dart
- chat_list_state.dart
- my_quiz_summary.dart
- auth_bloc.dart
- chat_thread_state.dart
- location_picker_state.dart
- _
- link_accounts_page.dart
- ../../../../shared/domain/quiz_language.dart
- app_bottom_nav_bar.dart
- quiz_builder_page.dart
- location_repository_impl.dart
- my_quizzes_repository_impl.dart
- pending_chat_message.dart
- remote_config_service.dart
- Equatable
- chat_thread_bloc.dart
- location_repository.dart
- profile_event.dart
- chat_message.dart
- root_shell_page.dart
- compilerOptions
- _
- app_loading_indicator.dart
- browse_bloc_test.dart
- chat_local_cache_service.dart
- onboarding_repository_impl.dart
- chat_list_bloc.dart
- OnboardingBloc
- premium_state.dart
- phone_otp_service.dart
- auth_flow_state.dart
- StatefulWidget
- onboarding_state.dart
- purchases_service.dart
- auth_injector.dart
- splash_page.dart
- settings_cubit.dart
- quiz_builder_repository.dart
- package:flutter_bloc/flutter_bloc.dart
- browse_state.dart
- app_legal_notice.dart
- ../../../core/utils/result.dart
- ../../core/error/failure.dart
- QuizSolveBloc
- main.dart
- plan_option_card.dart
- settings_service.dart
- quiz_attempts_page.dart
- link_accounts_cubit.dart
- String?
- package:flutter/material.dart
- premium_app_bar.dart
- Photo Moderation — Admin Panel Integration Guide
- storage_service.dart
- PremiumRepository
- quiz_to_solve.dart
- State
- Failure
- quiz_solve_event.dart
- Onboarding Tutorial Firestore Spec
- chat_injector.dart
- my_quizzes_bloc.dart
- my_quizzes_injector.dart
- AppLocalizations
- RevenueCat (IAP backend/SDK service)
- _
- TriviaMeet App Logo Icon
- iterable_x.dart
- name_utils.dart
- _handleData
- ../../core/theme/app_radii.dart
- Push Notification Contract
- MainActivity
- TriviaMeet Icon Mark
- l10n.yaml (Flutter gen-l10n localization config)
- AGENTS.md
- analysis_options.yaml (includes package:flutter_lints/flutter.yaml)
- CLAUDE.md
- image_picker dependency (^1.2.3, macOS variant transitively pulls path_provider_foundation)
- env.json (gitignored local config holding REVENUECAT_API_KEY)
- chat_list_page.dart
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
- browse_repository_impl.dart
- result.dart
- landing_step.dart
- revenueCatWebhook
- package:go_router/go_router.dart
- allowedWaitingListOrigin
- INVALID_TOKEN_CODES

## God Nodes (most connected - your core abstractions)
1. `AuthFlowBloc` - 36 edges
2. `OnboardingBloc` - 34 edges
3. `_` - 33 edges
4. `QuizBuilderBloc` - 32 edges
5. `ProfileBloc` - 31 edges
6. `AuthService` - 25 edges
7. `ChatThreadBloc` - 24 edges
8. `PremiumBloc` - 24 edges
9. `Failure` - 22 edges
10. `_` - 22 edges

## Surprising Connections (you probably didn't know these)
- `PremiumRepositoryImpl` --references--> `RevenueCat Offering "premium" (Monthly/Six Month/Annual packages)`  [EXTRACTED]
  lib/features/premium/data/repositories/premium_repository_impl.dart → REVENUECAT_SETUP.md
- `PremiumRepositoryImpl` --references--> `RevenueCat Offering "quiz_credit" (quiz_credit_1/5/10 custom packages)`  [EXTRACTED]
  lib/features/premium/data/repositories/premium_repository_impl.dart → REVENUECAT_SETUP.md
- `PremiumRepositoryImpl` --references--> `RevenueCat Offering "retry_credit" (retry_credit_1/5/10 custom packages)`  [EXTRACTED]
  lib/features/premium/data/repositories/premium_repository_impl.dart → REVENUECAT_SETUP.md
- `ThresholdReviewStep onboarding copy (2 draft variants: original + Gemini)` --references--> `ThresholdReviewStep`  [EXTRACTED]
  StepNotes.txt → lib/features/quiz_builder/presentation/widgets/threshold_review_step.dart
- `assets/paywall/ asset bundle declaration` --semantically_similar_to--> `RevenueCat (IAP backend/SDK service)`  [INFERRED] [semantically similar]
  pubspec.yaml → REVENUECAT_SETUP.md

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Premium Fields Server-Only Write Lock Pattern (firestore.rules blocks client writes; revenueCatWebhook is sole writer, gated by shared secret)** — firestore_rules, functions_src_index_revenuecatwebhook, revenuecat_setup_premium_fields, revenuecat_setup_webhook_auth_header_secret, revenuecat_setup_entitlement_triviameet_premium [EXTRACTED 1.00]
- **RevenueCat Monetization Structure (1 entitlement + 3 offerings consumed by PremiumRepositoryImpl)** — revenuecat_setup_offering_premium, revenuecat_setup_offering_quiz_credit, revenuecat_setup_offering_retry_credit, revenuecat_setup_entitlement_triviameet_premium, lib_features_premium_data_repositories_premium_repository_impl_premiumrepositoryimpl [EXTRACTED 1.00]

## Communities (174 total, 31 thin omitted)

### Community 0 - "app_localizations.dart"
Cohesion: 0.01
Nodes (342): app_localizations_en.dart, app_localizations_tr.dart, class, accountNotFoundMessage, accountNotFoundTitle, addAnotherQuestionAction, appName, appTagline (+334 more)

### Community 1 - "app_localizations_tr.dart"
Cohesion: 0.01
Nodes (329): app_localizations.dart, accountNotFoundMessage, accountNotFoundTitle, addAnotherQuestionAction, appName, appTagline, authLegalBetween, authLegalPrefix (+321 more)

### Community 2 - "app_localizations_en.dart"
Cohesion: 0.01
Nodes (329): accountNotFoundMessage, accountNotFoundTitle, addAnotherQuestionAction, appName, appTagline, authLegalBetween, authLegalPrefix, authLegalSuffix (+321 more)

### Community 3 - "widget_test.dart"
Cohesion: 0.03
Nodes (63): package:triviameet/app.dart, package:triviameet/core/di/injector.dart, package:triviameet/features/auth/domain/entities/app_user.dart, package:triviameet/features/auth/domain/entities/phone_verification_outcome.dart, package:triviameet/features/auth/domain/repositories/auth_repository.dart, package:triviameet/features/auth/presentation/bloc/auth_bloc.dart, package:triviameet/features/auth/presentation/bloc/auth_flow_bloc.dart, package:triviameet/features/auth/presentation/pages/auth_flow_page.dart (+55 more)

### Community 4 - "profile_page.dart"
Cohesion: 0.03
Nodes (57): ../../../auth/domain/entities/app_user.dart, ../../../auth/presentation/cubit/link_accounts_cubit.dart, ../../../auth/presentation/cubit/link_accounts_state.dart, ../bloc/profile_bloc.dart, ../bloc/profile_event.dart, ../bloc/profile_state.dart, accent, badgeText (+49 more)

### Community 5 - "browse_page.dart"
Cohesion: 0.07
Nodes (29): ../bloc/browse_bloc.dart, ../bloc/browse_event.dart, ../bloc/browse_state.dart, candidate_profile_preview_page.dart, _AgeFilterChip, _AgeFilterSheet, _AgeFilterSheetState, BrowsePage (+21 more)

### Community 6 - "location_picker_page.dart"
Cohesion: 0.06
Nodes (50): ../bloc/location_picker_bloc.dart, ../bloc/location_picker_event.dart, ../bloc/location_picker_state.dart, CameraPosition?, ../../domain/entities/picked_location.dart, ../../domain/repositories/location_repository.dart, GoogleMapController?, close (+42 more)

### Community 7 - "quizmeet_colors.dart"
Cohesion: 0.05
Nodes (45): @immutable, app_colors.dart, app_radii.dart, BuildContext, Gradient, _, AppRadii, AppSharpCorner (+37 more)

### Community 8 - "candidate_profile_preview_page.dart"
Cohesion: 0.05
Nodes (41): alreadyMatched, build, _buildMaybeBlurredPhoto, candidate, CandidateProfileBody, _CandidateProfileBodyState, CandidateProfilePreviewPage, _categories (+33 more)

### Community 9 - "../../core/di/injector.dart"
Cohesion: 0.05
Nodes (51): ../bloc/premium_bloc.dart, ../bloc/premium_event.dart, ../bloc/premium_state.dart, ../../core/di/injector.dart, data/repositories/location_repository_impl.dart, Duration?, setupLocationInjector, createState (+43 more)

### Community 10 - "profile_repository_impl.dart"
Cohesion: 0.06
Nodes (31): data/repositories/onboarding_repository_impl.dart, data/repositories/profile_repository_impl.dart, domain/repositories/profile_repository.dart, setupOnboardingInjector, _authService, deleteAccount, _drinkingFromName, fetchProfile (+23 more)

### Community 11 - "index.ts"
Cohesion: 0.04
Nodes (40): cleanupRemovedUserPhotos, db, deleteAccount, DeleteAccountResponse, getMatchedQuizReview, GetMatchedQuizReviewRequest, GetMatchedQuizReviewResponse, GRANTING_EVENT_TYPES (+32 more)

### Community 12 - "_"
Cohesion: 0.07
Nodes (29): core/router/fade_page_route.dart, core/router/go_router_refresh_stream.dart, features/auth/presentation/pages/auth_flow_page.dart, features/auth/presentation/pages/link_accounts_page.dart, features/browse/presentation/pages/browse_page.dart, features/chat/presentation/pages/chat_list_page.dart, features/chat/presentation/pages/chat_thread_page.dart, features/location/presentation/pages/location_picker_page.dart (+21 more)

### Community 13 - "report_modal.dart"
Cohesion: 0.06
Nodes (38): app_primary_button.dart, ../domain/moderation_types.dart, ../domain/repositories/moderation_repository.dart, ModerationRepositoryImpl, FeedbackType, ReportSource, ReportType, value (+30 more)

### Community 14 - "auth_repository_impl.dart"
Cohesion: 0.06
Nodes (32): _authService, authStateChanges, _authStateController, confirmPhoneSignIn, currentUser, discardHeldPhoneCredential, _emit, _hasEmittedOnce (+24 more)

### Community 15 - "notification_service.dart"
Cohesion: 0.06
Nodes (33): @pragma, FirebaseMessaging, FlutterLocalNotificationsPlugin, _appIsReady, attachRouter, _channel, _deviceDocument, dispose (+25 more)

### Community 16 - "my_quizzes_page.dart"
Cohesion: 0.09
Nodes (21): ../bloc/my_quizzes_bloc.dart, ../bloc/my_quizzes_event.dart, ../bloc/my_quizzes_state.dart, action, _categories, _CenteredMessage, createState, initState (+13 more)

### Community 17 - "List"
Cohesion: 0.05
Nodes (36): chat_message.dart, ChatMessagePage, hasMore, messages, props, displayName, latitude, longitude (+28 more)

### Community 18 - "profile.dart"
Cohesion: 0.08
Nodes (23): ../../domain/entities/profile.dart, ExtendedInfoDraft, birthday, copyWith, extendedInfo, gender, locationDisplayName, name (+15 more)

### Community 19 - "quiz_solve_page.dart"
Cohesion: 0.06
Nodes (31): ../bloc/quiz_solve_bloc.dart, ../bloc/quiz_solve_event.dart, ../bloc/quiz_solve_state.dart, ../../../chat/presentation/pages/chat_thread_page.dart, _allowPop, code, createState, enforceAttemptLimits (+23 more)

### Community 20 - "profile_repository.dart"
Cohesion: 0.10
Nodes (20): dart:io, ../entities/onboarding_draft.dart, ../entities/profile.dart, OnboardingRepositoryImpl, checkOnboardingComplete, OnboardingRepository, submitOnboarding, uploadPhoto (+12 more)

### Community 21 - "premium_repository.dart"
Cohesion: 0.18
Nodes (10): ../entities/premium_status.dart, ../entities/purchasable_plan.dart, fetchQuizCreditPlans, fetchRetryCreditPlans, fetchStatus, fetchSubscriptionPlans, purchase, restorePurchases (+2 more)

### Community 22 - "chat_thread_page.dart"
Cohesion: 0.03
Nodes (67): ../bloc/chat_thread_bloc.dart, ../bloc/chat_thread_event.dart, ../bloc/chat_thread_state.dart, ../bloc/pending_chat_message.dart, attemptId, build, _cancel, canSend (+59 more)

### Community 23 - "browse_candidate.dart"
Cohesion: 0.07
Nodes (28): double?, activeQuizId, age, categoryIds, commonCategoryCount, displayName, distanceKm, drinking (+20 more)

### Community 24 - "onboarding_draft.dart"
Cohesion: 0.07
Nodes (30): extended_info_options.dart, gender.dart, DrinkingStatus, RelationshipGoal, SmokingStatus, ZodiacSign, birthday, copyWith (+22 more)

### Community 25 - "injector.dart"
Cohesion: 0.07
Nodes (27): ../../features/auth/auth_injector.dart, ../../features/browse/browse_injector.dart, ../../features/chat/chat_injector.dart, ../../features/location/location_injector.dart, ../../features/my_quizzes/my_quizzes_injector.dart, ../../features/onboarding/onboarding_injector.dart, ../../features/premium/premium_injector.dart, ../../features/profile/profile_injector.dart (+19 more)

### Community 26 - "quiz_builder_bloc.dart"
Cohesion: 0.08
Nodes (51): _onAddAnotherQuestionRequested, _onLanguageChanged, _onPendingCategoryChosen, _onPendingSubcategoryChosen, _onPublishRequested, _onQuestionAdded, _onQuestionRemoved, _onQuestionUpdated (+43 more)

### Community 27 - "AuthService"
Cohesion: 0.06
Nodes (36): data/category_cache_service.dart, data/onboarding_tutorial_service.dart, data/repositories/browse_repository_impl.dart, data/repositories/premium_repository_impl.dart, data/repositories/quiz_builder_repository_impl.dart, data/repositories/quiz_solve_repository_impl.dart, ../../domain/entities/onboarding_tutorial_content.dart, ../../domain/repositories/premium_repository.dart (+28 more)

### Community 28 - "chat_repository_impl.dart"
Cohesion: 0.08
Nodes (24): ../chat_local_cache_service.dart, FirebaseDatabase, _authService, _bucketFor, _database, fetchQuizReview, fetchThreads, _firestore (+16 more)

### Community 29 - "chat_thread_summary.dart"
Cohesion: 0.07
Nodes (28): bool get, ../../../browse/domain/entities/browse_candidate.dart, chat_bucket.dart, BrowseCandidate, ChatBucket, attemptId, bucket, canSend (+20 more)

### Community 30 - "ProfileBloc"
Cohesion: 0.16
Nodes (27): ProfileBloc, ProfileBirthdayChanged, ProfileDeleteAccountRequested, ProfileEvent, ProfileExtendedInfoChanged, ProfileGenderChanged, ProfilePhotoPicked, ProfilePhotoRemoved (+19 more)

### Community 31 - "quiz_builder_repository_impl.dart"
Cohesion: 0.14
Nodes (13): ../category_cache_service.dart, ../../domain/entities/quiz_draft.dart, ../../domain/entities/seed_question_suggestion.dart, _authService, _categoryCache, fetchCategories, fetchSeedSuggestions, fetchSubcategories (+5 more)

### Community 32 - "profile_bloc_test.dart"
Cohesion: 0.09
Nodes (23): package:flutter_test/flutter_test.dart, package:triviameet/features/onboarding/domain/entities/gender.dart, package:triviameet/features/onboarding/domain/entities/onboarding_draft.dart, package:triviameet/features/onboarding/presentation/bloc/onboarding_state.dart, package:triviameet/features/profile/domain/entities/profile.dart, package:triviameet/features/profile/domain/repositories/profile_repository.dart, package:triviameet/features/profile/presentation/bloc/profile_bloc.dart, package:triviameet/features/profile/presentation/bloc/profile_event.dart (+15 more)

### Community 33 - "category_cache_service.dart"
Cohesion: 0.11
Nodes (17): _categories, _categoriesLoading, _categoriesSub, _categoryFromDoc, _firestore, _handleWatchError, _loadCategories, _loadSeedQuestionDocs (+9 more)

### Community 34 - "app.dart"
Cohesion: 0.09
Nodes (22): core/theme/app_theme.dart, features/auth/presentation/bloc/auth_event.dart, GoRouter?, _appGateCubit, _authBloc, build, createState, didChangeLocales (+14 more)

### Community 35 - "premium_repository_impl.dart"
Cohesion: 0.07
Nodes (29): _authService, fetchQuizCreditPlans, fetchRetryCreditPlans, fetchStatus, fetchSubscriptionPlans, _findPackage, _findPackageInAnyOffering, _firestore (+21 more)

### Community 36 - "zoomable_photo_viewer.dart"
Cohesion: 0.09
Nodes (22): app_loading_indicator.dart, build, createState, _currentIndex, dispose, _doubleTapDetails, _handleDoubleTap, initialIndex (+14 more)

### Community 37 - "../../../../shared/widgets/app_primary_button.dart"
Cohesion: 0.33
Nodes (7): _, build, content, OnboardingTutorialSheet, show, _TutorialSheetBody, ../../../../shared/widgets/app_primary_button.dart

### Community 38 - "my_quizzes_state.dart"
Cohesion: 0.18
Nodes (10): actionFailure, busyQuizId, canAddMore, copyWith, failure, isLoading, MyQuizzesState, props (+2 more)

### Community 39 - "BrowseBloc"
Cohesion: 0.22
Nodes (18): Bloc, BrowseBloc, BrowseAgeRangeChanged, BrowseDistanceRangeChanged, BrowseEvent, BrowseNextCandidateRequested, BrowseQuizLanguagesChanged, BrowseRefreshRequested (+10 more)

### Community 40 - "chat_repository.dart"
Cohesion: 0.11
Nodes (17): ../entities/chat_message.dart, ../entities/chat_message_page.dart, ../entities/chat_quote.dart, ../entities/chat_thread_detail.dart, ../entities/chat_thread_summary.dart, ../entities/quiz_review.dart, fetchQuizReview, fetchThreads (+9 more)

### Community 41 - "AuthFlowBloc"
Cohesion: 0.07
Nodes (55): auth_flow_event.dart, auth_flow_state.dart, ../../domain/entities/phone_verification_outcome.dart, AuthFlowBloc, _handlePhoneVerified, _isOrphanFailure, _onAccountCreationConfirmed, _onAccountCreationDeclined (+47 more)

### Community 42 - "AppDelegate"
Cohesion: 0.10
Nodes (15): Any, Bool, Flutter, FlutterAppDelegate, FlutterImplicitEngineBridge, FlutterImplicitEngineDelegate, FlutterSceneDelegate, GoogleMaps (+7 more)

### Community 43 - "onboarding_bloc.dart"
Cohesion: 0.12
Nodes (17): ../../domain/repositories/onboarding_repository.dart, _onBasicInfoChanged, _onExtendedInfoChanged, _onPhotoCleared, _onPhotoPicked, _onPhotosReordered, _onPreferencesChanged, _onStepBack (+9 more)

### Community 44 - "quiz_solve_bloc.dart"
Cohesion: 0.17
Nodes (11): dart:math, ../../domain/entities/submitted_answer.dart, _onAbandonRequested, _onNextRequested, _onOptionSelected, _onStarted, _random, _remoteConfigService (+3 more)

### Community 45 - "chat_thread_event.dart"
Cohesion: 0.15
Nodes (28): ../../domain/entities/chat_message_page.dart, ChatThreadBloc, attemptId, ChatThreadDetailReceived, ChatThreadEvent, ChatThreadMessagesReceived, ChatThreadOlderMessagesRequested, ChatThreadQuizReviewRequested (+20 more)

### Community 46 - "app_gate_cubit.dart"
Cohesion: 0.10
Nodes (19): features/auth/domain/entities/app_user.dart, features/location/domain/repositories/location_repository.dart, features/onboarding/domain/repositories/onboarding_repository.dart, features/quiz_builder/domain/repositories/quiz_builder_repository.dart, AppGateState, AppGateStatus, _authBloc, _authSubscription (+11 more)

### Community 47 - "quiz_draft.dart"
Cohesion: 0.09
Nodes (21): int get, categoryId, categorySelections, copyWith, correctOptionIndex, editingQuizId, hasMaximumQuestions, hasMinimumQuestions (+13 more)

### Community 48 - "interest_question_step.dart"
Cohesion: 0.05
Nodes (40): _applySuggestion, _canSave, categoriesById, controller, _correctIndex, createState, dispose, _DropdownOption (+32 more)

### Community 49 - "user_photo.dart"
Cohesion: 0.06
Nodes (33): ../../../core/utils/name_utils.dart, age, _ageFromBirthday, date, extendedInfo, mapUserDocToBrowseCandidate, name, now (+25 more)

### Community 50 - "dart:async"
Cohesion: 0.13
Nodes (15): ChangeNotifier, dart:async, ../../features/premium/domain/entities/premium_status.dart, dispose, GoRouterRefreshStream, _subscription, build, createState (+7 more)

### Community 51 - "browse_bloc.dart"
Cohesion: 0.18
Nodes (10): browse_event.dart, browse_state.dart, ../../domain/repositories/browse_repository.dart, _onAgeRangeChanged, _onDistanceRangeChanged, _onNextCandidate, _onQuizLanguagesChanged, _onRefresh (+2 more)

### Community 52 - "package.json"
Cohesion: 0.10
Nodes (19): firebase-admin, firebase-functions, dependencies, firebase-admin, firebase-functions, devDependencies, typescript, engines (+11 more)

### Community 53 - "onboarding_event.dart"
Cohesion: 0.10
Nodes (20): Gender, GenderFilter, birthday, drinking, file, fromIndex, fullName, gender (+12 more)

### Community 54 - "StatelessWidget"
Cohesion: 0.08
Nodes (24): ChatThreadPage, _Composer, _MessageBubble, _QuizReviewOption, _QuizReviewQuestionCard, _QuoteChip, _QuotePreviewBar, _EditableTextRow (+16 more)

### Community 55 - "quiz_builder_state.dart"
Cohesion: 0.10
Nodes (20): QuizDraft, actionFailure, canProceedFromInterestQuestion, categories, copyWith, draft, editingLocalId, isComplete (+12 more)

### Community 56 - "quiz_solve_state.dart"
Cohesion: 0.08
Nodes (24): attemptId, passed, props, questionCount, QuizAttemptResult, score, threshold, actionFailure (+16 more)

### Community 57 - "auth_service.dart"
Cohesion: 0.10
Nodes (19): applyDisplayNameIfMissing, authStateChanges, currentUser, deleteCurrentUser, _ensureGoogleSignInInitialized, _firebaseAuth, _generateNonce, getGoogleCredential (+11 more)

### Community 58 - "profile_bloc.dart"
Cohesion: 0.12
Nodes (15): close, _onBirthdayChanged, _onDeleteAccountRequested, _onExtendedInfoChanged, _onGenderChanged, _onPhotoPicked, _onPhotoRemoved, _onSignOutRequested (+7 more)

### Community 59 - "auth_repository.dart"
Cohesion: 0.11
Nodes (18): AppUser? get, ../entities/app_user.dart, ../entities/phone_verification_outcome.dart, authStateChanges, confirmPhoneSignIn, currentUser, discardHeldPhoneCredential, linkAppleToCurrentUser (+10 more)

### Community 60 - "chat_list_state.dart"
Cohesion: 0.18
Nodes (10): ../../domain/entities/chat_bucket.dart, copyWith, failure, firstTouch, firstTouchPending, incomingFirstTouch, isLoading, openChats (+2 more)

### Community 61 - "my_quiz_summary.dart"
Cohesion: 0.11
Nodes (17): categoryIds, createdAt, isActive, language, MyQuizSummary, props, questionCount, quizId (+9 more)

### Community 62 - "auth_bloc.dart"
Cohesion: 0.17
Nodes (16): auth_event.dart, auth_state.dart, AuthBloc, _authRepository, _authSubscription, close, _onSignOutRequested, _onStarted (+8 more)

### Community 63 - "chat_thread_state.dart"
Cohesion: 0.09
Nodes (22): ../../domain/entities/chat_message.dart, ../../domain/entities/chat_thread_detail.dart, ../../domain/entities/quiz_review.dart, actionFailure, ChatThreadState, copyWith, detail, hasMoreMessages (+14 more)

### Community 64 - "location_picker_state.dart"
Cohesion: 0.11
Nodes (17): ../../domain/entities/place_suggestion.dart, actionFailure, canConfirm, copyWith, displayName, isComplete, isResolvingLocation, isSaving (+9 more)

### Community 65 - "_"
Cohesion: 0.12
Nodes (18): _, AppColors, AppColorSet, bezel, bg, border, dark, error (+10 more)

### Community 66 - "link_accounts_page.dart"
Cohesion: 0.27
Nodes (10): Cubit, ../cubit/link_accounts_cubit.dart, ../cubit/link_accounts_state.dart, AppGateCubit, LinkAccountsCubit, build, LinkAccountsPage, _LinkAccountsView (+2 more)

### Community 67 - "../../../../shared/domain/quiz_language.dart"
Cohesion: 0.18
Nodes (10): ../entities/browse_candidate.dart, BrowseRepositoryImpl, BrowseRepository, fetchCandidates, fetchQuizLanguages, saveAgeRange, saveDistanceRange, saveQuizLanguages (+2 more)

### Community 68 - "app_bottom_nav_bar.dart"
Cohesion: 0.11
Nodes (17): activeColor, AppBottomNavBar, AppBottomNavItem, badgeCount, build, currentIndex, iconAsset, isPremium (+9 more)

### Community 69 - "quiz_builder_page.dart"
Cohesion: 0.10
Nodes (19): ../bloc/quiz_builder_bloc.dart, ../bloc/quiz_builder_event.dart, ../bloc/quiz_builder_state.dart, ../../domain/entities/category.dart, QuizBuilderState, createState, editingQuizId, initState (+11 more)

### Community 70 - "location_repository_impl.dart"
Cohesion: 0.12
Nodes (16): Client, _authService, _coordinatesLabel, _firestore, getCurrentDeviceLocation, hasSavedLocation, _httpClient, _placesApiKey (+8 more)

### Community 71 - "my_quizzes_repository_impl.dart"
Cohesion: 0.14
Nodes (13): ../../../browse/data/browse_candidate_mapper.dart, activateQuiz, _authService, deleteQuiz, dismissAttemptCandidate, fetchMyQuizzes, fetchQuizAttemptCandidates, _firestore (+5 more)

### Community 72 - "pending_chat_message.dart"
Cohesion: 0.18
Nodes (10): ../../domain/entities/chat_quote.dart, copyWith, createdAt, localId, PendingChatMessage, PendingMessageStatus, props, quote (+2 more)

### Community 73 - "remote_config_service.dart"
Cohesion: 0.15
Nodes (12): auth_service.dart, FirebaseFirestore, firestore_paths.dart, _authService, _cache, _doc, _firestore, getBool (+4 more)

### Community 75 - "Equatable"
Cohesion: 0.07
Nodes (28): app_user.dart, Equatable, AppUser, isNewUser, PhoneVerificationOutcome, props, user, categoryId (+20 more)

### Community 76 - "chat_thread_bloc.dart"
Cohesion: 0.10
Nodes (20): chat_thread_event.dart, chat_thread_state.dart, _attemptId, _authService, close, _compareMessages, _detailSubscription, _hasReceivedLiveMessages (+12 more)

### Community 77 - "location_repository.dart"
Cohesion: 0.17
Nodes (11): ../entities/picked_location.dart, ../entities/place_suggestion.dart, LocationRepositoryImpl, getCurrentDeviceLocation, hasSavedLocation, LocationRepository, resolvePlace, reverseGeocode (+3 more)

### Community 78 - "profile_event.dart"
Cohesion: 0.12
Nodes (15): File, birthday, drinking, file, gender, height, job, props (+7 more)

### Community 79 - "chat_message.dart"
Cohesion: 0.11
Nodes (16): chat_quote.dart, DateTime?, ChatMessage, createdAt, id, props, quote, senderId (+8 more)

### Community 81 - "root_shell_page.dart"
Cohesion: 0.15
Nodes (13): ../../../features/chat/domain/entities/chat_thread_summary.dart, ../../../features/chat/domain/repositories/chat_repository.dart, ../../features/premium/domain/repositories/premium_repository.dart, build, createState, _isPremiumStream, navigationShell, RootShellPage (+5 more)

### Community 82 - "compilerOptions"
Cohesion: 0.13
Nodes (14): compilerOptions, esModuleInterop, lib, module, outDir, resolveJsonModule, rootDir, skipLibCheck (+6 more)

### Community 83 - "_"
Cohesion: 0.14
Nodes (15): _, announcements, categories, chats, constants, databaseId, feedbacks, FirestorePaths (+7 more)

### Community 84 - "app_loading_indicator.dart"
Cohesion: 0.25
Nodes (7): AppLoadingIndicator, AppLoadingOverlay, build, child, isLoading, label, size

### Community 85 - "browse_bloc_test.dart"
Cohesion: 0.13
Nodes (14): package:triviameet/core/utils/result.dart, package:triviameet/features/browse/domain/entities/browse_candidate.dart, package:triviameet/features/browse/domain/repositories/browse_repository.dart, package:triviameet/features/browse/presentation/bloc/browse_bloc.dart, package:triviameet/features/browse/presentation/bloc/browse_event.dart, package:triviameet/shared/domain/quiz_language.dart, _candidate, candidateFetchCount (+6 more)

### Community 86 - "chat_local_cache_service.dart"
Cohesion: 0.09
Nodes (21): _candidateFromJson, _candidateToJson, _chatMessageFromJson, _chatMessageToJson, _chatQuoteFromJson, _chatQuoteToJson, _maxCachedMessages, _messagesKey (+13 more)

### Community 87 - "onboarding_repository_impl.dart"
Cohesion: 0.12
Nodes (16): ../../core/error/friendly_error.dart, _authService, checkOnboardingComplete, _firestore, _orNull, _providerId, _storageService, submitOnboarding (+8 more)

### Community 88 - "chat_list_bloc.dart"
Cohesion: 0.18
Nodes (15): chat_list_event.dart, chat_list_state.dart, ../../domain/entities/chat_thread_summary.dart, ../../domain/repositories/chat_repository.dart, ChatListBloc, _onRefresh, _onStarted, _repository (+7 more)

### Community 89 - "OnboardingBloc"
Cohesion: 0.14
Nodes (25): OnboardingBloc, OnboardingBasicInfoChanged, OnboardingEvent, OnboardingExtendedInfoChanged, OnboardingPhotoCleared, OnboardingPhotoPicked, OnboardingPhotosReordered, OnboardingPreferencesChanged (+17 more)

### Community 90 - "premium_state.dart"
Cohesion: 0.08
Nodes (22): ../../domain/entities/premium_status.dart, dailySolveCount, dailySolveResetAt, extraQuizCredits, extraRetryCredits, isBlockedFromSolving, isPremium, kFreeDailySolveLimit (+14 more)

### Community 91 - "phone_otp_service.dart"
Cohesion: 0.17
Nodes (11): FirebaseAuth, int?, autoCredential, buildCredential, _firebaseAuth, PhoneCodeSent, resendToken, sendCode (+3 more)

### Community 92 - "auth_flow_state.dart"
Cohesion: 0.14
Nodes (13): actionFailure, AuthFlowState, AuthFlowStep, canSendCode, canVerifyCode, copyWith, isComplete, isSubmitting (+5 more)

### Community 93 - "StatefulWidget"
Cohesion: 0.08
Nodes (25): AutomaticKeepAliveClientMixin, _KeepAlivePage, _KeepAlivePageState, _ThreadRow, _ThreadRowState, _ChatThreadView, _MyQuizzesView, BasicInfoStep (+17 more)

### Community 94 - "onboarding_state.dart"
Cohesion: 0.13
Nodes (14): ../../domain/entities/onboarding_draft.dart, OnboardingDraft, actionFailure, canProceedFromCurrentStep, copyWith, currentStep, draft, isComplete (+6 more)

### Community 96 - "purchases_service.dart"
Cohesion: 0.14
Nodes (13): _androidApiKey, _apiKey, configure, _configured, getOfferings, _iosApiKey, isUserCancelled, logIn (+5 more)

### Community 97 - "auth_injector.dart"
Cohesion: 0.20
Nodes (9): data/repositories/auth_repository_impl.dart, setupAuthInjector, FirebasePhoneOtpService, PhoneOtpService, presentation/bloc/auth_bloc.dart, presentation/bloc/auth_flow_bloc.dart, presentation/cubit/link_accounts_cubit.dart, ../../../../services/phone_otp_service.dart (+1 more)

### Community 98 - "splash_page.dart"
Cohesion: 0.18
Nodes (11): ../../../features/auth/presentation/bloc/auth_bloc.dart, ../../../features/auth/presentation/bloc/auth_state.dart, ../../../features/profile/domain/repositories/profile_repository.dart, build, createState, _precached, _precacheOwnPhotos, SplashPage (+3 more)

### Community 99 - "settings_cubit.dart"
Cohesion: 0.20
Nodes (9): locale, props, _service, setLocale, setThemeMode, themeMode, Locale?, services/settings_service.dart (+1 more)

### Community 100 - "quiz_builder_repository.dart"
Cohesion: 0.15
Nodes (12): ../entities/category.dart, ../entities/quiz_draft.dart, ../entities/seed_question_suggestion.dart, QuizBuilderRepositoryImpl, fetchCategories, fetchSeedSuggestions, fetchSubcategories, hasActiveQuiz (+4 more)

### Community 102 - "package:flutter_bloc/flutter_bloc.dart"
Cohesion: 0.07
Nodes (33): app_gate_cubit.dart, ../bloc/onboarding_bloc.dart, ../bloc/onboarding_event.dart, ../bloc/onboarding_state.dart, ../../domain/entities/extended_info_options.dart, ../../domain/entities/gender.dart, ../extended_info_labels.dart, ../../l10n/generated/app_localizations.dart (+25 more)

### Community 103 - "browse_state.dart"
Cohesion: 0.14
Nodes (13): ../../domain/entities/browse_candidate.dart, BrowseState, candidates, copyWith, currentCandidateIndex, failure, isLoading, maxAgeYears (+5 more)

### Community 105 - "app_legal_notice.dart"
Cohesion: 0.15
Nodes (13): AppLegalNotice, _AppLegalNoticeState, build, createState, dispose, initState, linksOnly, _openLegalPage (+5 more)

### Community 107 - "../../../core/utils/result.dart"
Cohesion: 0.09
Nodes (21): ../../../core/utils/result.dart, ../../domain/entities/quiz_attempt_result.dart, ../../domain/entities/quiz_question.dart, ../../domain/entities/quiz_to_solve.dart, ../entities/quiz_attempt_result.dart, ../entities/quiz_to_solve.dart, ../entities/submitted_answer.dart, FirebaseFunctions (+13 more)

### Community 108 - "../../core/error/failure.dart"
Cohesion: 0.10
Nodes (21): ../../core/error/failure.dart, ../../domain/entities/app_user.dart, _, authenticated, authenticating, AuthState, AuthStatus, failure (+13 more)

### Community 110 - "QuizSolveBloc"
Cohesion: 0.35
Nodes (13): QuizSolveBloc, QuizSolveAbandonRequested, QuizSolveEvent, QuizSolveNextRequested, QuizSolveOptionSelected, QuizSolveStarted, build, _confirmAbandon (+5 more)

### Community 112 - "main.dart"
Cohesion: 0.12
Nodes (17): app.dart, ../core/error/error_reporter.dart, firebase_options.dart, _, capture, ErrorReporter, android, DefaultFirebaseOptions (+9 more)

### Community 113 - "plan_option_card.dart"
Cohesion: 0.10
Nodes (19): ../../domain/entities/purchasable_plan.dart, badge, build, highlighted, onTap, plan, PlanOptionCard, subtitle (+11 more)

### Community 114 - "settings_service.dart"
Cohesion: 0.22
Nodes (8): _languageCodeKey, _prefs, readLocale, readThemeMode, SettingsService, _themeModeKey, writeLocale, writeThemeMode

### Community 116 - "quiz_attempts_page.dart"
Cohesion: 0.11
Nodes (17): ../bloc/quiz_attempts_bloc.dart, ../bloc/quiz_attempts_event.dart, ../bloc/quiz_attempts_state.dart, ../../../browse/presentation/pages/candidate_profile_preview_page.dart, dart:ui, action, actionable, _AttemptCard (+9 more)

### Community 118 - "link_accounts_cubit.dart"
Cohesion: 0.17
Nodes (11): ../../domain/repositories/auth_repository.dart, AuthRepositoryImpl, AuthRepository, linkApple, linkGoogle, _repository, unlinkApple, unlinkGoogle (+3 more)

### Community 120 - "String?"
Cohesion: 0.11
Nodes (16): AuthProviderType, displayName, email, linkedProviders, photoUrl, props, provider, uid (+8 more)

### Community 121 - "package:flutter/material.dart"
Cohesion: 0.06
Nodes (35): ../../core/theme/quizmeet_colors.dart, build, PaywallBenefitRow, text, badge, build, onTap, PlanTile (+27 more)

### Community 122 - "premium_app_bar.dart"
Cohesion: 0.22
Nodes (9): actions, bottom, build, isPremium, preferredSize, PremiumAppBar, title, PreferredSizeWidget (+1 more)

### Community 123 - "Photo Moderation — Admin Panel Integration Guide"
Cohesion: 0.22
Nodes (8): Admin panel implementation notes, Approval workflow, Discover behavior, Firestore schema, Legacy data migration, Mobile/backend write security, Photo Moderation — Admin Panel Integration Guide, Purpose

### Community 126 - "storage_service.dart"
Cohesion: 0.20
Nodes (9): dart:isolate, FirebaseStorage, _processImageInIsolate, _storage, uploadUserPhoto, package:firebase_storage/firebase_storage.dart, package:flutter_image_compress/flutter_image_compress.dart, package:flutter/services.dart (+1 more)

### Community 127 - "PremiumRepository"
Cohesion: 0.25
Nodes (8): iOS Launch Screen Assets customization instructions, PremiumRepositoryImpl, PremiumRepository, triviameet project manifest ("TriviaMeet - quiz-based matching, not swiping"), RevenueCat Entitlement "TriviaMeet Premium", RevenueCat Offering "premium" (Monthly/Six Month/Annual packages), RevenueCat Offering "quiz_credit" (quiz_credit_1/5/10 custom packages), RevenueCat Offering "retry_credit" (retry_credit_1/5/10 custom packages)

### Community 128 - "quiz_to_solve.dart"
Cohesion: 0.20
Nodes (9): props, questions, quizId, QuizToSolve, targetDisplayName, targetId, targetMainPhotoUrl, threshold (+1 more)

### Community 129 - "State"
Cohesion: 0.14
Nodes (28): _afterPurchaseFailure, _onPurchaseRequested, _onRestoreRequested, _onRetryCreditPurchaseRequested, _onStarted, PremiumBloc, _repository, plan (+20 more)

### Community 130 - "Failure"
Cohesion: 0.12
Nodes (19): ../../domain/entities/quiz_attempt_candidate.dart, BusinessRuleFailure, code, Failure, message, NetworkFailure, NotFoundFailure, PermissionFailure (+11 more)

### Community 131 - "quiz_solve_event.dart"
Cohesion: 0.25
Nodes (7): Completer, completion, displayIndex, isRetry, props, targetDisplayName, targetId

### Community 132 - "Onboarding Tutorial Firestore Spec"
Cohesion: 0.25
Nodes (7): Admin panel validation, App resolution and fallback behavior, Document schema, Example Admin SDK write, Field definitions, Firestore location, Onboarding Tutorial Firestore Spec

### Community 133 - "chat_injector.dart"
Cohesion: 0.20
Nodes (9): data/chat_local_cache_service.dart, data/repositories/chat_repository_impl.dart, setupChatInjector, ChatLocalCacheService, ChatRepositoryImpl, ChatRepository, presentation/bloc/chat_list_bloc.dart, presentation/bloc/chat_thread_bloc.dart (+1 more)

### Community 135 - "my_quizzes_bloc.dart"
Cohesion: 0.06
Nodes (52): ../../domain/repositories/my_quizzes_repository.dart, ../entities/my_quiz_summary.dart, ../entities/quiz_attempt_candidate.dart, FadePageRoute, _handleSolveQuizTap, MyQuizzesRepositoryImpl, activateQuiz, deleteQuiz (+44 more)

### Community 137 - "my_quizzes_injector.dart"
Cohesion: 0.12
Nodes (15): dart:convert, data/my_quizzes_local_cache_service.dart, data/repositories/my_quizzes_repository_impl.dart, ../../domain/entities/my_quiz_summary.dart, _fromJson, _key, MyQuizzesLocalCacheService, _prefs (+7 more)

### Community 138 - "AppLocalizations"
Cohesion: 0.40
Nodes (6): AppLocalizations, _AppLocalizationsDelegate, AppLocalizationsEn, of, AppLocalizationsTr, LocalizationsDelegate

### Community 139 - "RevenueCat (IAP backend/SDK service)"
Cohesion: 0.40
Nodes (6): assets/paywall/ asset bundle declaration, purchases_flutter dependency (RevenueCat Flutter SDK, ^9.6.0), App Store Connect (iOS subscriptions/IAP + review), Bundle ID / package name com.softrick.quizmeet, Google Play Console (Android subscriptions/IAP + review), RevenueCat (IAP backend/SDK service)

### Community 140 - "_"
Cohesion: 0.50
Nodes (5): error_reporter.dart, failure.dart, _, FriendlyError, from

### Community 142 - "TriviaMeet App Logo Icon"
Cohesion: 0.67
Nodes (4): TriviaMeet App Logo Icon, Orange Speech-Bubble Shape (#E8752E), Purple/Maroon Speech-Bubble Shape (#6E1F4A), QuizMeet / TriviaMeet Flutter App

### Community 143 - "iterable_x.dart"
Cohesion: 0.50
Nodes (3): Iterable, firstOrNull, IterableFirstOrNull

### Community 144 - "name_utils.dart"
Cohesion: 0.50
Nodes (3): firstNameOf, split, trimmed

### Community 146 - "_handleData"
Cohesion: 0.50
Nodes (4): _openChatList, _handleData, AppRoutePaths.home, AppRoutePaths.homeChat

### Community 147 - "../../core/theme/app_radii.dart"
Cohesion: 0.07
Nodes (27): BorderRadius?, ../../core/theme/app_radii.dart, EdgeInsetsGeometry, IconData?, build, icon, PaywallGradientIcon, AppAvatar (+19 more)

### Community 148 - "Push Notification Contract"
Cohesion: 0.50
Nodes (3): Admin announcements, Push Notification Contract, Report result

### Community 150 - "TriviaMeet Icon Mark"
Cohesion: 1.00
Nodes (3): TriviaMeet Icon Mark, TriviaMeet Logo Lockup, TriviaMeet Wordmark

### Community 151 - "l10n.yaml (Flutter gen-l10n localization config)"
Cohesion: 0.67
Nodes (3): AppLocalizations (generated output class from arb-dir lib/l10n), l10n.yaml (Flutter gen-l10n localization config), flutter_localizations SDK dependency + generate:true

### Community 158 - "chat_list_page.dart"
Cohesion: 0.12
Nodes (16): ../bloc/chat_list_bloc.dart, ../bloc/chat_list_event.dart, ../bloc/chat_list_state.dart, action, _CenteredMessage, ChatListPage, createState, _Section (+8 more)

### Community 187 - "browse_repository_impl.dart"
Cohesion: 0.13
Nodes (14): ../browse_candidate_mapper.dart, dart:developer, _authService, _candidatePoolLimit, fetchCandidates, fetchQuizLanguages, _firestore, _maxAttemptsPerPair (+6 more)

### Community 189 - "result.dart"
Cohesion: 0.24
Nodes (11): ../error/failure.dart, Err, failure, Ok, Result, value, ProfileRepositoryImpl, ProfileRepository (+3 more)

### Community 194 - "landing_step.dart"
Cohesion: 0.07
Nodes (28): ../bloc/auth_flow_bloc.dart, ../bloc/auth_flow_event.dart, ../bloc/auth_flow_state.dart, Color?, Future, AuthFlowPage, _messageFor, _AppVersionLabel (+20 more)

### Community 195 - "revenueCatWebhook"
Cohesion: 0.67
Nodes (4): firestore.rules (locks users/{uid} premium fields from client writes), revenueCatWebhook, users/{uid} premium fields: isPremium / extraQuizCredits / extraRetryCredits (client-write-locked), REVENUECAT_WEBHOOK_AUTH_HEADER (Cloud Functions secret for webhook auth)

## Knowledge Gaps
- **2746 isolated node(s):** `name`, `private`, `build`, `build:watch`, `serve` (+2741 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **31 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `AuthService` connect `AuthService` to `auth_injector.dart`, `premium_repository_impl.dart`, `chat_injector.dart`, `location_repository_impl.dart`, `my_quizzes_repository_impl.dart`, `../../core/di/injector.dart`, `my_quizzes_injector.dart`, `profile_repository_impl.dart`, `chat_thread_bloc.dart`, `auth_service.dart`, `auth_repository_impl.dart`, `remote_config_service.dart`, `chat_thread_page.dart`, `onboarding_repository_impl.dart`, `injector.dart`, `browse_repository_impl.dart`, `chat_repository_impl.dart`, `quiz_builder_repository_impl.dart`?**
  _High betweenness centrality (0.025) - this node is a cross-community bridge._
- **Why does `AppLocalizations` connect `AppLocalizations` to `app_localizations.dart`, `quiz_solve_page.dart`?**
  _High betweenness centrality (0.020) - this node is a cross-community bridge._
- **Why does `_` connect `_` to `premium_repository_impl.dart`, `package:go_router/go_router.dart`, `package:flutter_bloc/flutter_bloc.dart`?**
  _High betweenness centrality (0.016) - this node is a cross-community bridge._
- **What connects `name`, `private`, `build` to the rest of the system?**
  _2746 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `app_localizations.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.0058309037900874635 - nodes in this community are weakly interconnected._
- **Should `app_localizations_tr.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.006060606060606061 - nodes in this community are weakly interconnected._
- **Should `app_localizations_en.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.006060606060606061 - nodes in this community are weakly interconnected._