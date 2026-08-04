# Graph Report - quizmeet  (2026-08-04)

## Corpus Check
- 214 files · ~88,686 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 3549 nodes · 5393 edges · 174 communities (146 shown, 28 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS · INFERRED: 6 edges (avg confidence: 0.8)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `9d123880`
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
- chat_list_bloc.dart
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
- retry_credits_paywall_page.dart
- quiz_solve_page.dart
- chat_thread_summary.dart
- _
- daily_limit_paywall_page.dart
- onboarding_draft.dart
- add_question_page.dart
- chat_thread_page.dart
- profile.dart
- quiz_solve_state.dart
- ProfileBloc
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
- premium_bloc.dart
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
- quiz_builder_bloc.dart
- app_gate_cubit.dart
- category_cache_service.dart
- app_bottom_nav_bar.dart
- browse_page.dart
- ../../l10n/generated/app_localizations.dart
- location_repository_impl.dart
- premium_repository.dart
- onboarding_state.dart
- profile_event.dart
- compilerOptions
- auth_injector.dart
- browse_candidate_mapper.dart
- premium_state.dart
- phone_otp_service.dart
- auth_flow_state.dart
- onboarding_tutorial_service.dart
- browse_state.dart
- AuthFlowBloc
- chat_thread_bloc.dart
- app_card.dart
- quiz_builder_repository.dart
- package:flutter/material.dart
- Bloc
- quiz_builder_repository_impl.dart
- _
- my_quizzes_state.dart
- location_repository.dart
- splash_page.dart
- dart:async
- _
- chat_thread_state.dart
- quiz_builder_page.dart
- State
- plan_tile.dart
- link_accounts_page.dart
- StatelessWidget
- phone_entry_step.dart
- result.dart
- root_shell_page.dart
- onboarding_bloc.dart
- otp_entry_step.dart
- package:flutter/foundation.dart
- remote_config_service.dart
- ../../core/theme/app_radii.dart
- ../../core/di/injector.dart
- quiz_to_solve.dart
- onboarding_page.dart
- ../../core/error/failure.dart
- app_avatar.dart
- QuizBuilderThresholdChanged
- AuthRepository
- FadePageRoute
- purchases_service.dart
- photo_unlock_paywall_page.dart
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
- ../../core/theme/quizmeet_colors.dart
- Failure
- plan_option_card.dart
- premium_app_bar.dart
- PremiumRepository
- photos_step.dart
- chat_thread_event.dart
- Onboarding Tutorial Firestore Spec
- purchasable_plan.dart
- app_secondary_button.dart
- ../../../../shared/widgets/app_primary_button.dart
- VoidCallback?

## God Nodes (most connected - your core abstractions)
1. `QuizBuilderBloc` - 40 edges
2. `AuthFlowBloc` - 36 edges
3. `OnboardingBloc` - 34 edges
4. `_` - 31 edges
5. `ProfileBloc` - 28 edges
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
- `ThresholdReviewStep onboarding copy (2 draft variants: original + Gemini)` --references--> `ThresholdReviewStep`  [EXTRACTED]
  StepNotes.txt → lib/features/quiz_builder/presentation/widgets/threshold_review_step.dart

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Quiz Builder Step-by-Step Wizard Flow (category select -> category list -> add question -> threshold review)** — lib_features_quiz_builder_presentation_widgets_category_selection_step_categoryselectionstep, lib_features_quiz_builder_presentation_widgets_category_list_step_categoryliststep, lib_features_quiz_builder_presentation_pages_add_question_page_addquestionpage, lib_features_quiz_builder_presentation_widgets_threshold_review_step_thresholdreviewstep [EXTRACTED 1.00]
- **Premium Fields Server-Only Write Lock Pattern (firestore.rules blocks client writes; revenueCatWebhook is sole writer, gated by shared secret)** — firestore_rules, functions_src_index_revenuecatwebhook, revenuecat_setup_premium_fields, revenuecat_setup_webhook_auth_header_secret, revenuecat_setup_entitlement_triviameet_premium [EXTRACTED 1.00]
- **RevenueCat Monetization Structure (1 entitlement + 3 offerings consumed by PremiumRepositoryImpl)** — revenuecat_setup_offering_premium, revenuecat_setup_offering_quiz_credit, revenuecat_setup_offering_retry_credit, revenuecat_setup_entitlement_triviameet_premium, lib_features_premium_data_repositories_premium_repository_impl_premiumrepositoryimpl [EXTRACTED 1.00]

## Communities (174 total, 28 thin omitted)

### Community 0 - "app_localizations.dart"
Cohesion: 0.01
Nodes (314): app_localizations_en.dart, app_localizations_tr.dart, class, accountNotFoundMessage, accountNotFoundTitle, addQuestionAction, addQuestionPageTitle, appName (+306 more)

### Community 1 - "app_localizations_en.dart"
Cohesion: 0.01
Nodes (301): accountNotFoundMessage, accountNotFoundTitle, addQuestionAction, addQuestionPageTitle, appName, appTagline, authLegalBetween, authLegalPrefix (+293 more)

### Community 2 - "app_localizations_tr.dart"
Cohesion: 0.01
Nodes (301): app_localizations.dart, accountNotFoundMessage, accountNotFoundTitle, addQuestionAction, addQuestionPageTitle, appName, appTagline, authLegalBetween (+293 more)

### Community 3 - "widget_test.dart"
Cohesion: 0.03
Nodes (69): package:flutter_test/flutter_test.dart, package:triviameet/app.dart, package:triviameet/core/di/injector.dart, package:triviameet/core/utils/result.dart, package:triviameet/features/auth/domain/entities/app_user.dart, package:triviameet/features/auth/domain/entities/phone_verification_outcome.dart, package:triviameet/features/auth/domain/repositories/auth_repository.dart, package:triviameet/features/auth/presentation/bloc/auth_bloc.dart (+61 more)

### Community 4 - "QuizBuilderBloc"
Cohesion: 0.16
Nodes (29): QuizBuilderBloc, categoryId, editingQuizId, language, localId, props, question, QuizBuilderCategoryFocused (+21 more)

### Community 5 - "my_quizzes_page.dart"
Cohesion: 0.07
Nodes (41): ../bloc/my_quizzes_bloc.dart, ../bloc/my_quizzes_event.dart, ../bloc/my_quizzes_state.dart, ../../domain/repositories/my_quizzes_repository.dart, MyQuizzesBloc, _onActivateRequested, _onDeleteRequested, _onLoad (+33 more)

### Community 6 - "notification_service.dart"
Cohesion: 0.06
Nodes (33): @pragma, FirebaseMessaging, FlutterLocalNotificationsPlugin, _appIsReady, attachRouter, _channel, _deviceDocument, dispose (+25 more)

### Community 7 - "profile_page.dart"
Cohesion: 0.04
Nodes (57): ../../../auth/domain/entities/app_user.dart, ../../../auth/presentation/cubit/link_accounts_cubit.dart, ../../../auth/presentation/cubit/link_accounts_state.dart, ../bloc/profile_bloc.dart, ../bloc/profile_event.dart, ../bloc/profile_state.dart, accent, badgeText (+49 more)

### Community 8 - "QuizSolveBloc"
Cohesion: 0.19
Nodes (19): Completer, QuizSolveBloc, completion, displayIndex, isRetry, props, QuizSolveAbandonRequested, QuizSolveEvent (+11 more)

### Community 9 - "chat_list_page.dart"
Cohesion: 0.11
Nodes (18): ../bloc/chat_list_bloc.dart, ../bloc/chat_list_event.dart, ../bloc/chat_list_state.dart, action, _CenteredMessage, ChatListPage, createState, _Section (+10 more)

### Community 10 - "candidate_profile_preview_page.dart"
Cohesion: 0.05
Nodes (41): AutomaticKeepAliveClientMixin, alreadyMatched, build, _buildMaybeBlurredPhoto, candidate, CandidateProfileBody, _CandidateProfileBodyState, CandidateProfilePreviewPage (+33 more)

### Community 11 - "profile_repository_impl.dart"
Cohesion: 0.06
Nodes (34): ../entities/profile.dart, _authService, deleteAccount, _drinkingFromName, fetchProfile, _firestore, _functions, _genderFromName (+26 more)

### Community 12 - "auth_flow_bloc.dart"
Cohesion: 0.11
Nodes (18): auth_flow_event.dart, auth_flow_state.dart, ../../domain/entities/phone_verification_outcome.dart, _handlePhoneVerified, _isOrphanFailure, _onAccountCreationConfirmed, _onAccountCreationDeclined, _onAppleSignInRequested (+10 more)

### Community 13 - "location_picker_page.dart"
Cohesion: 0.07
Nodes (48): ../bloc/location_picker_bloc.dart, ../bloc/location_picker_event.dart, ../bloc/location_picker_state.dart, CameraPosition?, ../../domain/entities/picked_location.dart, GoogleMapController?, close, LocationPickerBloc (+40 more)

### Community 14 - "chat_list_bloc.dart"
Cohesion: 0.14
Nodes (13): chat_list_event.dart, chat_list_state.dart, data/repositories/chat_repository_impl.dart, ../../domain/entities/chat_thread_summary.dart, ../../domain/repositories/chat_repository.dart, setupChatInjector, ChatRepositoryImpl, ChatRepository (+5 more)

### Community 15 - "quizmeet_colors.dart"
Cohesion: 0.05
Nodes (45): @immutable, app_colors.dart, app_radii.dart, BuildContext, Gradient, _, AppRadii, AppSharpCorner (+37 more)

### Community 16 - "report_modal.dart"
Cohesion: 0.06
Nodes (36): app_primary_button.dart, ModerationRepositoryImpl, FeedbackType, ReportSource, ReportType, value, ModerationRepository, build (+28 more)

### Community 17 - "auth_repository_impl.dart"
Cohesion: 0.06
Nodes (32): _authService, authStateChanges, _authStateController, confirmPhoneSignIn, currentUser, discardHeldPhoneCredential, _emit, _hasEmittedOnce (+24 more)

### Community 18 - "List"
Cohesion: 0.07
Nodes (29): chat_message.dart, ChatMessagePage, hasMore, messages, props, displayName, latitude, longitude (+21 more)

### Community 19 - "browse_candidate.dart"
Cohesion: 0.07
Nodes (28): double?, activeQuizId, age, categoryIds, commonCategoryCount, displayName, distanceKm, drinking (+20 more)

### Community 20 - "index.ts"
Cohesion: 0.05
Nodes (37): firestore.rules (locks users/{uid} premium fields from client writes), db, deleteAccount, DeleteAccountResponse, GRANTING_EVENT_TYPES, initializeNewUserCredits, INVALID_TOKEN_CODES, NotificationLanguage (+29 more)

### Community 21 - "category_selection_step.dart"
Cohesion: 0.12
Nodes (21): add_question_page.dart, ../bloc/quiz_builder_bloc.dart, ../bloc/quiz_builder_event.dart, ../bloc/quiz_builder_state.dart, core/router/fade_page_route.dart, ../../domain/entities/category.dart, ../../domain/entities/quiz_draft.dart, QuizCategorySelection (+13 more)

### Community 22 - "injector.dart"
Cohesion: 0.07
Nodes (27): ../../features/auth/auth_injector.dart, ../../features/browse/browse_injector.dart, ../../features/chat/chat_injector.dart, ../../features/location/location_injector.dart, ../../features/my_quizzes/my_quizzes_injector.dart, ../../features/onboarding/onboarding_injector.dart, ../../features/premium/premium_injector.dart, ../../features/profile/profile_injector.dart (+19 more)

### Community 23 - "my_quiz_summary.dart"
Cohesion: 0.07
Nodes (24): DateTime?, ChatMessage, createdAt, id, props, senderId, text, copyWith (+16 more)

### Community 24 - "chat_repository_impl.dart"
Cohesion: 0.08
Nodes (26): ../../../browse/data/browse_candidate_mapper.dart, ../../domain/entities/chat_message_page.dart, FirebaseDatabase, _authService, _bucketFor, _database, fetchThreads, _firestore (+18 more)

### Community 25 - "retry_credits_paywall_page.dart"
Cohesion: 0.15
Nodes (15): ../bloc/premium_event.dart, ../bloc/premium_state.dart, createState, QuizCreditsPaywallPage, _QuizCreditsView, _selectedIndex, build, createState (+7 more)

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
Nodes (28): AddQuestionPage, _AddQuestionPageState, _applySuggestion, build, _canSave, categoryDisplayName, categorySelection, controller (+20 more)

### Community 32 - "chat_thread_page.dart"
Cohesion: 0.07
Nodes (27): ../bloc/chat_thread_bloc.dart, ../bloc/chat_thread_event.dart, ../bloc/chat_thread_state.dart, ../bloc/pending_chat_message.dart, ../../../browse/presentation/pages/candidate_profile_preview_page.dart, attemptId, build, canSend (+19 more)

### Community 33 - "profile.dart"
Cohesion: 0.09
Nodes (21): ../../domain/entities/profile.dart, ExtendedInfoDraft, birthday, copyWith, extendedInfo, gender, locationDisplayName, name (+13 more)

### Community 34 - "quiz_solve_state.dart"
Cohesion: 0.08
Nodes (24): attemptId, passed, props, questionCount, QuizAttemptResult, score, threshold, actionFailure (+16 more)

### Community 35 - "ProfileBloc"
Cohesion: 0.11
Nodes (36): _onBirthdayChanged, _onDeleteAccountRequested, _onExtendedInfoChanged, _onGenderChanged, _onPhotoPicked, _onPhotoRemoved, _onSignOutRequested, _onStarted (+28 more)

### Community 36 - "../../../core/utils/result.dart"
Cohesion: 0.10
Nodes (17): ../../../core/utils/result.dart, ../entities/my_quiz_summary.dart, ../entities/quiz_attempt_result.dart, ../entities/quiz_to_solve.dart, ../entities/submitted_answer.dart, MyQuizzesRepositoryImpl, activateQuiz, deleteQuiz (+9 more)

### Community 37 - "quiz_solve_bloc.dart"
Cohesion: 0.15
Nodes (12): dart:math, ../../domain/entities/submitted_answer.dart, domain/repositories/quiz_solve_repository.dart, _onAbandonRequested, _onNextRequested, _onOptionSelected, _onStarted, _random (+4 more)

### Community 38 - "premium_repository_impl.dart"
Cohesion: 0.09
Nodes (22): _authService, fetchQuizCreditPlans, fetchRetryCreditPlans, fetchStatus, fetchSubscriptionPlans, _findPackage, _findPackageInAnyOffering, _firestore (+14 more)

### Community 39 - "basic_info_step.dart"
Cohesion: 0.19
Nodes (12): ../bloc/onboarding_bloc.dart, ../bloc/onboarding_event.dart, ../../domain/entities/gender.dart, BasicInfoStep, _BasicInfoStepState, createState, dispose, initState (+4 more)

### Community 40 - "AppDelegate"
Cohesion: 0.10
Nodes (15): Any, Bool, Flutter, FlutterAppDelegate, FlutterImplicitEngineBridge, FlutterImplicitEngineDelegate, FlutterSceneDelegate, GoogleMaps (+7 more)

### Community 41 - "browse_repository_impl.dart"
Cohesion: 0.07
Nodes (29): ../browse_candidate_mapper.dart, data/repositories/browse_repository_impl.dart, ../../domain/repositories/browse_repository.dart, ../entities/browse_candidate.dart, setupBrowseInjector, _authService, BrowseRepositoryImpl, _candidatePoolLimit (+21 more)

### Community 42 - "landing_step.dart"
Cohesion: 0.12
Nodes (17): _AppVersionLabel, _AppVersionLabelState, createState, dispose, initState, _LegalNotice, _LegalNoticeState, _openLegalPage (+9 more)

### Community 43 - "package.json"
Cohesion: 0.10
Nodes (19): firebase-admin, firebase-functions, dependencies, firebase-admin, firebase-functions, devDependencies, typescript, engines (+11 more)

### Community 44 - "quiz_draft.dart"
Cohesion: 0.10
Nodes (20): int get, categoryId, categorySelections, copyWith, correctOptionIndex, editingQuizId, everyCategoryHasAtLeastOneQuestion, hasAllCategorySelected (+12 more)

### Community 45 - "retry_paywall_page.dart"
Cohesion: 0.14
Nodes (13): createState, _openRetryCredits, questionCount, RetryPaywallPage, _RetryPaywallView, score, _selectedIndex, targetDisplayName (+5 more)

### Community 46 - "auth_service.dart"
Cohesion: 0.10
Nodes (19): applyDisplayNameIfMissing, authStateChanges, currentUser, deleteCurrentUser, _ensureGoogleSignInInitialized, _firebaseAuth, _generateNonce, getGoogleCredential (+11 more)

### Community 47 - "onboarding_event.dart"
Cohesion: 0.11
Nodes (18): birthday, drinking, file, fromIndex, fullName, gender, height, interestedInGender (+10 more)

### Community 48 - "premium_bloc.dart"
Cohesion: 0.14
Nodes (15): ../../domain/repositories/premium_repository.dart, _afterPurchaseFailure, _onPurchaseRequested, _onRestoreRequested, _onRetryCreditPurchaseRequested, _onStarted, _repository, plan (+7 more)

### Community 49 - "auth_bloc.dart"
Cohesion: 0.17
Nodes (16): auth_event.dart, auth_state.dart, AuthBloc, _authRepository, _authSubscription, close, _onSignOutRequested, _onStarted (+8 more)

### Community 50 - "app.dart"
Cohesion: 0.09
Nodes (22): core/theme/app_theme.dart, features/auth/presentation/bloc/auth_event.dart, GoRouter?, _appGateCubit, _authBloc, build, createState, didChangeLocales (+14 more)

### Community 51 - "auth_flow_page.dart"
Cohesion: 0.20
Nodes (10): ../bloc/auth_flow_state.dart, AuthFlowBackRequested, AuthFlowPage, _AuthFlowView, build, _messageFor, ../widgets/landing_step.dart, ../widgets/otp_entry_step.dart (+2 more)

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
Nodes (17): app_user.dart, Equatable, AppUser, isNewUser, PhoneVerificationOutcome, props, user, PlaceSuggestion (+9 more)

### Community 56 - "quiz_builder_state.dart"
Cohesion: 0.11
Nodes (18): actionFailure, canProceedFromCategoryList, canProceedFromCategorySelection, categories, copyWith, draft, focusedCategoryId, isComplete (+10 more)

### Community 57 - "auth_repository.dart"
Cohesion: 0.11
Nodes (18): AppUser? get, ../entities/app_user.dart, ../entities/phone_verification_outcome.dart, authStateChanges, confirmPhoneSignIn, currentUser, discardHeldPhoneCredential, linkAppleToCurrentUser (+10 more)

### Community 58 - "subscription_tier_picker.dart"
Cohesion: 0.20
Nodes (9): _badgeFor, build, onSelect, plans, selectedIndex, SubscriptionTierPicker, _titleFor, plan_tile.dart (+1 more)

### Community 59 - "quiz_builder_bloc.dart"
Cohesion: 0.11
Nodes (17): _onCategoryFocused, _onCategoryRemoved, _onCategoryToggled, _onLanguageChanged, _onPublishRequested, _onQuestionAdded, _onQuestionRemoved, _onQuestionUpdated (+9 more)

### Community 60 - "app_gate_cubit.dart"
Cohesion: 0.11
Nodes (18): features/auth/domain/entities/app_user.dart, features/location/domain/repositories/location_repository.dart, features/onboarding/domain/repositories/onboarding_repository.dart, features/quiz_builder/domain/repositories/quiz_builder_repository.dart, AppGateStatus, _authBloc, _authSubscription, close (+10 more)

### Community 61 - "category_cache_service.dart"
Cohesion: 0.12
Nodes (16): Future, _categories, _categoriesLoading, _categoriesSub, _categoryFromDoc, _firestore, _loadCategories, _loadSeedQuestionDocs (+8 more)

### Community 62 - "app_bottom_nav_bar.dart"
Cohesion: 0.11
Nodes (17): activeColor, AppBottomNavBar, AppBottomNavItem, badgeCount, build, currentIndex, iconAsset, isPremium (+9 more)

### Community 63 - "browse_page.dart"
Cohesion: 0.05
Nodes (61): ../bloc/browse_bloc.dart, ../bloc/browse_event.dart, ../bloc/browse_state.dart, browse_event.dart, browse_state.dart, candidate_profile_preview_page.dart, BrowseBloc, _onAgeRangeChanged (+53 more)

### Community 64 - "../../l10n/generated/app_localizations.dart"
Cohesion: 0.12
Nodes (17): ../../domain/entities/extended_info_options.dart, ../extended_info_labels.dart, ../../l10n/generated/app_localizations.dart, relationshipGoalLabel, smokingLabel, zodiacSignLabel, build, createState (+9 more)

### Community 65 - "location_repository_impl.dart"
Cohesion: 0.08
Nodes (25): Client, dart:convert, data/repositories/location_repository_impl.dart, data/repositories/my_quizzes_repository_impl.dart, ../../domain/repositories/location_repository.dart, _authService, _coordinatesLabel, _firestore (+17 more)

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

### Community 70 - "auth_injector.dart"
Cohesion: 0.09
Nodes (20): app.dart, ../core/error/error_reporter.dart, dart:ui, data/repositories/auth_repository_impl.dart, data/repositories/premium_repository_impl.dart, ../../domain/repositories/auth_repository.dart, firebase_options.dart, setupAuthInjector (+12 more)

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

### Community 75 - "onboarding_tutorial_service.dart"
Cohesion: 0.15
Nodes (12): ../../domain/entities/onboarding_tutorial_content.dart, _authService, contentFor, _documentId, _englishFallbacks, _fallback, markForDisplay, _nonEmptyString (+4 more)

### Community 76 - "browse_state.dart"
Cohesion: 0.09
Nodes (21): ../../domain/entities/browse_candidate.dart, BrowseState, candidates, copyWith, currentCandidateIndex, failure, isLoading, maxAgeYears (+13 more)

### Community 77 - "AuthFlowBloc"
Cohesion: 0.25
Nodes (21): AuthFlowBloc, AuthFlowAccountCreationConfirmed, AuthFlowAccountCreationDeclined, AuthFlowAppleSignInRequested, AuthFlowCreateAccountTapped, AuthFlowEvent, AuthFlowGoogleSignInRequested, AuthFlowOtpCodeChanged (+13 more)

### Community 78 - "chat_thread_bloc.dart"
Cohesion: 0.12
Nodes (15): chat_thread_event.dart, chat_thread_state.dart, _attemptId, _authService, close, _compareMessages, _detailSubscription, _messagesSubscription (+7 more)

### Community 79 - "app_card.dart"
Cohesion: 0.22
Nodes (8): BorderRadius?, EdgeInsetsGeometry, AppCard, borderRadius, build, child, onTap, padding

### Community 80 - "quiz_builder_repository.dart"
Cohesion: 0.15
Nodes (12): ../entities/category.dart, ../entities/quiz_draft.dart, ../entities/seed_question_suggestion.dart, QuizBuilderRepositoryImpl, fetchCategories, fetchSeedSuggestions, fetchSubcategories, hasActiveQuiz (+4 more)

### Community 81 - "package:flutter/material.dart"
Cohesion: 0.17
Nodes (9): fadeTransitionPage, build, markSize, QuizmeetLogo, build, current, StepProgressBar, total (+1 more)

### Community 82 - "Bloc"
Cohesion: 0.39
Nodes (8): Bloc, ChatListBloc, ChatListEvent, ChatListRefreshRequested, ChatListStarted, props, build, _ChatListView

### Community 83 - "quiz_builder_repository_impl.dart"
Cohesion: 0.06
Nodes (36): ../category_cache_service.dart, ../../core/error/friendly_error.dart, ../../domain/entities/quiz_attempt_result.dart, ../../domain/entities/quiz_question.dart, ../../domain/entities/quiz_to_solve.dart, ../../domain/entities/seed_question_suggestion.dart, ../domain/moderation_types.dart, ../domain/repositories/moderation_repository.dart (+28 more)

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
Nodes (16): ChangeNotifier, dart:async, ../../features/premium/domain/entities/premium_status.dart, ../../features/premium/domain/repositories/premium_repository.dart, dispose, GoRouterRefreshStream, _subscription, build (+8 more)

### Community 89 - "_"
Cohesion: 0.18
Nodes (12): _, authenticated, authenticating, AuthState, AuthStatus, failure, initial, isAuthenticating (+4 more)

### Community 90 - "chat_thread_state.dart"
Cohesion: 0.12
Nodes (16): ../../domain/entities/chat_message.dart, actionFailure, ChatThreadState, copyWith, detail, hasMoreMessages, isLoadingDetail, isLoadingOlderMessages (+8 more)

### Community 91 - "quiz_builder_page.dart"
Cohesion: 0.08
Nodes (24): data/category_cache_service.dart, data/onboarding_tutorial_service.dart, data/repositories/quiz_builder_repository_impl.dart, domain/repositories/quiz_builder_repository.dart, CategoryCacheService, OnboardingTutorialService, createState, editingQuizId (+16 more)

### Community 92 - "State"
Cohesion: 0.36
Nodes (12): PremiumBloc, PremiumPurchaseRequested, PremiumRestoreRequested, build, _DailyLimitViewState, build, _PhotoUnlockViewState, build (+4 more)

### Community 93 - "plan_tile.dart"
Cohesion: 0.22
Nodes (8): ../../domain/entities/purchasable_plan.dart, badge, build, onTap, plan, PlanTile, selected, title

### Community 94 - "link_accounts_page.dart"
Cohesion: 0.22
Nodes (9): app_gate_cubit.dart, ../cubit/link_accounts_cubit.dart, ../cubit/link_accounts_state.dart, ../../domain/entities/app_user.dart, AppGateCubit, AppGateState, build, LinkAccountsPage (+1 more)

### Community 95 - "StatelessWidget"
Cohesion: 0.16
Nodes (15): Cubit, LinkAccountsCubit, LinkAccountsState, _LinkAccountsView, _AccountConnectionsSection, _EditableTextRow, _LanguageChips, _PremiumRow (+7 more)

### Community 96 - "phone_entry_step.dart"
Cohesion: 0.18
Nodes (12): AuthFlowPhoneNumberChanged, build, createState, dispose, initState, _notifyPhoneNumberChanged, _phoneController, PhoneEntryStep (+4 more)

### Community 97 - "result.dart"
Cohesion: 0.29
Nodes (8): ../error/failure.dart, Err, failure, Ok, Result, value, R, T

### Community 98 - "root_shell_page.dart"
Cohesion: 0.15
Nodes (13): ../../../features/chat/domain/entities/chat_thread_summary.dart, ../../../features/chat/domain/repositories/chat_repository.dart, build, createState, _isPremiumStream, navigationShell, RootShellPage, _RootShellPageState (+5 more)

### Community 99 - "onboarding_bloc.dart"
Cohesion: 0.15
Nodes (12): _onBasicInfoChanged, _onExtendedInfoChanged, _onPhotoCleared, _onPhotoPicked, _onPhotosReordered, _onPreferencesChanged, _onStepBack, _onStepNext (+4 more)

### Community 100 - "otp_entry_step.dart"
Cohesion: 0.16
Nodes (12): ../bloc/auth_flow_bloc.dart, ../bloc/auth_flow_event.dart, Color, _codeController, createState, dispose, initState, OtpEntryStep (+4 more)

### Community 101 - "package:flutter/foundation.dart"
Cohesion: 0.22
Nodes (9): _, capture, ErrorReporter, android, DefaultFirebaseOptions, ios, package:firebase_core/firebase_core.dart, package:flutter/foundation.dart (+1 more)

### Community 102 - "remote_config_service.dart"
Cohesion: 0.15
Nodes (12): auth_service.dart, firestore_paths.dart, _authService, _cache, _doc, _firestore, getBool, getDocument (+4 more)

### Community 103 - "../../core/theme/app_radii.dart"
Cohesion: 0.17
Nodes (10): ../../core/theme/app_radii.dart, IconData, build, icon, PaywallGradientIcon, AppPrimaryButton, build, isLoading (+2 more)

### Community 104 - "../../core/di/injector.dart"
Cohesion: 0.40
Nodes (4): ../../core/di/injector.dart, data/repositories/quiz_solve_repository_impl.dart, setupQuizSolveInjector, presentation/bloc/quiz_solve_bloc.dart

### Community 105 - "quiz_to_solve.dart"
Cohesion: 0.20
Nodes (9): props, questions, quizId, QuizToSolve, targetDisplayName, targetId, targetMainPhotoUrl, threshold (+1 more)

### Community 106 - "onboarding_page.dart"
Cohesion: 0.18
Nodes (12): ../bloc/onboarding_state.dart, OnboardingStepBackRequested, OnboardingStepNextRequested, build, OnboardingPage, _OnboardingView, _titleFor, ../../../../shared/widgets/step_progress_bar.dart (+4 more)

### Community 107 - "../../core/error/failure.dart"
Cohesion: 0.10
Nodes (18): ../../core/error/failure.dart, ../../domain/entities/chat_bucket.dart, copyWith, isLinkingApple, isLinkingGoogle, linkedProviders, notice, props (+10 more)

### Community 108 - "app_avatar.dart"
Cohesion: 0.13
Nodes (13): AppAvatar, build, child, label, size, AppLoadingIndicator, AppLoadingOverlay, build (+5 more)

### Community 109 - "QuizBuilderThresholdChanged"
Cohesion: 0.29
Nodes (7): QuizBuilderThresholdChanged, CategoryListStep, ThresholdReviewStep, CategorySelectionStep onboarding copy (2 draft variants: original + Gemini), CategoryListStep onboarding copy (2 draft variants: original + Gemini), Gemini-revised copy variant (AI rewrite of original step copy, marked by "Gemini" heading), ThresholdReviewStep onboarding copy (2 draft variants: original + Gemini)

### Community 110 - "AuthRepository"
Cohesion: 0.50
Nodes (4): AuthRepositoryImpl, AuthRepository, _FakeAuthenticatedRepository, _FakeUnauthenticatedRepository

### Community 111 - "FadePageRoute"
Cohesion: 0.25
Nodes (8): FadePageRoute, _handleSolveQuizTap, QuizBuilderQuestionRemoved, build, CategoryQuestionsReviewPage, build, build, PageRouteBuilder

### Community 112 - "purchases_service.dart"
Cohesion: 0.08
Nodes (22): dart:isolate, FirebaseStorage, _androidApiKey, _apiKey, configure, _configured, getOfferings, _iosApiKey (+14 more)

### Community 113 - "photo_unlock_paywall_page.dart"
Cohesion: 0.22
Nodes (8): ../bloc/premium_bloc.dart, candidateDisplayName, createState, PhotoUnlockPaywallPage, _PhotoUnlockView, _selectedIndex, ../widgets/paywall_benefit_row.dart, ../widgets/subscription_tier_picker.dart

### Community 114 - "AppLocalizations"
Cohesion: 0.40
Nodes (6): AppLocalizations, _AppLocalizationsDelegate, AppLocalizationsEn, of, AppLocalizationsTr, LocalizationsDelegate

### Community 115 - "RevenueCat (IAP backend/SDK service)"
Cohesion: 0.40
Nodes (6): assets/paywall/ asset bundle declaration, purchases_flutter dependency (RevenueCat Flutter SDK, ^9.6.0), App Store Connect (iOS subscriptions/IAP + review), Bundle ID / package name com.softrick.quizmeet, Google Play Console (Android subscriptions/IAP + review), RevenueCat (IAP backend/SDK service)

### Community 116 - "onboarding_repository_impl.dart"
Cohesion: 0.07
Nodes (28): dart:io, data/repositories/onboarding_repository_impl.dart, data/repositories/profile_repository_impl.dart, ../../domain/entities/onboarding_draft.dart, ../../domain/repositories/onboarding_repository.dart, domain/repositories/profile_repository.dart, ../entities/onboarding_draft.dart, _authService (+20 more)

### Community 117 - "chat_repository.dart"
Cohesion: 0.15
Nodes (12): ../entities/chat_message.dart, ../entities/chat_message_page.dart, ../entities/chat_thread_detail.dart, ../entities/chat_thread_summary.dart, fetchThreads, loadOlderMessages, markThreadRead, sendMessage (+4 more)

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
Cohesion: 0.31
Nodes (13): OnboardingBloc, OnboardingBasicInfoChanged, OnboardingEvent, OnboardingExtendedInfoChanged, OnboardingPhotoCleared, OnboardingPhotoPicked, OnboardingPhotosReordered, OnboardingPreferencesChanged (+5 more)

### Community 157 - "package:flutter_bloc/flutter_bloc.dart"
Cohesion: 0.25
Nodes (7): linkApple, linkGoogle, _repository, unlinkApple, unlinkGoogle, link_accounts_state.dart, package:flutter_bloc/flutter_bloc.dart

### Community 160 - "_handleData"
Cohesion: 0.50
Nodes (4): _openChatList, _handleData, AppRoutePaths.home, AppRoutePaths.homeChat

### Community 161 - "Push Notification Contract"
Cohesion: 0.50
Nodes (3): Admin announcements, Push Notification Contract, Report result

### Community 162 - "../../core/theme/quizmeet_colors.dart"
Cohesion: 0.22
Nodes (7): ../../core/theme/quizmeet_colors.dart, build, PaywallBenefitRow, text, build, NotImplementedPage, title

### Community 163 - "Failure"
Cohesion: 0.31
Nodes (9): BusinessRuleFailure, code, Failure, message, NetworkFailure, NotFoundFailure, PermissionFailure, props (+1 more)

### Community 164 - "plan_option_card.dart"
Cohesion: 0.22
Nodes (8): badge, build, highlighted, onTap, plan, PlanOptionCard, subtitle, title

### Community 165 - "premium_app_bar.dart"
Cohesion: 0.22
Nodes (8): actions, build, isPremium, preferredSize, PremiumAppBar, title, PreferredSizeWidget, Size get

### Community 166 - "PremiumRepository"
Cohesion: 0.25
Nodes (8): iOS Launch Screen Assets customization instructions, PremiumRepositoryImpl, PremiumRepository, triviameet project manifest ("TriviaMeet - quiz-based matching, not swiping"), RevenueCat Entitlement "TriviaMeet Premium", RevenueCat Offering "premium" (Monthly/Six Month/Annual packages), RevenueCat Offering "quiz_credit" (quiz_credit_1/5/10 custom packages), RevenueCat Offering "retry_credit" (retry_credit_1/5/10 custom packages)

### Community 167 - "photos_step.dart"
Cohesion: 0.22
Nodes (8): index, isMain, isUploading, onTap, _reorder, _ReorderablePhotoSlot, url, package:image_picker/image_picker.dart

### Community 168 - "chat_thread_event.dart"
Cohesion: 0.19
Nodes (19): ../../domain/entities/chat_thread_detail.dart, ChatThreadBloc, attemptId, ChatThreadDetailReceived, ChatThreadEvent, ChatThreadMessagesReceived, ChatThreadOlderMessagesRequested, ChatThreadSendRequested (+11 more)

### Community 169 - "Onboarding Tutorial Firestore Spec"
Cohesion: 0.25
Nodes (7): Admin panel validation, App resolution and fallback behavior, Document schema, Example Admin SDK write, Field definitions, Firestore location, Onboarding Tutorial Firestore Spec

### Community 170 - "purchasable_plan.dart"
Cohesion: 0.25
Nodes (7): identifier, period, PlanPeriod, priceString, props, PurchasablePlan, quantity

### Community 171 - "app_secondary_button.dart"
Cohesion: 0.25
Nodes (7): AppSecondaryButton, build, isLoading, label, leading, onPressed, trailing

### Community 172 - "../../../../shared/widgets/app_primary_button.dart"
Cohesion: 0.33
Nodes (7): _, build, content, OnboardingTutorialSheet, show, _TutorialSheetBody, ../../../../shared/widgets/app_primary_button.dart

### Community 173 - "VoidCallback?"
Cohesion: 0.29
Nodes (6): AppChip, build, label, onTap, selected, VoidCallback?

## Knowledge Gaps
- **2412 isolated node(s):** `name`, `private`, `build`, `build:watch`, `serve` (+2407 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **28 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `AuthService` connect `location_repository_impl.dart` to `chat_thread_page.dart`, `auth_injector.dart`, `premium_repository_impl.dart`, `remote_config_service.dart`, `browse_repository_impl.dart`, `profile_repository_impl.dart`, `onboarding_tutorial_service.dart`, `chat_list_bloc.dart`, `chat_thread_bloc.dart`, `auth_service.dart`, `auth_repository_impl.dart`, `quiz_builder_repository_impl.dart`, `onboarding_repository_impl.dart`, `injector.dart`, `chat_repository_impl.dart`, `quiz_builder_page.dart`?**
  _High betweenness centrality (0.025) - this node is a cross-community bridge._
- **Why does `AppLocalizations` connect `AppLocalizations` to `app_localizations.dart`, `quiz_solve_page.dart`?**
  _High betweenness centrality (0.016) - this node is a cross-community bridge._
- **Why does `_` connect `_` to `chat_repository_impl.dart`, `package:flutter/foundation.dart`, `remote_config_service.dart`?**
  _High betweenness centrality (0.013) - this node is a cross-community bridge._
- **What connects `name`, `private`, `build` to the rest of the system?**
  _2412 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `app_localizations.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.006349206349206349 - nodes in this community are weakly interconnected._
- **Should `app_localizations_en.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.006622516556291391 - nodes in this community are weakly interconnected._
- **Should `app_localizations_tr.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.006622516556291391 - nodes in this community are weakly interconnected._