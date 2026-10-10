import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

/// Central Firestore collection/document path constants (spec §10), so
/// repositories never hardcode collection name strings.
class FirestorePaths {
  const FirestorePaths._();

  static const users = 'users';
  static const quizzes = 'quizzes';
  static const categories = 'categories';
  static const quizAttempts = 'quizAttempts';
  static const chats = 'chats';
  static const reports = 'reports';
  static const feedbacks = 'feedbacks';
  static const announcements = 'announcements';

  /// App-wide config/feature flags, one doc per logical area (e.g.
  /// `constants/quizSolve`) — read via [RemoteConfigService]. Admin/console
  /// managed; clients never write here.
  static const constants = 'constants';

  /// This project's actual Firestore database is a separately-named
  /// database called `default` (not the special, literal `(default)` one
  /// `FirebaseFirestore.instance` targets by default) — verified directly
  /// against the backend, since `(default)` doesn't exist for this project.
  /// Every repository should get its [FirebaseFirestore] through
  /// [instance] rather than `FirebaseFirestore.instance` so they all point
  /// at the database that actually has data.
  static const databaseId = 'default';

  static FirebaseFirestore get instance => FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: databaseId,
  );

  static DocumentReference<Map<String, dynamic>> userDoc(
    FirebaseFirestore firestore,
    String uid,
  ) => firestore.collection(users).doc(uid);
}
