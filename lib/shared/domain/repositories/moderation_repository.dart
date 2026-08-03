import '../../../core/utils/result.dart';
import '../moderation_types.dart';

abstract class ModerationRepository {
  Future<Result<void>> createReport({
    required String reportedUserId,
    required ReportType type,
    required String reason,
    required ReportSource sourceScreen,
    String? chatId,
  });

  Future<Result<void>> createFeedback({
    required String message,
    required FeedbackType type,
  });
}
