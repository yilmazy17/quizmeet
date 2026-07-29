import '../../../../core/utils/result.dart';
import '../entities/category.dart';
import '../entities/quiz_draft.dart';
import '../entities/seed_question_suggestion.dart';

abstract class QuizBuilderRepository {
  Future<Result<List<Category>>> fetchCategories();

  Future<Result<List<Subcategory>>> fetchSubcategories(String categoryId);

  /// Starting-point suggestions for this category/subcategory in the given
  /// language (empty if none seeded yet — the user just writes their own
  /// question from scratch in that case, or if no subcategory is picked,
  /// since seed questions are only indexed per-subcategory).
  Future<Result<List<SeedQuestionSuggestion>>> fetchSeedSuggestions({
    required String categoryId,
    String? subcategoryId,
    required String languageCode,
  });

  /// Writes the quiz + its questions and makes it the user's active quiz.
  /// Returns the new quiz id.
  Future<Result<String>> publishQuiz(QuizDraft draft);

  /// Whether the user already has an active quiz — drives the app-level
  /// routing gate between quiz setup and the main app.
  Future<Result<bool>> hasActiveQuiz(String uid);
}
