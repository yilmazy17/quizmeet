import 'package:cloud_firestore/cloud_firestore.dart';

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

  static DocumentReference<Map<String, dynamic>> userDoc(FirebaseFirestore firestore, String uid) =>
      firestore.collection(users).doc(uid);
}
