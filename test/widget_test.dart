import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:triviameet/app.dart';
import 'package:triviameet/core/di/injector.dart';
import 'package:triviameet/core/utils/result.dart';
import 'package:triviameet/features/auth/domain/entities/app_user.dart';
import 'package:triviameet/features/auth/domain/repositories/auth_repository.dart';
import 'package:triviameet/features/auth/domain/entities/phone_verification_outcome.dart';
import 'package:triviameet/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:triviameet/features/auth/presentation/bloc/auth_flow_bloc.dart';
import 'package:triviameet/features/auth/presentation/pages/auth_flow_page.dart';
import 'package:triviameet/features/location/domain/entities/picked_location.dart';
import 'package:triviameet/features/location/domain/entities/place_suggestion.dart';
import 'package:triviameet/features/location/domain/repositories/location_repository.dart';
import 'package:triviameet/features/onboarding/domain/entities/gender.dart';
import 'package:triviameet/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:triviameet/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:triviameet/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:triviameet/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:triviameet/features/profile/domain/entities/profile.dart';
import 'package:triviameet/features/profile/domain/repositories/profile_repository.dart';
import 'package:triviameet/features/quiz_builder/domain/entities/category.dart';
import 'package:triviameet/features/quiz_builder/domain/entities/quiz_draft.dart';
import 'package:triviameet/features/quiz_builder/domain/entities/seed_question_suggestion.dart';
import 'package:triviameet/features/quiz_builder/domain/repositories/quiz_builder_repository.dart';
import 'package:triviameet/features/quiz_builder/presentation/bloc/quiz_builder_bloc.dart';
import 'package:triviameet/features/quiz_builder/presentation/pages/quiz_builder_page.dart';
import 'package:triviameet/services/purchases_service.dart';
import 'package:triviameet/services/settings_service.dart';
import 'package:triviameet/shared/domain/quiz_language.dart';
import 'package:triviameet/shared/domain/user_photo.dart';

class _FakeUnauthenticatedRepository implements AuthRepository {
  @override
  Stream<AppUser?> authStateChanges() => Stream.value(null);

  @override
  AppUser? get currentUser => null;

  @override
  Future<Result<AppUser>> signInWithGoogle() async =>
      throw UnimplementedError();

  @override
  Future<Result<AppUser>> signInWithApple() async => throw UnimplementedError();

  @override
  Future<Result<AppUser>> linkGoogleToCurrentUser() async =>
      throw UnimplementedError();

  @override
  Future<Result<AppUser>> linkAppleToCurrentUser() async =>
      throw UnimplementedError();

  @override
  Future<Result<AppUser>> unlinkGoogleFromCurrentUser() async =>
      throw UnimplementedError();

  @override
  Future<Result<AppUser>> unlinkAppleFromCurrentUser() async =>
      throw UnimplementedError();

  @override
  Future<Result<void>> sendPhoneCode(String phoneNumber) async =>
      throw UnimplementedError();

  @override
  Future<Result<PhoneVerificationOutcome>> verifyPhoneCode(
    String smsCode,
  ) async => throw UnimplementedError();

  @override
  Future<Result<PhoneVerificationOutcome>> retryHeldPhoneCredential() async =>
      throw UnimplementedError();

  @override
  void discardHeldPhoneCredential() {}

  @override
  void confirmPhoneSignIn() {}

  @override
  Future<Result<void>> signOut() async => const Ok(null);

  @override
  Future<bool> validateSession() async => true;
}

const _fakeUser = AppUser(uid: 'test-uid', provider: AuthProviderType.google);

class _FakeAuthenticatedRepository implements AuthRepository {
  @override
  Stream<AppUser?> authStateChanges() => Stream.value(_fakeUser);

  @override
  AppUser? get currentUser => _fakeUser;

  @override
  Future<Result<AppUser>> signInWithGoogle() async =>
      throw UnimplementedError();

  @override
  Future<Result<AppUser>> signInWithApple() async => throw UnimplementedError();

  @override
  Future<Result<AppUser>> linkGoogleToCurrentUser() async =>
      throw UnimplementedError();

  @override
  Future<Result<AppUser>> linkAppleToCurrentUser() async =>
      throw UnimplementedError();

  @override
  Future<Result<AppUser>> unlinkGoogleFromCurrentUser() async =>
      throw UnimplementedError();

  @override
  Future<Result<AppUser>> unlinkAppleFromCurrentUser() async =>
      throw UnimplementedError();

  @override
  Future<Result<void>> sendPhoneCode(String phoneNumber) async =>
      throw UnimplementedError();

  @override
  Future<Result<PhoneVerificationOutcome>> verifyPhoneCode(
    String smsCode,
  ) async => throw UnimplementedError();

  @override
  Future<Result<PhoneVerificationOutcome>> retryHeldPhoneCredential() async =>
      throw UnimplementedError();

  @override
  void discardHeldPhoneCredential() {}

  @override
  void confirmPhoneSignIn() {}

  @override
  Future<Result<void>> signOut() async => const Ok(null);

  @override
  Future<bool> validateSession() async => true;
}

class _FakeOnboardingRepository implements OnboardingRepository {
  final bool complete;
  const _FakeOnboardingRepository({this.complete = false});

  @override
  Future<Result<bool>> checkOnboardingComplete(String uid) async =>
      Ok(complete);

  @override
  Future<Result<void>> submitOnboarding(OnboardingDraft draft) async =>
      const Ok(null);

  @override
  Future<Result<UserPhoto>> uploadPhoto({
    required File file,
    required int slotIndex,
  }) async => throw UnimplementedError();
}

class _FakeLocationRepository implements LocationRepository {
  final bool hasLocation;
  const _FakeLocationRepository({this.hasLocation = true});

  @override
  Future<Result<bool>> hasSavedLocation(String uid) async => Ok(hasLocation);

  @override
  Future<Result<PickedLocation>> getCurrentDeviceLocation() async =>
      throw UnimplementedError();

  @override
  Future<Result<String>> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async => throw UnimplementedError();

  @override
  Future<Result<List<PlaceSuggestion>>> searchPlaces(String query) async =>
      throw UnimplementedError();

  @override
  Future<Result<PickedLocation>> resolvePlace(String placeId) async =>
      throw UnimplementedError();

  @override
  Future<Result<void>> saveLocation(PickedLocation location) async =>
      throw UnimplementedError();
}

class _FakeQuizBuilderRepository implements QuizBuilderRepository {
  @override
  Future<Result<bool>> hasActiveQuiz(String uid) async => const Ok(false);

  @override
  Future<Result<List<Category>>> fetchCategories() async => const Ok([]);

  @override
  Future<Result<List<Subcategory>>> fetchSubcategories(
    String categoryId,
  ) async => const Ok([]);

  @override
  Future<Result<List<SeedQuestionSuggestion>>> fetchSeedSuggestions({
    required String categoryId,
    String? subcategoryId,
    required QuizLanguage language,
  }) async => const Ok([]);

  @override
  Future<Result<String>> publishQuiz(QuizDraft draft) async =>
      const Ok('quiz-id');

  @override
  Future<Result<QuizDraft>> loadQuizForEdit(String quizId) async =>
      const Ok(QuizDraft());
}

class _FakeProfileRepository implements ProfileRepository {
  @override
  Stream<Result<Profile>> watchProfile() => Stream.fromFuture(fetchProfile());

  @override
  Future<Result<Profile>> fetchProfile() async => const Ok(
    Profile(
      name: '',
      birthday: null,
      gender: null,
      photos: [null, null, null, null, null],
      extendedInfo: ExtendedInfoDraft(),
      locationDisplayName: null,
    ),
  );

  @override
  Future<Result<void>> updateBirthday(DateTime birthday) async =>
      throw UnimplementedError();

  @override
  Future<Result<void>> updateGender(Gender gender) async =>
      throw UnimplementedError();

  @override
  Future<Result<void>> updateExtendedInfo(ExtendedInfoDraft info) async =>
      throw UnimplementedError();

  @override
  Future<Result<UserPhoto>> uploadPhoto({
    required File file,
    required int slotIndex,
  }) async => throw UnimplementedError();

  @override
  Future<Result<List<UserPhoto?>>> updatePhotos(
    List<UserPhoto?> photos,
  ) async => throw UnimplementedError();

  @override
  Future<Result<void>> signOut() async => throw UnimplementedError();

  @override
  Future<Result<void>> deleteAccount() async => throw UnimplementedError();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    sl.registerLazySingleton<SettingsService>(() => SettingsService(prefs));
    sl.registerLazySingleton<ProfileRepository>(() => _FakeProfileRepository());
    sl.registerFactory<AuthBloc>(
      () => AuthBloc(_FakeUnauthenticatedRepository(), PurchasesService()),
    );
    sl.registerFactory<AuthFlowBloc>(
      () => AuthFlowBloc(_FakeUnauthenticatedRepository()),
    );
    sl.registerLazySingleton<OnboardingRepository>(
      () => const _FakeOnboardingRepository(),
    );
    sl.registerFactory<OnboardingBloc>(
      () => OnboardingBloc(sl<OnboardingRepository>()),
    );
    sl.registerLazySingleton<LocationRepository>(
      () => const _FakeLocationRepository(),
    );
    sl.registerLazySingleton<QuizBuilderRepository>(
      () => _FakeQuizBuilderRepository(),
    );
    sl.registerFactory<QuizBuilderBloc>(
      () => QuizBuilderBloc(sl<QuizBuilderRepository>()),
    );
  });

  tearDown(() => sl.reset());

  testWidgets('Unauthenticated boot lands on the sign-in screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const QuizmeetApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(AuthFlowPage), findsOneWidget);
  });

  testWidgets('Authenticated but incomplete profile lands on onboarding', (
    WidgetTester tester,
  ) async {
    sl.unregister<AuthBloc>();
    sl.registerFactory<AuthBloc>(
      () => AuthBloc(_FakeAuthenticatedRepository(), PurchasesService()),
    );

    await tester.pumpWidget(const QuizmeetApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(OnboardingPage), findsOneWidget);
  });

  testWidgets('Onboarded but no active quiz lands on quiz builder', (
    WidgetTester tester,
  ) async {
    sl.unregister<AuthBloc>();
    sl.registerFactory<AuthBloc>(
      () => AuthBloc(_FakeAuthenticatedRepository(), PurchasesService()),
    );
    sl.unregister<OnboardingRepository>();
    sl.registerLazySingleton<OnboardingRepository>(
      () => const _FakeOnboardingRepository(complete: true),
    );

    await tester.pumpWidget(const QuizmeetApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(QuizBuilderPage), findsOneWidget);
  });
}
