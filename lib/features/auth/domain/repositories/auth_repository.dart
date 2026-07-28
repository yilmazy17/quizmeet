import '../../../../core/utils/result.dart';
import '../entities/app_user.dart';

/// BLoCs depend only on this interface, never on FirebaseAuth/GoogleSignIn
/// directly, so auth can be tested and swapped without touching UI code.
abstract class AuthRepository {
  /// Emits the current user (or null when signed out) on every auth change.
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  Future<Result<AppUser>> signInWithGoogle();

  Future<Result<AppUser>> signInWithApple();

  Future<Result<void>> signOut();
}
