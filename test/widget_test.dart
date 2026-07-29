import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:quizmeet/app.dart';
import 'package:quizmeet/core/di/injector.dart';
import 'package:quizmeet/core/utils/result.dart';
import 'package:quizmeet/features/auth/domain/entities/app_user.dart';
import 'package:quizmeet/features/auth/domain/repositories/auth_repository.dart';
import 'package:quizmeet/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:quizmeet/features/auth/presentation/pages/sign_in_page.dart';
import 'package:quizmeet/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:quizmeet/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:quizmeet/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:quizmeet/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:quizmeet/features/quiz_builder/domain/entities/category.dart';
import 'package:quizmeet/features/quiz_builder/domain/entities/quiz_draft.dart';
import 'package:quizmeet/features/quiz_builder/domain/entities/seed_question_suggestion.dart';
import 'package:quizmeet/features/quiz_builder/domain/repositories/quiz_builder_repository.dart';
import 'package:quizmeet/features/quiz_builder/presentation/bloc/quiz_builder_bloc.dart';
import 'package:quizmeet/features/quiz_builder/presentation/pages/quiz_builder_page.dart';

class _FakeUnauthenticatedRepository implements AuthRepository {
  @override
  Stream<AppUser?> authStateChanges() => Stream.value(null);

  @override
  AppUser? get currentUser => null;

  @override
  Future<Result<AppUser>> signInWithGoogle() async => throw UnimplementedError();

  @override
  Future<Result<AppUser>> signInWithApple() async => throw UnimplementedError();

  @override
  Future<Result<void>> signOut() async => const Ok(null);
}

const _fakeUser = AppUser(uid: 'test-uid', provider: AuthProviderType.google);

class _FakeAuthenticatedRepository implements AuthRepository {
  @override
  Stream<AppUser?> authStateChanges() => Stream.value(_fakeUser);

  @override
  AppUser? get currentUser => _fakeUser;

  @override
  Future<Result<AppUser>> signInWithGoogle() async => throw UnimplementedError();

  @override
  Future<Result<AppUser>> signInWithApple() async => throw UnimplementedError();

  @override
  Future<Result<void>> signOut() async => const Ok(null);
}

class _FakeOnboardingRepository implements OnboardingRepository {
  final bool complete;
  const _FakeOnboardingRepository({this.complete = false});

  @override
  Future<Result<bool>> checkOnboardingComplete(String uid) async => Ok(complete);

  @override
  Future<Result<void>> submitOnboarding(OnboardingDraft draft) async => const Ok(null);

  @override
  Future<Result<String>> uploadPhoto({required File file, required int slotIndex}) async =>
      throw UnimplementedError();
}

class _FakeQuizBuilderRepository implements QuizBuilderRepository {
  @override
  Future<Result<bool>> hasActiveQuiz(String uid) async => const Ok(false);

  @override
  Future<Result<List<Category>>> fetchCategories() async => const Ok([]);

  @override
  Future<Result<List<Subcategory>>> fetchSubcategories(String categoryId) async => const Ok([]);

  @override
  Future<Result<List<SeedQuestionSuggestion>>> fetchSeedSuggestions({
    required String categoryId,
    String? subcategoryId,
    required String languageCode,
  }) async =>
      const Ok([]);

  @override
  Future<Result<String>> publishQuiz(QuizDraft draft) async => const Ok('quiz-id');
}

void main() {
  setUp(() {
    sl.registerFactory<AuthBloc>(() => AuthBloc(_FakeUnauthenticatedRepository()));
    sl.registerLazySingleton<OnboardingRepository>(() => const _FakeOnboardingRepository());
    sl.registerFactory<OnboardingBloc>(() => OnboardingBloc(sl<OnboardingRepository>()));
    sl.registerLazySingleton<QuizBuilderRepository>(() => _FakeQuizBuilderRepository());
    sl.registerFactory<QuizBuilderBloc>(() => QuizBuilderBloc(sl<QuizBuilderRepository>()));
  });

  tearDown(() => sl.reset());

  testWidgets('Unauthenticated boot lands on the sign-in screen', (WidgetTester tester) async {
    await tester.pumpWidget(const QuizmeetApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(SignInPage), findsOneWidget);
  });

  testWidgets('Authenticated but incomplete profile lands on onboarding', (WidgetTester tester) async {
    sl.unregister<AuthBloc>();
    sl.registerFactory<AuthBloc>(() => AuthBloc(_FakeAuthenticatedRepository()));

    await tester.pumpWidget(const QuizmeetApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(OnboardingPage), findsOneWidget);
  });

  testWidgets('Onboarded but no active quiz lands on quiz builder', (WidgetTester tester) async {
    sl.unregister<AuthBloc>();
    sl.registerFactory<AuthBloc>(() => AuthBloc(_FakeAuthenticatedRepository()));
    sl.unregister<OnboardingRepository>();
    sl.registerLazySingleton<OnboardingRepository>(() => const _FakeOnboardingRepository(complete: true));

    await tester.pumpWidget(const QuizmeetApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(QuizBuilderPage), findsOneWidget);
  });
}
