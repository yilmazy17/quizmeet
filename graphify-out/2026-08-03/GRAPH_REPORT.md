# Graph Report - quizmeet  (2026-08-03)

## Corpus Check
- 208 files · ~81,887 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 3402 nodes · 5157 edges · 161 communities (133 shown, 28 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS · INFERRED: 6 edges (avg confidence: 0.8)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `bdb77de5`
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
- location_picker_page.dart
- location_picker_bloc.dart
- ../../core/theme/app_radii.dart
- quizmeet_colors.dart
- report_modal.dart
- auth_repository_impl.dart
- List
- browse_candidate.dart
- index.ts
- ../../l10n/generated/app_localizations.dart
- injector.dart
- pending_chat_message.dart
- chat_repository_impl.dart
- retry_credits_paywall_page.dart
- quiz_solve_page.dart
- chat_thread_summary.dart
- _
- onboarding_repository_impl.dart
- onboarding_draft.dart
- add_question_page.dart
- chat_thread_page.dart
- profile_state.dart
- quiz_solve_state.dart
- ProfileBloc
- daily_limit_paywall_page.dart
- quiz_solve_repository_impl.dart
- premium_repository_impl.dart
- basic_info_step.dart
- AppDelegate
- browse_repository_impl.dart
- landing_step.dart
- package.json
- quiz_draft.dart
- Equatable
- auth_service.dart
- onboarding_event.dart
- State
- auth_bloc.dart
- app.dart
- ../../core/di/injector.dart
- premium_repository.dart
- location_picker_state.dart
- _
- app_user.dart
- quiz_builder_state.dart
- auth_repository.dart
- subscription_tier_picker.dart
- result.dart
- app_gate_cubit.dart
- category_cache_service.dart
- StatelessWidget
- browse_page.dart
- extended_info_step.dart
- location_repository_impl.dart
- String?
- onboarding_state.dart
- profile_event.dart
- compilerOptions
- PremiumRepository
- browse_candidate_mapper.dart
- premium_state.dart
- phone_otp_service.dart
- auth_flow_state.dart
- main.dart
- browse_state.dart
- AuthFlowBloc
- chat_thread_bloc.dart
- remote_config_service.dart
- quiz_builder_repository.dart
- profile_bloc.dart
- Bloc
- quiz_builder_repository_impl.dart
- _
- my_quizzes_state.dart
- location_repository.dart
- splash_page.dart
- dart:async
- ../../core/error/failure.dart
- chat_thread_state.dart
- quiz_builder_page.dart
- retry_paywall_page.dart
- plan_option_card.dart
- settings_service.dart
- bool get
- onboarding_page.dart
- storage_service.dart
- root_shell_page.dart
- OnboardingBloc
- package:flutter_bloc/flutter_bloc.dart
- purchases_service.dart
- package:flutter/foundation.dart
- app_card.dart
- package:flutter/material.dart
- quiz_to_solve.dart
- quiz_question.dart
- Failure
- settings_cubit.dart
- chat_list_bloc.dart
- auth_injector.dart
- photo_unlock_paywall_page.dart
- static const
- premium_bloc.dart
- AppLocalizations
- RevenueCat (IAP backend/SDK service)
- quizmeet_logo.dart
- chat_repository.dart
- _
- Iterable
- chat_injector.dart
- TriviaMeet App Logo Icon
- name_utils.dart
- MainActivity
- TriviaMeet Icon Mark
- l10n.yaml (Flutter gen-l10n localization config)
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
- AGENTS.md
- CLAUDE.md
- _handleData
- Push Notification Contract
- chat_thread_event.dart
- ../../../core/utils/result.dart

## God Nodes (most connected - your core abstractions)
1. `QuizBuilderBloc` - 39 edges
2. `AuthFlowBloc` - 36 edges
3. `OnboardingBloc` - 34 edges
4. `_` - 31 edges
5. `ProfileBloc` - 28 edges
6. `PremiumBloc` - 24 edges
7. `AuthService` - 24 edges
8. `_` - 22 edges
9. `Failure` - 21 edges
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

## Communities (161 total, 28 thin omitted)

### Community 0 - "app_localizations.dart"
Cohesion: 0.01
Nodes (303): app_localizations_en.dart, app_localizations_tr.dart, class, accountNotFoundMessage, accountNotFoundTitle, addQuestionAction, addQuestionPageTitle, appName (+295 more)

### Community 1 - "app_localizations_en.dart"
Cohesion: 0.01
Nodes (290): accountNotFoundMessage, accountNotFoundTitle, addQuestionAction, addQuestionPageTitle, appName, appTagline, authLegalBetween, authLegalPrefix (+282 more)

### Community 2 - "app_localizations_tr.dart"
Cohesion: 0.01
Nodes (290): app_localizations.dart, accountNotFoundMessage, accountNotFoundTitle, addQuestionAction, addQuestionPageTitle, appName, appTagline, authLegalBetween (+282 more)

### Community 3 - "widget_test.dart"
Cohesion: 0.03
Nodes (68): package:flutter_test/flutter_test.dart, package:triviameet/app.dart, package:triviameet/core/di/injector.dart, package:triviameet/core/utils/result.dart, package:triviameet/features/auth/domain/entities/app_user.dart, package:triviameet/features/auth/domain/entities/phone_verification_outcome.dart, package:triviameet/features/auth/domain/repositories/auth_repository.dart, package:triviameet/features/auth/presentation/bloc/auth_bloc.dart (+60 more)

### Community 4 - "QuizBuilderBloc"
Cohesion: 0.06
Nodes (63): FadePageRoute, _handleSolveQuizTap, _onCategoryFocused, _onCategoryRemoved, _onCategoryToggled, _onPublishRequested, _onQuestionAdded, _onQuestionRemoved (+55 more)

### Community 5 - "my_quizzes_page.dart"
Cohesion: 0.07
Nodes (42): ../bloc/my_quizzes_bloc.dart, ../bloc/my_quizzes_event.dart, ../bloc/my_quizzes_state.dart, ../../domain/repositories/my_quizzes_repository.dart, MyQuizzesBloc, _onActivateRequested, _onDeleteRequested, _onLoad (+34 more)

### Community 6 - "notification_service.dart"
Cohesion: 0.07
Nodes (27): @pragma, FirebaseMessaging, FlutterLocalNotificationsPlugin, _appIsReady, attachRouter, _channel, _deviceDocument, dispose (+19 more)

### Community 7 - "profile_page.dart"
Cohesion: 0.04
Nodes (57): ../../../auth/domain/entities/app_user.dart, ../../../auth/presentation/cubit/link_accounts_cubit.dart, ../../../auth/presentation/cubit/link_accounts_state.dart, ../bloc/profile_bloc.dart, ../bloc/profile_event.dart, ../bloc/profile_state.dart, accent, badgeText (+49 more)

### Community 8 - "QuizSolveBloc"
Cohesion: 0.23
Nodes (15): QuizSolveBloc, displayIndex, isRetry, props, QuizSolveEvent, QuizSolveNextRequested, QuizSolveOptionSelected, QuizSolveStarted (+7 more)

### Community 9 - "chat_list_page.dart"
Cohesion: 0.11
Nodes (18): AutomaticKeepAliveClientMixin, ../bloc/chat_list_bloc.dart, ../bloc/chat_list_event.dart, ../bloc/chat_list_state.dart, action, _CenteredMessage, ChatListPage, createState (+10 more)

### Community 10 - "candidate_profile_preview_page.dart"
Cohesion: 0.05
Nodes (40): alreadyMatched, build, _buildMaybeBlurredPhoto, candidate, CandidateProfileBody, _CandidateProfileBodyState, CandidateProfilePreviewPage, _categories (+32 more)

### Community 11 - "profile_repository_impl.dart"
Cohesion: 0.06
Nodes (34): ../entities/profile.dart, _authService, deleteAccount, _drinkingFromName, fetchProfile, _firestore, _functions, _genderFromName (+26 more)

### Community 12 - "location_picker_page.dart"
Cohesion: 0.12
Nodes (15): ../bloc/location_picker_bloc.dart, ../bloc/location_picker_event.dart, ../bloc/location_picker_state.dart, CameraPosition?, GoogleMapController?, _controller, createState, dispose (+7 more)

### Community 13 - "location_picker_bloc.dart"
Cohesion: 0.11
Nodes (32): ../../domain/entities/picked_location.dart, close, LocationPickerBloc, _onCameraIdle, _onConfirmRequested, _onCurrentLocationRequested, _onSearchChanged, _onSearchDebounceElapsed (+24 more)

### Community 14 - "../../core/theme/app_radii.dart"
Cohesion: 0.08
Nodes (23): ../../core/theme/app_radii.dart, IconData, build, icon, PaywallGradientIcon, AppChip, build, label (+15 more)

### Community 15 - "quizmeet_colors.dart"
Cohesion: 0.05
Nodes (44): @immutable, app_colors.dart, app_radii.dart, BuildContext, Gradient, _, AppRadii, AppSharpCorner (+36 more)

### Community 16 - "report_modal.dart"
Cohesion: 0.06
Nodes (37): app_primary_button.dart, ../domain/repositories/moderation_repository.dart, ModerationRepositoryImpl, FeedbackType, ReportSource, ReportType, value, ModerationRepository (+29 more)

### Community 17 - "auth_repository_impl.dart"
Cohesion: 0.06
Nodes (32): _authService, authStateChanges, _authStateController, confirmPhoneSignIn, currentUser, discardHeldPhoneCredential, _emit, _hasEmittedOnce (+24 more)

### Community 18 - "List"
Cohesion: 0.08
Nodes (25): displayName, latitude, longitude, PickedLocation, props, description, placeId, PlaceSuggestion (+17 more)

### Community 19 - "browse_candidate.dart"
Cohesion: 0.07
Nodes (28): double?, activeQuizId, age, categoryIds, commonCategoryCount, displayName, distanceKm, drinking (+20 more)

### Community 20 - "index.ts"
Cohesion: 0.06
Nodes (34): firestore.rules (locks users/{uid} premium fields from client writes), db, deleteAccount, DeleteAccountResponse, GRANTING_EVENT_TYPES, INVALID_TOKEN_CODES, notifyReportResolution, PushContent (+26 more)

### Community 21 - "../../l10n/generated/app_localizations.dart"
Cohesion: 0.12
Nodes (22): add_question_page.dart, ../bloc/quiz_builder_bloc.dart, ../bloc/quiz_builder_event.dart, ../bloc/quiz_builder_state.dart, core/router/fade_page_route.dart, ../../domain/entities/category.dart, ../../domain/entities/quiz_draft.dart, ../../l10n/generated/app_localizations.dart (+14 more)

### Community 22 - "injector.dart"
Cohesion: 0.07
Nodes (27): ../../features/auth/auth_injector.dart, ../../features/browse/browse_injector.dart, ../../features/chat/chat_injector.dart, ../../features/location/location_injector.dart, ../../features/my_quizzes/my_quizzes_injector.dart, ../../features/onboarding/onboarding_injector.dart, ../../features/premium/premium_injector.dart, ../../features/profile/profile_injector.dart (+19 more)

### Community 23 - "pending_chat_message.dart"
Cohesion: 0.08
Nodes (23): DateTime?, ChatMessage, createdAt, id, props, senderId, text, copyWith (+15 more)

### Community 24 - "chat_repository_impl.dart"
Cohesion: 0.12
Nodes (15): ../../../browse/data/browse_candidate_mapper.dart, FirebaseDatabase, _authService, _bucketFor, _database, fetchThreads, _firestore, _functions (+7 more)

### Community 25 - "retry_credits_paywall_page.dart"
Cohesion: 0.14
Nodes (16): ../bloc/premium_bloc.dart, ../bloc/premium_event.dart, createState, QuizCreditsPaywallPage, _QuizCreditsView, _selectedIndex, build, createState (+8 more)

### Community 26 - "quiz_solve_page.dart"
Cohesion: 0.07
Nodes (29): ../bloc/quiz_solve_bloc.dart, ../bloc/quiz_solve_event.dart, ../bloc/quiz_solve_state.dart, ../../../chat/presentation/pages/chat_thread_page.dart, code, createState, enforceAttemptLimits, _ErrorView (+21 more)

### Community 27 - "chat_thread_summary.dart"
Cohesion: 0.08
Nodes (22): ../../../browse/domain/entities/browse_candidate.dart, chat_bucket.dart, BrowseCandidate, ChatBucket, attemptId, bucket, canSend, ChatThreadDetail (+14 more)

### Community 28 - "_"
Cohesion: 0.07
Nodes (28): core/router/go_router_refresh_stream.dart, features/auth/presentation/pages/auth_flow_page.dart, features/auth/presentation/pages/link_accounts_page.dart, features/browse/presentation/pages/browse_page.dart, features/chat/presentation/pages/chat_list_page.dart, features/chat/presentation/pages/chat_thread_page.dart, features/location/presentation/pages/location_picker_page.dart, features/my_quizzes/presentation/pages/my_quizzes_page.dart (+20 more)

### Community 29 - "onboarding_repository_impl.dart"
Cohesion: 0.07
Nodes (28): dart:io, data/repositories/onboarding_repository_impl.dart, data/repositories/profile_repository_impl.dart, ../../domain/entities/onboarding_draft.dart, ../../domain/repositories/onboarding_repository.dart, domain/repositories/profile_repository.dart, ../entities/onboarding_draft.dart, _authService (+20 more)

### Community 30 - "onboarding_draft.dart"
Cohesion: 0.08
Nodes (25): extended_info_options.dart, gender.dart, DrinkingStatus, RelationshipGoal, SmokingStatus, ZodiacSign, birthday, copyWith (+17 more)

### Community 31 - "add_question_page.dart"
Cohesion: 0.08
Nodes (24): _applySuggestion, build, _canSave, categoryDisplayName, categorySelection, controller, _correctIndex, createState (+16 more)

### Community 32 - "chat_thread_page.dart"
Cohesion: 0.07
Nodes (26): ../bloc/chat_thread_bloc.dart, ../bloc/chat_thread_event.dart, ../bloc/chat_thread_state.dart, ../bloc/pending_chat_message.dart, ../../../browse/presentation/pages/candidate_profile_preview_page.dart, attemptId, build, canSend (+18 more)

### Community 33 - "profile_state.dart"
Cohesion: 0.15
Nodes (12): ../../domain/entities/profile.dart, actionFailure, copyWith, failure, isDeletingAccount, isLoading, isSigningOut, profile (+4 more)

### Community 34 - "quiz_solve_state.dart"
Cohesion: 0.08
Nodes (23): attemptId, passed, props, questionCount, QuizAttemptResult, score, threshold, actionFailure (+15 more)

### Community 35 - "ProfileBloc"
Cohesion: 0.19
Nodes (24): ProfileBloc, ProfileBirthdayChanged, ProfileDeleteAccountRequested, ProfileEvent, ProfileExtendedInfoChanged, ProfileGenderChanged, ProfilePhotoPicked, ProfilePhotoRemoved (+16 more)

### Community 36 - "daily_limit_paywall_page.dart"
Cohesion: 0.14
Nodes (13): Duration?, createState, DailyLimitPaywallPage, _DailyLimitView, dispose, _formatDuration, _openQuizCredits, _remaining (+5 more)

### Community 37 - "quiz_solve_repository_impl.dart"
Cohesion: 0.08
Nodes (27): dart:math, data/repositories/quiz_solve_repository_impl.dart, ../../domain/entities/quiz_attempt_result.dart, ../../domain/entities/quiz_question.dart, ../../domain/entities/quiz_to_solve.dart, ../../domain/entities/submitted_answer.dart, domain/repositories/quiz_solve_repository.dart, FirebaseFunctions (+19 more)

### Community 38 - "premium_repository_impl.dart"
Cohesion: 0.09
Nodes (22): _authService, fetchQuizCreditPlans, fetchRetryCreditPlans, fetchStatus, fetchSubscriptionPlans, _findPackage, _findPackageInAnyOffering, _firestore (+14 more)

### Community 39 - "basic_info_step.dart"
Cohesion: 0.17
Nodes (14): ../bloc/onboarding_bloc.dart, ../bloc/onboarding_event.dart, ../../domain/entities/gender.dart, OnboardingBasicInfoChanged, BasicInfoStep, _BasicInfoStepState, build, createState (+6 more)

### Community 40 - "AppDelegate"
Cohesion: 0.10
Nodes (15): Any, Bool, Flutter, FlutterAppDelegate, FlutterImplicitEngineBridge, FlutterImplicitEngineDelegate, FlutterSceneDelegate, GoogleMaps (+7 more)

### Community 41 - "browse_repository_impl.dart"
Cohesion: 0.10
Nodes (19): ../browse_candidate_mapper.dart, data/repositories/browse_repository_impl.dart, ../../domain/repositories/browse_repository.dart, setupBrowseInjector, _authService, BrowseRepositoryImpl, _candidatePoolLimit, fetchCandidates (+11 more)

### Community 42 - "landing_step.dart"
Cohesion: 0.12
Nodes (17): _AppVersionLabel, _AppVersionLabelState, createState, dispose, initState, _LegalNotice, _LegalNoticeState, _openLegalPage (+9 more)

### Community 43 - "package.json"
Cohesion: 0.10
Nodes (19): firebase-admin, firebase-functions, dependencies, firebase-admin, firebase-functions, devDependencies, typescript, engines (+11 more)

### Community 44 - "quiz_draft.dart"
Cohesion: 0.10
Nodes (19): int get, categoryId, categorySelections, copyWith, correctOptionIndex, editingQuizId, everyCategoryHasAtLeastOneQuestion, hasAllCategorySelected (+11 more)

### Community 45 - "Equatable"
Cohesion: 0.09
Nodes (21): Equatable, ExtendedInfoDraft, birthday, copyWith, extendedInfo, gender, locationDisplayName, name (+13 more)

### Community 46 - "auth_service.dart"
Cohesion: 0.10
Nodes (19): applyDisplayNameIfMissing, authStateChanges, currentUser, deleteCurrentUser, _ensureGoogleSignInInitialized, _firebaseAuth, _generateNonce, getGoogleCredential (+11 more)

### Community 47 - "onboarding_event.dart"
Cohesion: 0.10
Nodes (20): Gender, GenderFilter, birthday, drinking, file, fromIndex, fullName, gender (+12 more)

### Community 48 - "State"
Cohesion: 0.23
Nodes (18): PremiumBloc, plan, PremiumEvent, PremiumPurchaseRequested, PremiumRestoreRequested, PremiumRetryCreditPurchaseRequested, PremiumStarted, props (+10 more)

### Community 49 - "auth_bloc.dart"
Cohesion: 0.17
Nodes (16): auth_event.dart, auth_state.dart, AuthBloc, _authRepository, _authSubscription, close, _onSignOutRequested, _onStarted (+8 more)

### Community 50 - "app.dart"
Cohesion: 0.11
Nodes (19): core/theme/app_theme.dart, features/auth/presentation/bloc/auth_event.dart, features/quiz_builder/domain/repositories/quiz_builder_repository.dart, GoRouter?, _appGateCubit, _authBloc, build, createState (+11 more)

### Community 51 - "../../core/di/injector.dart"
Cohesion: 0.13
Nodes (16): ../../core/di/injector.dart, data/category_cache_service.dart, data/repositories/location_repository_impl.dart, data/repositories/my_quizzes_repository_impl.dart, data/repositories/quiz_builder_repository_impl.dart, ../../domain/repositories/location_repository.dart, domain/repositories/quiz_builder_repository.dart, setupLocationInjector (+8 more)

### Community 52 - "premium_repository.dart"
Cohesion: 0.18
Nodes (10): ../entities/premium_status.dart, ../entities/purchasable_plan.dart, fetchQuizCreditPlans, fetchRetryCreditPlans, fetchStatus, fetchSubscriptionPlans, purchase, restorePurchases (+2 more)

### Community 53 - "location_picker_state.dart"
Cohesion: 0.11
Nodes (17): ../../domain/entities/place_suggestion.dart, actionFailure, canConfirm, copyWith, displayName, isComplete, isResolvingLocation, isSaving (+9 more)

### Community 54 - "_"
Cohesion: 0.12
Nodes (18): _, AppColors, AppColorSet, bezel, bg, border, dark, error (+10 more)

### Community 55 - "app_user.dart"
Cohesion: 0.12
Nodes (14): app_user.dart, AppUser, AuthProviderType, displayName, email, linkedProviders, photoUrl, props (+6 more)

### Community 56 - "quiz_builder_state.dart"
Cohesion: 0.11
Nodes (18): actionFailure, canProceedFromCategoryList, canProceedFromCategorySelection, categories, copyWith, draft, focusedCategoryId, isComplete (+10 more)

### Community 57 - "auth_repository.dart"
Cohesion: 0.11
Nodes (18): AppUser? get, ../entities/app_user.dart, ../entities/phone_verification_outcome.dart, authStateChanges, confirmPhoneSignIn, currentUser, discardHeldPhoneCredential, linkAppleToCurrentUser (+10 more)

### Community 58 - "subscription_tier_picker.dart"
Cohesion: 0.20
Nodes (9): _badgeFor, build, onSelect, plans, selectedIndex, SubscriptionTierPicker, _titleFor, plan_tile.dart (+1 more)

### Community 59 - "result.dart"
Cohesion: 0.33
Nodes (8): ../error/failure.dart, Err, failure, Ok, Result, value, R, T

### Community 60 - "app_gate_cubit.dart"
Cohesion: 0.10
Nodes (20): features/auth/domain/entities/app_user.dart, features/location/domain/repositories/location_repository.dart, features/onboarding/domain/repositories/onboarding_repository.dart, AppGateCubit, AppGateState, AppGateStatus, _authBloc, _authSubscription (+12 more)

### Community 61 - "category_cache_service.dart"
Cohesion: 0.12
Nodes (16): Future, _categories, _categoriesLoading, _categoriesSub, _categoryFromDoc, _firestore, _loadCategories, _loadSeedQuestionDocs (+8 more)

### Community 62 - "StatelessWidget"
Cohesion: 0.08
Nodes (25): _EditableTextRow, _PremiumRow, ProfilePage, _ReadOnlyTextRow, _SectionLabel, activeColor, AppBottomNavBar, AppBottomNavItem (+17 more)

### Community 63 - "browse_page.dart"
Cohesion: 0.06
Nodes (51): ../bloc/browse_bloc.dart, ../bloc/browse_event.dart, ../bloc/browse_state.dart, browse_event.dart, browse_state.dart, candidate_profile_preview_page.dart, BrowseBloc, _onAgeRangeChanged (+43 more)

### Community 64 - "extended_info_step.dart"
Cohesion: 0.12
Nodes (16): ../../domain/entities/extended_info_options.dart, ../extended_info_labels.dart, relationshipGoalLabel, smokingLabel, zodiacSignLabel, build, createState, dispose (+8 more)

### Community 65 - "location_repository_impl.dart"
Cohesion: 0.12
Nodes (16): Client, dart:convert, _authService, _coordinatesLabel, _firestore, getCurrentDeviceLocation, hasSavedLocation, _httpClient (+8 more)

### Community 66 - "String?"
Cohesion: 0.13
Nodes (14): AppAvatar, build, child, label, size, AppLoadingIndicator, AppLoadingOverlay, build (+6 more)

### Community 67 - "onboarding_state.dart"
Cohesion: 0.14
Nodes (13): OnboardingDraft, actionFailure, canProceedFromCurrentStep, copyWith, currentStep, draft, isComplete, isLastStep (+5 more)

### Community 68 - "profile_event.dart"
Cohesion: 0.13
Nodes (14): File, birthday, drinking, file, gender, height, job, props (+6 more)

### Community 69 - "compilerOptions"
Cohesion: 0.13
Nodes (14): compilerOptions, esModuleInterop, lib, module, outDir, resolveJsonModule, rootDir, skipLibCheck (+6 more)

### Community 70 - "PremiumRepository"
Cohesion: 0.25
Nodes (8): iOS Launch Screen Assets customization instructions, PremiumRepositoryImpl, PremiumRepository, triviameet project manifest ("TriviaMeet - quiz-based matching, not swiping"), RevenueCat Entitlement "TriviaMeet Premium", RevenueCat Offering "premium" (Monthly/Six Month/Annual packages), RevenueCat Offering "quiz_credit" (quiz_credit_1/5/10 custom packages), RevenueCat Offering "retry_credit" (retry_credit_1/5/10 custom packages)

### Community 71 - "browse_candidate_mapper.dart"
Cohesion: 0.14
Nodes (13): ../../../core/utils/name_utils.dart, age, _ageFromBirthday, date, extendedInfo, mapUserDocToBrowseCandidate, name, now (+5 more)

### Community 72 - "premium_state.dart"
Cohesion: 0.14
Nodes (13): ../../domain/entities/premium_status.dart, actionFailure, copyWith, failure, isComplete, isLoading, isPurchasing, PremiumState (+5 more)

### Community 73 - "phone_otp_service.dart"
Cohesion: 0.15
Nodes (13): FirebaseAuth, int?, autoCredential, buildCredential, _firebaseAuth, FirebasePhoneOtpService, PhoneCodeSent, PhoneOtpService (+5 more)

### Community 74 - "auth_flow_state.dart"
Cohesion: 0.14
Nodes (13): actionFailure, AuthFlowState, AuthFlowStep, canSendCode, canVerifyCode, copyWith, isComplete, isSubmitting (+5 more)

### Community 75 - "main.dart"
Cohesion: 0.15
Nodes (12): app.dart, dart:ui, data/repositories/premium_repository_impl.dart, firebase_options.dart, setupPremiumInjector, main, NotificationService, PurchasesService (+4 more)

### Community 76 - "browse_state.dart"
Cohesion: 0.15
Nodes (12): ../../domain/entities/browse_candidate.dart, BrowseState, candidates, copyWith, currentCandidateIndex, failure, isLoading, maxAgeYears (+4 more)

### Community 77 - "AuthFlowBloc"
Cohesion: 0.09
Nodes (46): auth_flow_event.dart, auth_flow_state.dart, ../../domain/entities/phone_verification_outcome.dart, AuthFlowBloc, _handlePhoneVerified, _isOrphanFailure, _onAccountCreationConfirmed, _onAccountCreationDeclined (+38 more)

### Community 78 - "chat_thread_bloc.dart"
Cohesion: 0.14
Nodes (13): chat_thread_event.dart, chat_thread_state.dart, _attemptId, _authService, close, _detailSubscription, _messagesSubscription, _onDetailReceived (+5 more)

### Community 79 - "remote_config_service.dart"
Cohesion: 0.17
Nodes (11): auth_service.dart, ../core/error/error_reporter.dart, firestore_paths.dart, _authService, _cache, _doc, _firestore, getBool (+3 more)

### Community 80 - "quiz_builder_repository.dart"
Cohesion: 0.15
Nodes (12): ../entities/category.dart, ../entities/quiz_draft.dart, ../entities/seed_question_suggestion.dart, QuizBuilderRepositoryImpl, fetchCategories, fetchSeedSuggestions, fetchSubcategories, hasActiveQuiz (+4 more)

### Community 81 - "profile_bloc.dart"
Cohesion: 0.15
Nodes (12): _onBirthdayChanged, _onDeleteAccountRequested, _onExtendedInfoChanged, _onGenderChanged, _onPhotoPicked, _onPhotoRemoved, _onSignOutRequested, _onStarted (+4 more)

### Community 82 - "Bloc"
Cohesion: 0.39
Nodes (8): Bloc, ChatListBloc, ChatListEvent, ChatListRefreshRequested, ChatListStarted, props, build, _ChatListView

### Community 83 - "quiz_builder_repository_impl.dart"
Cohesion: 0.08
Nodes (26): ../category_cache_service.dart, ../../core/error/friendly_error.dart, ../../domain/entities/seed_question_suggestion.dart, ../domain/moderation_types.dart, FirebaseFirestore, activateQuiz, _authService, deleteQuiz (+18 more)

### Community 84 - "_"
Cohesion: 0.14
Nodes (15): _, announcements, categories, chats, constants, databaseId, feedbacks, FirestorePaths (+7 more)

### Community 85 - "my_quizzes_state.dart"
Cohesion: 0.17
Nodes (11): ../../domain/entities/my_quiz_summary.dart, actionFailure, busyQuizId, canAddMore, copyWith, failure, isLoading, MyQuizzesState (+3 more)

### Community 86 - "location_repository.dart"
Cohesion: 0.17
Nodes (11): ../entities/picked_location.dart, ../entities/place_suggestion.dart, LocationRepositoryImpl, getCurrentDeviceLocation, hasSavedLocation, LocationRepository, resolvePlace, reverseGeocode (+3 more)

### Community 87 - "splash_page.dart"
Cohesion: 0.18
Nodes (11): ../../../features/auth/presentation/bloc/auth_bloc.dart, ../../../features/auth/presentation/bloc/auth_state.dart, ../../../features/profile/domain/repositories/profile_repository.dart, build, createState, _precached, _precacheOwnPhotos, SplashPage (+3 more)

### Community 88 - "dart:async"
Cohesion: 0.12
Nodes (16): ChangeNotifier, dart:async, ../../features/premium/domain/entities/premium_status.dart, dispose, GoRouterRefreshStream, _subscription, build, createState (+8 more)

### Community 89 - "../../core/error/failure.dart"
Cohesion: 0.10
Nodes (20): ../../core/error/failure.dart, ../../domain/entities/app_user.dart, _, authenticated, authenticating, AuthState, AuthStatus, failure (+12 more)

### Community 90 - "chat_thread_state.dart"
Cohesion: 0.14
Nodes (13): actionFailure, ChatThreadState, copyWith, detail, isLoadingDetail, isSending, isUnmatched, isUnmatching (+5 more)

### Community 91 - "quiz_builder_page.dart"
Cohesion: 0.18
Nodes (10): QuizBuilderState, editingQuizId, onPublished, QuizBuilderPage, state, _subtitleFor, _titleFor, ../widgets/category_list_step.dart (+2 more)

### Community 92 - "retry_paywall_page.dart"
Cohesion: 0.14
Nodes (13): createState, _openRetryCredits, questionCount, RetryPaywallPage, _RetryPaywallView, score, _selectedIndex, targetDisplayName (+5 more)

### Community 93 - "plan_option_card.dart"
Cohesion: 0.11
Nodes (16): ../../domain/entities/purchasable_plan.dart, badge, build, highlighted, onTap, plan, PlanOptionCard, subtitle (+8 more)

### Community 94 - "settings_service.dart"
Cohesion: 0.18
Nodes (10): _languageCodeKey, _prefs, readLocale, readThemeMode, SettingsService, _themeModeKey, writeLocale, writeThemeMode (+2 more)

### Community 95 - "bool get"
Cohesion: 0.18
Nodes (10): bool get, dailySolveCount, dailySolveResetAt, extraQuizCredits, extraRetryCredits, isBlockedFromSolving, isPremium, kFreeDailySolveLimit (+2 more)

### Community 96 - "onboarding_page.dart"
Cohesion: 0.20
Nodes (9): app_gate_cubit.dart, ../bloc/onboarding_state.dart, OnboardingPage, _titleFor, ../../../../shared/widgets/step_progress_bar.dart, ../widgets/basic_info_step.dart, ../widgets/extended_info_step.dart, ../widgets/photos_step.dart (+1 more)

### Community 97 - "storage_service.dart"
Cohesion: 0.20
Nodes (9): dart:isolate, FirebaseStorage, _processImageInIsolate, _storage, uploadUserPhoto, package:firebase_storage/firebase_storage.dart, package:flutter_image_compress/flutter_image_compress.dart, package:flutter/services.dart (+1 more)

### Community 98 - "root_shell_page.dart"
Cohesion: 0.15
Nodes (13): ../../../features/chat/domain/entities/chat_thread_summary.dart, ../../../features/chat/domain/repositories/chat_repository.dart, ../../features/premium/domain/repositories/premium_repository.dart, build, createState, _isPremiumStream, navigationShell, RootShellPage (+5 more)

### Community 99 - "OnboardingBloc"
Cohesion: 0.10
Nodes (35): _onBasicInfoChanged, OnboardingBloc, _onExtendedInfoChanged, _onPhotoCleared, _onPhotoPicked, _onPhotosReordered, _onPreferencesChanged, _onStepBack (+27 more)

### Community 100 - "package:flutter_bloc/flutter_bloc.dart"
Cohesion: 0.07
Nodes (33): ../bloc/auth_flow_bloc.dart, ../bloc/auth_flow_event.dart, ../bloc/auth_flow_state.dart, Color, ../cubit/link_accounts_cubit.dart, ../cubit/link_accounts_state.dart, AuthFlowPage, _messageFor (+25 more)

### Community 101 - "purchases_service.dart"
Cohesion: 0.14
Nodes (13): _androidApiKey, _apiKey, configure, _configured, getOfferings, _iosApiKey, isUserCancelled, logIn (+5 more)

### Community 102 - "package:flutter/foundation.dart"
Cohesion: 0.22
Nodes (9): _, capture, ErrorReporter, android, DefaultFirebaseOptions, ios, package:firebase_core/firebase_core.dart, package:flutter/foundation.dart (+1 more)

### Community 103 - "app_card.dart"
Cohesion: 0.22
Nodes (8): BorderRadius?, EdgeInsetsGeometry, AppCard, borderRadius, build, child, onTap, padding

### Community 104 - "package:flutter/material.dart"
Cohesion: 0.12
Nodes (15): ../../core/theme/quizmeet_colors.dart, build, PaywallBenefitRow, text, actions, build, isPremium, preferredSize (+7 more)

### Community 105 - "quiz_to_solve.dart"
Cohesion: 0.20
Nodes (9): props, questions, quizId, QuizToSolve, targetDisplayName, targetId, targetMainPhotoUrl, threshold (+1 more)

### Community 106 - "quiz_question.dart"
Cohesion: 0.25
Nodes (7): categoryId, id, options, props, questionText, QuizQuestion, subcategoryId

### Community 107 - "Failure"
Cohesion: 0.11
Nodes (20): ../../domain/entities/chat_bucket.dart, BusinessRuleFailure, code, Failure, message, NetworkFailure, NotFoundFailure, PermissionFailure (+12 more)

### Community 108 - "settings_cubit.dart"
Cohesion: 0.11
Nodes (18): Cubit, LinkAccountsCubit, LinkAccountsState, build, _AccountConnectionsSection, _LanguageChips, _ThemeModeChips, locale (+10 more)

### Community 109 - "chat_list_bloc.dart"
Cohesion: 0.29
Nodes (6): chat_list_event.dart, chat_list_state.dart, ../../domain/entities/chat_thread_summary.dart, _onRefresh, _onStarted, _repository

### Community 110 - "auth_injector.dart"
Cohesion: 0.11
Nodes (17): data/repositories/auth_repository_impl.dart, ../../domain/repositories/auth_repository.dart, setupAuthInjector, AuthRepositoryImpl, AuthRepository, linkApple, linkGoogle, _repository (+9 more)

### Community 111 - "photo_unlock_paywall_page.dart"
Cohesion: 0.22
Nodes (8): ../bloc/premium_state.dart, candidateDisplayName, createState, PhotoUnlockPaywallPage, _PhotoUnlockView, _selectedIndex, ../widgets/paywall_benefit_row.dart, ../widgets/subscription_tier_picker.dart

### Community 112 - "static const"
Cohesion: 0.33
Nodes (7): _, CloudFunctionsService, instance, region, package:cloud_functions/cloud_functions.dart, static const, static FirebaseFunctions get

### Community 113 - "premium_bloc.dart"
Cohesion: 0.20
Nodes (9): ../../domain/repositories/premium_repository.dart, _afterPurchaseFailure, _onPurchaseRequested, _onRestoreRequested, _onRetryCreditPurchaseRequested, _onStarted, _repository, premium_event.dart (+1 more)

### Community 114 - "AppLocalizations"
Cohesion: 0.40
Nodes (6): AppLocalizations, _AppLocalizationsDelegate, AppLocalizationsEn, of, AppLocalizationsTr, LocalizationsDelegate

### Community 115 - "RevenueCat (IAP backend/SDK service)"
Cohesion: 0.40
Nodes (6): assets/paywall/ asset bundle declaration, purchases_flutter dependency (RevenueCat Flutter SDK, ^9.6.0), App Store Connect (iOS subscriptions/IAP + review), Bundle ID / package name com.softrick.quizmeet, Google Play Console (Android subscriptions/IAP + review), RevenueCat (IAP backend/SDK service)

### Community 116 - "quizmeet_logo.dart"
Cohesion: 0.50
Nodes (3): build, markSize, QuizmeetLogo

### Community 117 - "chat_repository.dart"
Cohesion: 0.18
Nodes (10): ../entities/chat_message.dart, ../entities/chat_thread_detail.dart, ../entities/chat_thread_summary.dart, fetchThreads, markThreadRead, sendMessage, unmatch, watchMessages (+2 more)

### Community 118 - "_"
Cohesion: 0.50
Nodes (5): error_reporter.dart, failure.dart, _, FriendlyError, from

### Community 119 - "Iterable"
Cohesion: 0.40
Nodes (4): Iterable, firstOrNull, IterableFirstOrNull, _FirstOrNullSafe

### Community 120 - "chat_injector.dart"
Cohesion: 0.25
Nodes (7): data/repositories/chat_repository_impl.dart, ../../domain/repositories/chat_repository.dart, setupChatInjector, ChatRepositoryImpl, ChatRepository, presentation/bloc/chat_list_bloc.dart, presentation/bloc/chat_thread_bloc.dart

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

### Community 160 - "_handleData"
Cohesion: 0.50
Nodes (4): _openChatList, _handleData, AppRoutePaths.home, AppRoutePaths.homeChat

### Community 161 - "Push Notification Contract"
Cohesion: 0.50
Nodes (3): Admin announcements, Push Notification Contract, Report result

### Community 168 - "chat_thread_event.dart"
Cohesion: 0.17
Nodes (19): Completer, ../../domain/entities/chat_message.dart, ../../domain/entities/chat_thread_detail.dart, ChatThreadBloc, attemptId, ChatThreadDetailReceived, ChatThreadEvent, ChatThreadMessagesReceived (+11 more)

### Community 171 - "../../../core/utils/result.dart"
Cohesion: 0.09
Nodes (19): ../../../core/utils/result.dart, ../entities/browse_candidate.dart, ../entities/my_quiz_summary.dart, ../entities/quiz_attempt_result.dart, ../entities/quiz_to_solve.dart, ../entities/submitted_answer.dart, fetchCandidates, saveAgeRange (+11 more)

## Knowledge Gaps
- **2298 isolated node(s):** `name`, `private`, `build`, `build:watch`, `serve` (+2293 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **28 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `AppLocalizations` connect `AppLocalizations` to `app_localizations.dart`, `quiz_solve_page.dart`?**
  _High betweenness centrality (0.060) - this node is a cross-community bridge._
- **Why does `AppLocalizationsEn` connect `AppLocalizations` to `app_localizations_en.dart`?**
  _High betweenness centrality (0.027) - this node is a cross-community bridge._
- **Why does `AppLocalizationsTr` connect `AppLocalizations` to `app_localizations_tr.dart`?**
  _High betweenness centrality (0.026) - this node is a cross-community bridge._
- **What connects `name`, `private`, `build` to the rest of the system?**
  _2298 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `app_localizations.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.006578947368421052 - nodes in this community are weakly interconnected._
- **Should `app_localizations_en.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.006872852233676976 - nodes in this community are weakly interconnected._
- **Should `app_localizations_tr.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.006872852233676976 - nodes in this community are weakly interconnected._