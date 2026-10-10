import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/error/failure.dart';
import '../../core/error/friendly_error.dart';
import '../../core/utils/result.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_paths.dart';
import '../domain/moderation_types.dart';
import '../domain/repositories/moderation_repository.dart';

class ModerationRepositoryImpl implements ModerationRepository {
  ModerationRepositoryImpl({
    required AuthService authService,
    FirebaseFirestore? firestore,
  }) : _authService = authService,
       _firestore = firestore ?? FirestorePaths.instance;

  final AuthService _authService;
  final FirebaseFirestore _firestore;

  @override
  Future<Result<void>> createReport({
    required String reportedUserId,
    required ReportType type,
    required String reason,
    required ReportSource sourceScreen,
    String? chatId,
  }) async {
    try {
      final reporterUserId = _authService.currentUser?.uid;
      if (reporterUserId == null) {
        return const Err(PermissionFailure('sign-in-required'));
      }
      if (reporterUserId == reportedUserId) {
        return const Err(BusinessRuleFailure('cannot-report-self'));
      }
      final normalizedReason = reason.trim();
      if (normalizedReason.isEmpty || normalizedReason.length > 2000) {
        return const Err(BusinessRuleFailure('invalid-report-reason'));
      }

      await _firestore.collection(FirestorePaths.reports).add({
        'reportedUserId': reportedUserId,
        'reporterUserId': reporterUserId,
        'chatId': ?chatId,
        'reason': normalizedReason,
        'category': type.value,
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return const Ok(null);
    } catch (error, stackTrace) {
      return Err(
        FriendlyError.from(error, stackTrace, context: 'create-report'),
      );
    }
  }

  @override
  Future<Result<void>> createFeedback({
    required String message,
    required FeedbackType type,
  }) async {
    try {
      final userId = _authService.currentUser?.uid;
      if (userId == null) {
        return const Err(PermissionFailure('sign-in-required'));
      }
      final normalizedMessage = message.trim();
      if (normalizedMessage.length < 10 || normalizedMessage.length > 2000) {
        return const Err(BusinessRuleFailure('invalid-feedback-message'));
      }

      await _firestore.collection(FirestorePaths.feedbacks).add({
        'userId': userId,
        'message': normalizedMessage,
        'category': type.value,
        'status': 'open',
        'platform': Platform.isIOS ? 'ios' : 'android',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return const Ok(null);
    } catch (error, stackTrace) {
      return Err(
        FriendlyError.from(error, stackTrace, context: 'create-feedback'),
      );
    }
  }
}
