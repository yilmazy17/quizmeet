# Graph Report - quizmeet  (2026-08-03)

## Corpus Check
- 205 files · ~79,892 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 3335 nodes · 5050 edges · 173 communities (143 shown, 30 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS · INFERRED: 6 edges (avg confidence: 0.8)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `844c6100`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- app_localizations.dart
- app_localizations_en.dart
- app_localizations_tr.dart
- widget_test.dart
- QuizBuilderBloc
- my_quizzes_page.dart
- package:flutter/material.dart
- profile_page.dart
- AuthFlowBloc
- chat_list_page.dart
- candidate_profile_preview_page.dart
- profile_repository_impl.dart
- auth_flow_page.dart
- location_picker_page.dart
- ../../core/theme/app_radii.dart
- quizmeet_colors.dart
- report_modal.dart
- auth_repository_impl.dart
- List
- browse_candidate.dart
- index.ts
- category_selection_step.dart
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
- profile.dart
- quiz_solve_state.dart
- StatelessWidget
- daily_limit_paywall_page.dart
- ../../core/di/injector.dart
- premium_repository_impl.dart
- link_accounts_page.dart
- AppDelegate
- browse_repository_impl.dart
- browse_state.dart
- package.json
- quiz_draft.dart
- Equatable
- auth_service.dart
- onboarding_event.dart
- State
- auth_bloc.dart
- app.dart
- MyQuizzesBloc
- chat_repository.dart
- location_picker_state.dart
- _
- String?
- quiz_builder_state.dart
- auth_repository.dart
- photo_unlock_paywall_page.dart
- auth_injector.dart
- app_gate_cubit.dart
- category_cache_service.dart
- app_bottom_nav_bar.dart
- browse_page.dart
- ../../l10n/generated/app_localizations.dart
- location_repository_impl.dart
- ChatThreadBloc
- onboarding_state.dart
- profile_event.dart
- compilerOptions
- my_quizzes_bloc.dart
- browse_candidate_mapper.dart
- premium_state.dart
- phone_otp_service.dart
- auth_flow_state.dart
- dart:async
- profile_bloc.dart
- auth_flow_bloc.dart
- chat_thread_bloc.dart
- _KeepAlivePageState
- quiz_builder_repository.dart
- extended_info_step.dart
- root_shell_page.dart
- onboarding_bloc.dart
- _
- my_quizzes_state.dart
- location_repository.dart
- splash_page.dart
- premium_status_builder.dart
- ../../core/error/failure.dart
- chat_thread_state.dart
- photos_step.dart
- retry_paywall_page.dart
- quiz_builder_bloc.dart
- SettingsCubit
- bool get
- quiz_solve_repository_impl.dart
- premium_repository.dart
- main.dart
- OnboardingBloc
- landing_step.dart
- FadePageRoute
- ../../../../shared/widgets/app_primary_button.dart
- Failure
- subscription_tier_picker.dart
- quiz_to_solve.dart
- chat_list_state.dart
- phone_entry_step.dart
- my_quizzes_repository_impl.dart
- result.dart
- plan_tile.dart
- premium_app_bar.dart
- quiz_builder_page.dart
- app_card.dart
- AppLocalizations
- RevenueCat (IAP backend/SDK service)
- DrinkingStatus
- package:flutter_bloc/flutter_bloc.dart
- _
- Iterable
- premium_bloc.dart
- fade_page_route.dart
- TriviaMeet App Logo Icon
- name_utils.dart
- MainActivity
- TriviaMeet Icon Mark
- l10n.yaml (Flutter gen-l10n localization config)
- app_avatar.dart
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
- onboarding_page.dart
- AGENTS.md
- CLAUDE.md
- quiz_builder_repository_impl.dart
- purchases_service.dart
- storage_service.dart
- plan_option_card.dart
- PremiumRepository
- QuizBuilderCategoryToggled
- purchasable_plan.dart
- app_secondary_button.dart
- chat_thread_event.dart
- VoidCallback?
- firebase_options.dart
- ../../../core/utils/result.dart
- extended_info_labels.dart

## God Nodes (most connected - your core abstractions)
1. `QuizBuilderBloc` - 39 edges
2. `AuthFlowBloc` - 36 edges
3. `OnboardingBloc` - 34 edges
4. `_` - 30 edges
5. `ProfileBloc` - 28 edges
6. `PremiumBloc` - 24 edges
7. `AuthService` - 24 edges
8. `_` - 22 edges
9. `Failure` - 21 edges
10. `_` - 20 edges

## Surprising Connections (you probably didn't know these)
- `ThresholdReviewStep onboarding copy (2 draft variants: original + Gemini)` --references--> `ThresholdReviewStep`  [EXTRACTED]
  StepNotes.txt → lib/features/quiz_builder/presentation/widgets/threshold_review_step.dart
- `PremiumRepositoryImpl` --references--> `RevenueCat Offering "premium" (Monthly/Six Month/Annual packages)`  [EXTRACTED]
  lib/features/premium/data/repositories/premium_repository_impl.dart → REVENUECAT_SETUP.md
- `PremiumRepositoryImpl` --references--> `RevenueCat Offering "quiz_credit" (quiz_credit_1/5/10 custom packages)`  [EXTRACTED]
  lib/features/premium/data/repositories/premium_repository_impl.dart → REVENUECAT_SETUP.md
- `PremiumRepositoryImpl` --references--> `RevenueCat Offering "retry_credit" (retry_credit_1/5/10 custom packages)`  [EXTRACTED]
  lib/features/premium/data/repositories/premium_repository_impl.dart → REVENUECAT_SETUP.md
- `CategorySelectionStep onboarding copy (2 draft variants: original + Gemini)` --references--> `CategorySelectionStep`  [EXTRACTED]
  StepNotes.txt → lib/features/quiz_builder/presentation/widgets/category_selection_step.dart

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Quiz Builder Step-by-Step Wizard Flow (category select -> category list -> add question -> threshold review)** — lib_features_quiz_builder_presentation_widgets_category_selection_step_categoryselectionstep, lib_features_quiz_builder_presentation_widgets_category_list_step_categoryliststep, lib_features_quiz_builder_presentation_pages_add_question_page_addquestionpage, lib_features_quiz_builder_presentation_widgets_threshold_review_step_thresholdreviewstep [EXTRACTED 1.00]
- **Premium Fields Server-Only Write Lock Pattern (firestore.rules blocks client writes; revenueCatWebhook is sole writer, gated by shared secret)** — firestore_rules, functions_src_index_revenuecatwebhook, revenuecat_setup_premium_fields, revenuecat_setup_webhook_auth_header_secret, revenuecat_setup_entitlement_triviameet_premium [EXTRACTED 1.00]
- **RevenueCat Monetization Structure (1 entitlement + 3 offerings consumed by PremiumRepositoryImpl)** — revenuecat_setup_offering_premium, revenuecat_setup_offering_quiz_credit, revenuecat_setup_offering_retry_credit, revenuecat_setup_entitlement_triviameet_premium, lib_features_premium_data_repositories_premium_repository_impl_premiumrepositoryimpl [EXTRACTED 1.00]

## Communities (173 total, 30 thin omitted)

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
Cohesion: 0.15
Nodes (29): QuizBuilderBloc, categoryId, editingQuizId, languageCode, localId, props, question, QuizBuilderCategoryFocused (+21 more)

### Community 5 - "my_quizzes_page.dart"
Cohesion: 0.09
Nodes (21): ../bloc/my_quizzes_bloc.dart, ../bloc/my_quizzes_event.dart, ../bloc/my_quizzes_state.dart, action, _categories, _CenteredMessage, createState, initState (+13 more)

### Community 6 - "package:flutter/material.dart"
Cohesion: 0.12
Nodes (15): ../../core/theme/quizmeet_colors.dart, build, PaywallBenefitRow, text, build, NotImplementedPage, title, build (+7 more)

### Community 7 - "profile_page.dart"
Cohesion: 0.03
Nodes (62): ../../../auth/domain/entities/app_user.dart, ../../../auth/presentation/cubit/link_accounts_cubit.dart, ../../../auth/presentation/cubit/link_accounts_state.dart, ../bloc/profile_bloc.dart, ../bloc/profile_event.dart, ../bloc/profile_state.dart, accent, badgeText (+54 more)

### Community 8 - "AuthFlowBloc"
Cohesion: 0.23
Nodes (21): AuthFlowBloc, AuthFlowAccountCreationConfirmed, AuthFlowAccountCreationDeclined, AuthFlowAppleSignInRequested, AuthFlowBackRequested, AuthFlowCreateAccountTapped, AuthFlowEvent, AuthFlowGoogleSignInRequested (+13 more)

### Community 9 - "chat_list_page.dart"
Cohesion: 0.11
Nodes (19): AutomaticKeepAliveClientMixin, ../bloc/chat_list_bloc.dart, ../bloc/chat_list_event.dart, ../bloc/chat_list_state.dart, chat_thread_page.dart, action, _CenteredMessage, ChatListPage (+11 more)

### Community 10 - "candidate_profile_preview_page.dart"
Cohesion: 0.05
Nodes (38): alreadyMatched, build, _buildMaybeBlurredPhoto, candidate, CandidateProfileBody, _CandidateProfileBodyState, CandidateProfilePreviewPage, _categories (+30 more)

### Community 11 - "profile_repository_impl.dart"
Cohesion: 0.06
Nodes (34): ../entities/profile.dart, _authService, deleteAccount, _drinkingFromName, fetchProfile, _firestore, _functions, _genderFromName (+26 more)

### Community 12 - "auth_flow_page.dart"
Cohesion: 0.14
Nodes (13): ../bloc/auth_flow_bloc.dart, ../bloc/auth_flow_event.dart, ../bloc/auth_flow_state.dart, Color, AuthFlowPage, _messageFor, color, _ProviderDot (+5 more)

### Community 13 - "location_picker_page.dart"
Cohesion: 0.07
Nodes (47): ../bloc/location_picker_bloc.dart, ../bloc/location_picker_event.dart, ../bloc/location_picker_state.dart, CameraPosition?, ../../domain/entities/picked_location.dart, GoogleMapController?, close, LocationPickerBloc (+39 more)

### Community 14 - "../../core/theme/app_radii.dart"
Cohesion: 0.17
Nodes (10): ../../core/theme/app_radii.dart, IconData, build, icon, PaywallGradientIcon, AppPrimaryButton, build, isLoading (+2 more)

### Community 15 - "quizmeet_colors.dart"
Cohesion: 0.05
Nodes (44): @immutable, app_colors.dart, app_radii.dart, BuildContext, Gradient, _, AppRadii, AppSharpCorner (+36 more)

### Community 16 - "report_modal.dart"
Cohesion: 0.06
Nodes (36): app_primary_button.dart, ../domain/moderation_types.dart, ModerationRepositoryImpl, FeedbackType, ReportSource, ReportType, value, ModerationRepository (+28 more)

### Community 17 - "auth_repository_impl.dart"
Cohesion: 0.06
Nodes (32): _authService, authStateChanges, _authStateController, confirmPhoneSignIn, currentUser, discardHeldPhoneCredential, _emit, _hasEmittedOnce (+24 more)

### Community 18 - "List"
Cohesion: 0.10
Nodes (19): displayName, latitude, longitude, PickedLocation, props, description, placeId, PlaceSuggestion (+11 more)

### Community 19 - "browse_candidate.dart"
Cohesion: 0.07
Nodes (28): double?, activeQuizId, age, categoryIds, commonCategoryCount, displayName, distanceKm, drinking (+20 more)

### Community 20 - "index.ts"
Cohesion: 0.07
Nodes (29): firestore.rules (locks users/{uid} premium fields from client writes), db, deleteAccount, DeleteAccountResponse, GRANTING_EVENT_TYPES, QUIZ_CREDIT_QUANTITIES, resetQuizCooldowns, ResetQuizCooldownsRequest (+21 more)

### Community 21 - "category_selection_step.dart"
Cohesion: 0.13
Nodes (20): add_question_page.dart, ../bloc/quiz_builder_bloc.dart, ../bloc/quiz_builder_event.dart, ../bloc/quiz_builder_state.dart, core/router/fade_page_route.dart, ../../domain/entities/category.dart, ../../domain/entities/quiz_draft.dart, QuizCategorySelection (+12 more)

### Community 22 - "injector.dart"
Cohesion: 0.04
Nodes (46): ../../features/auth/auth_injector.dart, ../../features/browse/browse_injector.dart, ../../features/chat/chat_injector.dart, ../../features/location/location_injector.dart, ../../features/my_quizzes/my_quizzes_injector.dart, ../../features/onboarding/onboarding_injector.dart, ../../features/premium/premium_injector.dart, ../../features/profile/profile_injector.dart (+38 more)

### Community 23 - "pending_chat_message.dart"
Cohesion: 0.08
Nodes (23): DateTime?, ChatMessage, createdAt, id, props, senderId, text, copyWith (+15 more)

### Community 24 - "chat_repository_impl.dart"
Cohesion: 0.12
Nodes (15): ../../../browse/data/browse_candidate_mapper.dart, FirebaseDatabase, _authService, _bucketFor, _database, fetchThreads, _firestore, _functions (+7 more)

### Community 25 - "retry_credits_paywall_page.dart"
Cohesion: 0.15
Nodes (15): ../bloc/premium_bloc.dart, ../bloc/premium_state.dart, createState, QuizCreditsPaywallPage, _QuizCreditsView, _selectedIndex, build, createState (+7 more)

### Community 26 - "quiz_solve_page.dart"
Cohesion: 0.06
Nodes (45): ../bloc/quiz_solve_bloc.dart, ../bloc/quiz_solve_event.dart, ../bloc/quiz_solve_state.dart, ../../../chat/presentation/pages/chat_thread_page.dart, QuizSolveBloc, displayIndex, isRetry, props (+37 more)

### Community 27 - "chat_thread_summary.dart"
Cohesion: 0.08
Nodes (22): ../../../browse/domain/entities/browse_candidate.dart, chat_bucket.dart, BrowseCandidate, ChatBucket, attemptId, bucket, canSend, ChatThreadDetail (+14 more)

### Community 28 - "_"
Cohesion: 0.08
Nodes (25): core/router/go_router_refresh_stream.dart, features/auth/presentation/pages/auth_flow_page.dart, features/auth/presentation/pages/link_accounts_page.dart, features/browse/presentation/pages/browse_page.dart, features/chat/presentation/pages/chat_list_page.dart, features/location/presentation/pages/location_picker_page.dart, features/my_quizzes/presentation/pages/my_quizzes_page.dart, features/onboarding/presentation/pages/onboarding_page.dart (+17 more)

### Community 29 - "onboarding_repository_impl.dart"
Cohesion: 0.07
Nodes (28): dart:io, data/repositories/onboarding_repository_impl.dart, data/repositories/profile_repository_impl.dart, ../../domain/repositories/onboarding_repository.dart, domain/repositories/profile_repository.dart, ../entities/onboarding_draft.dart, _authService, checkOnboardingComplete (+20 more)

### Community 30 - "onboarding_draft.dart"
Cohesion: 0.08
Nodes (23): extended_info_options.dart, gender.dart, Gender, GenderFilter, birthday, copyWith, drinking, extendedInfo (+15 more)

### Community 31 - "add_question_page.dart"
Cohesion: 0.07
Nodes (29): QuizBuilderSeedSuggestionsRequested, AddQuestionPage, _AddQuestionPageState, _applySuggestion, build, _canSave, categoryDisplayName, categorySelection (+21 more)

### Community 32 - "chat_thread_page.dart"
Cohesion: 0.08
Nodes (24): ../bloc/chat_thread_bloc.dart, ../bloc/chat_thread_event.dart, ../bloc/chat_thread_state.dart, ../bloc/pending_chat_message.dart, ../../../browse/presentation/pages/candidate_profile_preview_page.dart, attemptId, build, canSend (+16 more)

### Community 33 - "profile.dart"
Cohesion: 0.08
Nodes (22): ../../domain/entities/profile.dart, ExtendedInfoDraft, birthday, copyWith, extendedInfo, gender, locationDisplayName, name (+14 more)

### Community 34 - "quiz_solve_state.dart"
Cohesion: 0.08
Nodes (24): attemptId, passed, props, questionCount, QuizAttemptResult, score, threshold, actionFailure (+16 more)

### Community 35 - "StatelessWidget"
Cohesion: 0.25
Nodes (22): ProfileBloc, ProfileBirthdayChanged, ProfileDeleteAccountRequested, ProfileEvent, ProfileExtendedInfoChanged, ProfileGenderChanged, ProfilePhotoRemoved, ProfileSignOutRequested (+14 more)

### Community 36 - "daily_limit_paywall_page.dart"
Cohesion: 0.14
Nodes (13): Duration?, createState, DailyLimitPaywallPage, _DailyLimitView, dispose, _formatDuration, _openQuizCredits, _remaining (+5 more)

### Community 37 - "../../core/di/injector.dart"
Cohesion: 0.10
Nodes (21): ../../core/di/injector.dart, data/category_cache_service.dart, data/repositories/chat_repository_impl.dart, data/repositories/location_repository_impl.dart, data/repositories/my_quizzes_repository_impl.dart, data/repositories/quiz_builder_repository_impl.dart, ../../domain/repositories/chat_repository.dart, ../../domain/repositories/location_repository.dart (+13 more)

### Community 38 - "premium_repository_impl.dart"
Cohesion: 0.09
Nodes (22): _authService, fetchQuizCreditPlans, fetchRetryCreditPlans, fetchStatus, fetchSubscriptionPlans, _findPackage, _findPackageInAnyOffering, _firestore (+14 more)

### Community 39 - "link_accounts_page.dart"
Cohesion: 0.19
Nodes (14): Cubit, ../cubit/link_accounts_cubit.dart, ../cubit/link_accounts_state.dart, AppGateCubit, _, capture, ErrorReporter, LinkAccountsCubit (+6 more)

### Community 40 - "AppDelegate"
Cohesion: 0.10
Nodes (15): Any, Bool, Flutter, FlutterAppDelegate, FlutterImplicitEngineBridge, FlutterImplicitEngineDelegate, FlutterSceneDelegate, GoogleMaps (+7 more)

### Community 41 - "browse_repository_impl.dart"
Cohesion: 0.10
Nodes (19): ../browse_candidate_mapper.dart, data/repositories/browse_repository_impl.dart, ../../domain/repositories/browse_repository.dart, setupBrowseInjector, _authService, BrowseRepositoryImpl, _candidatePoolLimit, fetchCandidates (+11 more)

### Community 42 - "browse_state.dart"
Cohesion: 0.15
Nodes (12): ../../domain/entities/browse_candidate.dart, BrowseState, candidates, copyWith, currentCandidateIndex, failure, isLoading, maxAgeYears (+4 more)

### Community 43 - "package.json"
Cohesion: 0.10
Nodes (19): firebase-admin, firebase-functions, dependencies, firebase-admin, firebase-functions, devDependencies, typescript, engines (+11 more)

### Community 44 - "quiz_draft.dart"
Cohesion: 0.10
Nodes (20): int get, categoryId, categorySelections, copyWith, correctOptionIndex, editingQuizId, everyCategoryHasAtLeastOneQuestion, hasAllCategorySelected (+12 more)

### Community 45 - "Equatable"
Cohesion: 0.14
Nodes (14): app_user.dart, Equatable, AppUser, isNewUser, PhoneVerificationOutcome, props, user, Category (+6 more)

### Community 46 - "auth_service.dart"
Cohesion: 0.10
Nodes (19): dart:convert, applyDisplayNameIfMissing, authStateChanges, currentUser, deleteCurrentUser, _ensureGoogleSignInInitialized, _firebaseAuth, _generateNonce (+11 more)

### Community 47 - "onboarding_event.dart"
Cohesion: 0.11
Nodes (18): birthday, drinking, file, fromIndex, fullName, gender, height, interestedInGender (+10 more)

### Community 48 - "State"
Cohesion: 0.32
Nodes (13): PremiumBloc, PremiumPurchaseRequested, PremiumRestoreRequested, build, _DailyLimitViewState, build, _PhotoUnlockView, _PhotoUnlockViewState (+5 more)

### Community 49 - "auth_bloc.dart"
Cohesion: 0.17
Nodes (16): auth_event.dart, auth_state.dart, AuthBloc, _authRepository, _authSubscription, close, _onSignOutRequested, _onStarted (+8 more)

### Community 50 - "app.dart"
Cohesion: 0.12
Nodes (16): core/theme/app_theme.dart, features/auth/presentation/bloc/auth_event.dart, features/location/domain/repositories/location_repository.dart, features/onboarding/domain/repositories/onboarding_repository.dart, features/quiz_builder/domain/repositories/quiz_builder_repository.dart, GoRouter, _appGateCubit, _authBloc (+8 more)

### Community 51 - "MyQuizzesBloc"
Cohesion: 0.32
Nodes (13): MyQuizzesBloc, MyQuizzesActivateRequested, MyQuizzesDeleteRequested, MyQuizzesEvent, MyQuizzesRefreshRequested, MyQuizzesStarted, props, quizId (+5 more)

### Community 52 - "chat_repository.dart"
Cohesion: 0.15
Nodes (12): ../entities/chat_message.dart, ../entities/chat_thread_detail.dart, ../entities/chat_thread_summary.dart, ChatRepositoryImpl, ChatRepository, fetchThreads, markThreadRead, sendMessage (+4 more)

### Community 53 - "location_picker_state.dart"
Cohesion: 0.11
Nodes (17): ../../domain/entities/place_suggestion.dart, actionFailure, canConfirm, copyWith, displayName, isComplete, isResolvingLocation, isSaving (+9 more)

### Community 54 - "_"
Cohesion: 0.12
Nodes (18): _, AppColors, AppColorSet, bezel, bg, border, dark, error (+10 more)

### Community 55 - "String?"
Cohesion: 0.11
Nodes (16): AuthProviderType, displayName, email, linkedProviders, photoUrl, props, provider, uid (+8 more)

### Community 56 - "quiz_builder_state.dart"
Cohesion: 0.11
Nodes (18): QuizDraft, actionFailure, canProceedFromCategoryList, canProceedFromCategorySelection, categories, copyWith, draft, focusedCategoryId (+10 more)

### Community 57 - "auth_repository.dart"
Cohesion: 0.11
Nodes (18): AppUser? get, ../entities/app_user.dart, ../entities/phone_verification_outcome.dart, authStateChanges, confirmPhoneSignIn, currentUser, discardHeldPhoneCredential, linkAppleToCurrentUser (+10 more)

### Community 58 - "photo_unlock_paywall_page.dart"
Cohesion: 0.22
Nodes (8): ../bloc/premium_event.dart, candidateDisplayName, createState, PhotoUnlockPaywallPage, _selectedIndex, ../../../../shared/widgets/app_loading_indicator.dart, ../widgets/paywall_benefit_row.dart, ../widgets/subscription_tier_picker.dart

### Community 59 - "auth_injector.dart"
Cohesion: 0.11
Nodes (17): data/repositories/auth_repository_impl.dart, ../../domain/repositories/auth_repository.dart, setupAuthInjector, AuthRepositoryImpl, AuthRepository, linkApple, linkGoogle, _repository (+9 more)

### Community 60 - "app_gate_cubit.dart"
Cohesion: 0.12
Nodes (16): features/auth/domain/entities/app_user.dart, AppGateState, AppGateStatus, _authBloc, _authSubscription, close, dismissAccountLinkPrompt, _handleAuthState (+8 more)

### Community 61 - "category_cache_service.dart"
Cohesion: 0.12
Nodes (16): Future, _categories, _categoriesLoading, _categoriesSub, _categoryFromDoc, _firestore, _loadCategories, _loadSeedQuestionDocs (+8 more)

### Community 62 - "app_bottom_nav_bar.dart"
Cohesion: 0.11
Nodes (17): activeColor, AppBottomNavBar, AppBottomNavItem, badgeCount, build, currentIndex, iconAsset, isPremium (+9 more)

### Community 63 - "browse_page.dart"
Cohesion: 0.06
Nodes (50): ../bloc/browse_bloc.dart, ../bloc/browse_event.dart, ../bloc/browse_state.dart, browse_event.dart, browse_state.dart, candidate_profile_preview_page.dart, BrowseBloc, _onAgeRangeChanged (+42 more)

### Community 64 - "../../l10n/generated/app_localizations.dart"
Cohesion: 0.25
Nodes (9): ../bloc/onboarding_bloc.dart, ../bloc/onboarding_event.dart, ../../domain/entities/gender.dart, ../../l10n/generated/app_localizations.dart, createState, dispose, initState, _nameController (+1 more)

### Community 65 - "location_repository_impl.dart"
Cohesion: 0.12
Nodes (15): Client, _authService, _coordinatesLabel, _firestore, getCurrentDeviceLocation, hasSavedLocation, _httpClient, _placesApiKey (+7 more)

### Community 66 - "ChatThreadBloc"
Cohesion: 0.28
Nodes (13): ChatThreadBloc, ChatThreadDetailReceived, ChatThreadEvent, ChatThreadMessagesReceived, ChatThreadSendRequested, ChatThreadStarted, ChatThreadUnmatchRequested, _ChatThreadView (+5 more)

### Community 67 - "onboarding_state.dart"
Cohesion: 0.13
Nodes (14): ../../domain/entities/onboarding_draft.dart, OnboardingDraft, actionFailure, canProceedFromCurrentStep, copyWith, currentStep, draft, isComplete (+6 more)

### Community 68 - "profile_event.dart"
Cohesion: 0.13
Nodes (14): File, birthday, drinking, file, gender, height, job, props (+6 more)

### Community 69 - "compilerOptions"
Cohesion: 0.13
Nodes (14): compilerOptions, esModuleInterop, lib, module, outDir, resolveJsonModule, rootDir, skipLibCheck (+6 more)

### Community 70 - "my_quizzes_bloc.dart"
Cohesion: 0.25
Nodes (7): ../../domain/repositories/my_quizzes_repository.dart, _onActivateRequested, _onDeleteRequested, _onLoad, _repository, my_quizzes_event.dart, my_quizzes_state.dart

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

### Community 75 - "dart:async"
Cohesion: 0.29
Nodes (6): ChangeNotifier, dart:async, dispose, GoRouterRefreshStream, _subscription, StreamSubscription

### Community 76 - "profile_bloc.dart"
Cohesion: 0.12
Nodes (15): _onBirthdayChanged, _onDeleteAccountRequested, _onExtendedInfoChanged, _onGenderChanged, _onPhotoPicked, _onPhotoRemoved, _onSignOutRequested, _onStarted (+7 more)

### Community 77 - "auth_flow_bloc.dart"
Cohesion: 0.11
Nodes (18): auth_flow_event.dart, auth_flow_state.dart, ../../domain/entities/phone_verification_outcome.dart, _handlePhoneVerified, _isOrphanFailure, _onAccountCreationConfirmed, _onAccountCreationDeclined, _onAppleSignInRequested (+10 more)

### Community 78 - "chat_thread_bloc.dart"
Cohesion: 0.14
Nodes (13): chat_thread_event.dart, chat_thread_state.dart, _attemptId, _authService, close, _detailSubscription, _messagesSubscription, _onDetailReceived (+5 more)

### Community 80 - "quiz_builder_repository.dart"
Cohesion: 0.15
Nodes (12): ../entities/category.dart, ../entities/quiz_draft.dart, ../entities/seed_question_suggestion.dart, QuizBuilderRepositoryImpl, fetchCategories, fetchSeedSuggestions, fetchSubcategories, hasActiveQuiz (+4 more)

### Community 81 - "extended_info_step.dart"
Cohesion: 0.15
Nodes (13): ../extended_info_labels.dart, build, createState, dispose, _emit, ExtendedInfoStep, _ExtendedInfoStepState, _heightController (+5 more)

### Community 82 - "root_shell_page.dart"
Cohesion: 0.17
Nodes (12): ../../../features/chat/domain/entities/chat_thread_summary.dart, ../../../features/chat/domain/repositories/chat_repository.dart, build, createState, _isPremiumStream, navigationShell, RootShellPage, _RootShellPageState (+4 more)

### Community 83 - "onboarding_bloc.dart"
Cohesion: 0.15
Nodes (12): _onBasicInfoChanged, _onExtendedInfoChanged, _onPhotoCleared, _onPhotoPicked, _onPhotosReordered, _onPreferencesChanged, _onStepBack, _onStepNext (+4 more)

### Community 84 - "_"
Cohesion: 0.15
Nodes (14): _, categories, chats, constants, databaseId, feedbacks, FirestorePaths, instance (+6 more)

### Community 85 - "my_quizzes_state.dart"
Cohesion: 0.17
Nodes (11): ../../domain/entities/my_quiz_summary.dart, actionFailure, busyQuizId, canAddMore, copyWith, failure, isLoading, MyQuizzesState (+3 more)

### Community 86 - "location_repository.dart"
Cohesion: 0.17
Nodes (11): ../entities/picked_location.dart, ../entities/place_suggestion.dart, LocationRepositoryImpl, getCurrentDeviceLocation, hasSavedLocation, LocationRepository, resolvePlace, reverseGeocode (+3 more)

### Community 87 - "splash_page.dart"
Cohesion: 0.18
Nodes (11): ../../../features/auth/presentation/bloc/auth_bloc.dart, ../../../features/auth/presentation/bloc/auth_state.dart, ../../../features/profile/domain/repositories/profile_repository.dart, build, createState, _precached, _precacheOwnPhotos, SplashPage (+3 more)

### Community 88 - "premium_status_builder.dart"
Cohesion: 0.18
Nodes (11): ../../features/premium/domain/entities/premium_status.dart, ../../features/premium/domain/repositories/premium_repository.dart, build, createState, dispose, initState, _isPremium, PremiumStatusBuilder (+3 more)

### Community 89 - "../../core/error/failure.dart"
Cohesion: 0.10
Nodes (21): ../../core/error/failure.dart, ../../domain/entities/app_user.dart, _, authenticated, authenticating, AuthState, AuthStatus, failure (+13 more)

### Community 90 - "chat_thread_state.dart"
Cohesion: 0.14
Nodes (13): actionFailure, ChatThreadState, copyWith, detail, isLoadingDetail, isSending, isUnmatched, isUnmatching (+5 more)

### Community 91 - "photos_step.dart"
Cohesion: 0.18
Nodes (11): OnboardingPhotoCleared, build, index, isMain, isUploading, onTap, _PhotoSlot, _reorder (+3 more)

### Community 92 - "retry_paywall_page.dart"
Cohesion: 0.14
Nodes (13): createState, _openRetryCredits, questionCount, RetryPaywallPage, _RetryPaywallView, score, _selectedIndex, targetDisplayName (+5 more)

### Community 93 - "quiz_builder_bloc.dart"
Cohesion: 0.12
Nodes (16): _onCategoryFocused, _onCategoryRemoved, _onCategoryToggled, _onPublishRequested, _onQuestionAdded, _onQuestionRemoved, _onQuestionUpdated, _onSeedSuggestionsRequested (+8 more)

### Community 94 - "SettingsCubit"
Cohesion: 0.33
Nodes (6): QuizmeetApp, _QuizmeetAppState, _LanguageChips, _ThemeModeChips, SettingsCubit, SettingsState

### Community 95 - "bool get"
Cohesion: 0.18
Nodes (10): bool get, dailySolveCount, dailySolveResetAt, extraQuizCredits, extraRetryCredits, isBlockedFromSolving, isPremium, kFreeDailySolveLimit (+2 more)

### Community 96 - "quiz_solve_repository_impl.dart"
Cohesion: 0.08
Nodes (27): dart:math, data/repositories/quiz_solve_repository_impl.dart, ../../domain/entities/quiz_attempt_result.dart, ../../domain/entities/quiz_question.dart, ../../domain/entities/quiz_to_solve.dart, ../../domain/entities/submitted_answer.dart, domain/repositories/quiz_solve_repository.dart, FirebaseFunctions (+19 more)

### Community 97 - "premium_repository.dart"
Cohesion: 0.18
Nodes (10): ../entities/premium_status.dart, ../entities/purchasable_plan.dart, fetchQuizCreditPlans, fetchRetryCreditPlans, fetchStatus, fetchSubscriptionPlans, purchase, restorePurchases (+2 more)

### Community 98 - "main.dart"
Cohesion: 0.15
Nodes (12): app.dart, ../core/error/error_reporter.dart, dart:ui, data/repositories/premium_repository_impl.dart, ../../domain/repositories/premium_repository.dart, firebase_options.dart, setupPremiumInjector, main (+4 more)

### Community 99 - "OnboardingBloc"
Cohesion: 0.25
Nodes (14): OnboardingBloc, OnboardingBasicInfoChanged, OnboardingEvent, OnboardingExtendedInfoChanged, OnboardingPhotoPicked, OnboardingPhotosReordered, OnboardingPreferencesChanged, BasicInfoStep (+6 more)

### Community 100 - "landing_step.dart"
Cohesion: 0.17
Nodes (12): createState, dispose, initState, _LegalNotice, _LegalNoticeState, _openLegalPage, _privacyRecognizer, _termsRecognizer (+4 more)

### Community 101 - "FadePageRoute"
Cohesion: 0.40
Nodes (5): FadePageRoute, _handleSolveQuizTap, build, build, PageRouteBuilder

### Community 102 - "../../../../shared/widgets/app_primary_button.dart"
Cohesion: 0.21
Nodes (11): AuthFlowOtpCodeChanged, AuthFlowVerifyCodeRequested, build, _codeController, createState, dispose, initState, OtpEntryStep (+3 more)

### Community 103 - "Failure"
Cohesion: 0.31
Nodes (9): BusinessRuleFailure, code, Failure, message, NetworkFailure, NotFoundFailure, PermissionFailure, props (+1 more)

### Community 104 - "subscription_tier_picker.dart"
Cohesion: 0.20
Nodes (9): _badgeFor, build, onSelect, plans, selectedIndex, SubscriptionTierPicker, _titleFor, plan_tile.dart (+1 more)

### Community 105 - "quiz_to_solve.dart"
Cohesion: 0.20
Nodes (9): props, questions, quizId, QuizToSolve, targetDisplayName, targetId, targetMainPhotoUrl, threshold (+1 more)

### Community 106 - "chat_list_state.dart"
Cohesion: 0.17
Nodes (11): ../../domain/entities/chat_bucket.dart, ChatListState, copyWith, failure, firstTouch, firstTouchPending, incomingFirstTouch, isLoading (+3 more)

### Community 107 - "phone_entry_step.dart"
Cohesion: 0.22
Nodes (10): AuthFlowSendCodeRequested, build, createState, dispose, initState, _phoneController, PhoneEntryStep, _PhoneEntryStepState (+2 more)

### Community 108 - "my_quizzes_repository_impl.dart"
Cohesion: 0.09
Nodes (24): auth_service.dart, ../../core/error/friendly_error.dart, ../domain/repositories/moderation_repository.dart, FirebaseFirestore, firestore_paths.dart, activateQuiz, _authService, deleteQuiz (+16 more)

### Community 109 - "result.dart"
Cohesion: 0.29
Nodes (8): ../error/failure.dart, Err, failure, Ok, Result, value, R, T

### Community 110 - "plan_tile.dart"
Cohesion: 0.22
Nodes (8): ../../domain/entities/purchasable_plan.dart, badge, build, onTap, plan, PlanTile, selected, title

### Community 111 - "premium_app_bar.dart"
Cohesion: 0.22
Nodes (8): actions, build, isPremium, preferredSize, PremiumAppBar, title, PreferredSizeWidget, Size get

### Community 112 - "quiz_builder_page.dart"
Cohesion: 0.18
Nodes (10): QuizBuilderState, editingQuizId, onPublished, QuizBuilderPage, state, _subtitleFor, _titleFor, ../widgets/category_list_step.dart (+2 more)

### Community 113 - "app_card.dart"
Cohesion: 0.22
Nodes (8): BorderRadius?, EdgeInsetsGeometry, AppCard, borderRadius, build, child, onTap, padding

### Community 114 - "AppLocalizations"
Cohesion: 0.40
Nodes (6): AppLocalizations, _AppLocalizationsDelegate, AppLocalizationsEn, of, AppLocalizationsTr, LocalizationsDelegate

### Community 115 - "RevenueCat (IAP backend/SDK service)"
Cohesion: 0.40
Nodes (6): assets/paywall/ asset bundle declaration, purchases_flutter dependency (RevenueCat Flutter SDK, ^9.6.0), App Store Connect (iOS subscriptions/IAP + review), Bundle ID / package name com.softrick.quizmeet, Google Play Console (Android subscriptions/IAP + review), RevenueCat (IAP backend/SDK service)

### Community 116 - "DrinkingStatus"
Cohesion: 0.40
Nodes (4): DrinkingStatus, RelationshipGoal, SmokingStatus, ZodiacSign

### Community 117 - "package:flutter_bloc/flutter_bloc.dart"
Cohesion: 0.18
Nodes (15): Bloc, chat_list_event.dart, chat_list_state.dart, ../../domain/entities/chat_thread_summary.dart, ChatListBloc, _onRefresh, _onStarted, _repository (+7 more)

### Community 118 - "_"
Cohesion: 0.50
Nodes (5): error_reporter.dart, failure.dart, _, FriendlyError, from

### Community 119 - "Iterable"
Cohesion: 0.40
Nodes (4): Iterable, firstOrNull, IterableFirstOrNull, _FirstOrNullSafe

### Community 120 - "premium_bloc.dart"
Cohesion: 0.15
Nodes (14): _afterPurchaseFailure, _onPurchaseRequested, _onRestoreRequested, _onRetryCreditPurchaseRequested, _onStarted, _repository, plan, PremiumEvent (+6 more)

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

### Community 127 - "app_avatar.dart"
Cohesion: 0.13
Nodes (13): AppAvatar, build, child, label, size, AppLoadingIndicator, AppLoadingOverlay, build (+5 more)

### Community 157 - "onboarding_page.dart"
Cohesion: 0.18
Nodes (12): app_gate_cubit.dart, ../bloc/onboarding_state.dart, OnboardingStepBackRequested, OnboardingStepNextRequested, build, OnboardingPage, _OnboardingView, _titleFor (+4 more)

### Community 160 - "quiz_builder_repository_impl.dart"
Cohesion: 0.15
Nodes (12): ../category_cache_service.dart, ../../domain/entities/seed_question_suggestion.dart, _authService, _categoryCache, fetchCategories, fetchSeedSuggestions, fetchSubcategories, _firestore (+4 more)

### Community 161 - "purchases_service.dart"
Cohesion: 0.17
Nodes (11): _apiKey, configure, _configured, getOfferings, isUserCancelled, logIn, logOut, purchasePackage (+3 more)

### Community 162 - "storage_service.dart"
Cohesion: 0.22
Nodes (8): dart:isolate, FirebaseStorage, _processImageInIsolate, _storage, uploadUserPhoto, package:firebase_storage/firebase_storage.dart, package:flutter_image_compress/flutter_image_compress.dart, package:path_provider/path_provider.dart

### Community 163 - "plan_option_card.dart"
Cohesion: 0.22
Nodes (8): badge, build, highlighted, onTap, plan, PlanOptionCard, subtitle, title

### Community 164 - "PremiumRepository"
Cohesion: 0.25
Nodes (8): iOS Launch Screen Assets customization instructions, PremiumRepositoryImpl, PremiumRepository, triviameet project manifest ("TriviaMeet - quiz-based matching, not swiping"), RevenueCat Entitlement "TriviaMeet Premium", RevenueCat Offering "premium" (Monthly/Six Month/Annual packages), RevenueCat Offering "quiz_credit" (quiz_credit_1/5/10 custom packages), RevenueCat Offering "retry_credit" (retry_credit_1/5/10 custom packages)

### Community 165 - "QuizBuilderCategoryToggled"
Cohesion: 0.29
Nodes (7): QuizBuilderCategoryToggled, CategoryListStep, CategorySelectionStep, CategorySelectionStep onboarding copy (2 draft variants: original + Gemini), CategoryListStep onboarding copy (2 draft variants: original + Gemini), Gemini-revised copy variant (AI rewrite of original step copy, marked by "Gemini" heading), ThresholdReviewStep onboarding copy (2 draft variants: original + Gemini)

### Community 166 - "purchasable_plan.dart"
Cohesion: 0.25
Nodes (7): identifier, period, PlanPeriod, priceString, props, PurchasablePlan, quantity

### Community 167 - "app_secondary_button.dart"
Cohesion: 0.25
Nodes (7): AppSecondaryButton, build, isLoading, label, leading, onPressed, trailing

### Community 168 - "chat_thread_event.dart"
Cohesion: 0.29
Nodes (6): ../../domain/entities/chat_message.dart, ../../domain/entities/chat_thread_detail.dart, attemptId, props, result, text

### Community 169 - "VoidCallback?"
Cohesion: 0.29
Nodes (6): AppChip, build, label, onTap, selected, VoidCallback?

### Community 170 - "firebase_options.dart"
Cohesion: 0.33
Nodes (5): android, DefaultFirebaseOptions, ios, package:firebase_core/firebase_core.dart, static const FirebaseOptions

### Community 171 - "../../../core/utils/result.dart"
Cohesion: 0.09
Nodes (19): ../../../core/utils/result.dart, ../entities/browse_candidate.dart, ../entities/my_quiz_summary.dart, ../entities/quiz_attempt_result.dart, ../entities/quiz_to_solve.dart, ../entities/submitted_answer.dart, fetchCandidates, saveAgeRange (+11 more)

### Community 172 - "extended_info_labels.dart"
Cohesion: 0.40
Nodes (4): ../../domain/entities/extended_info_options.dart, relationshipGoalLabel, smokingLabel, zodiacSignLabel

## Knowledge Gaps
- **2256 isolated node(s):** `name`, `private`, `build`, `build:watch`, `serve` (+2251 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **30 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `AppLocalizations` connect `AppLocalizations` to `app_localizations.dart`, `quiz_solve_page.dart`?**
  _High betweenness centrality (0.065) - this node is a cross-community bridge._
- **Why does `AppLocalizationsTr` connect `AppLocalizations` to `app_localizations_tr.dart`?**
  _High betweenness centrality (0.030) - this node is a cross-community bridge._
- **Why does `AppLocalizationsEn` connect `AppLocalizations` to `app_localizations_en.dart`?**
  _High betweenness centrality (0.028) - this node is a cross-community bridge._
- **What connects `name`, `private`, `build` to the rest of the system?**
  _2256 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `app_localizations.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.006578947368421052 - nodes in this community are weakly interconnected._
- **Should `app_localizations_en.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.006872852233676976 - nodes in this community are weakly interconnected._
- **Should `app_localizations_tr.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.006872852233676976 - nodes in this community are weakly interconnected._