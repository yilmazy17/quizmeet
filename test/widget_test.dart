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
  @override
  Future<Result<bool>> checkOnboardingComplete(String uid) async => const Ok(false);

  @override
  Future<Result<void>> submitOnboarding(OnboardingDraft draft) async => const Ok(null);

  @override
  Future<Result<String>> uploadPhoto({required File file, required int slotIndex}) async =>
      throw UnimplementedError();
}

void main() {
  setUp(() {
    sl.registerFactory<AuthBloc>(() => AuthBloc(_FakeUnauthenticatedRepository()));
    sl.registerLazySingleton<OnboardingRepository>(() => _FakeOnboardingRepository());
    sl.registerFactory<OnboardingBloc>(() => OnboardingBloc(sl<OnboardingRepository>()));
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
}
