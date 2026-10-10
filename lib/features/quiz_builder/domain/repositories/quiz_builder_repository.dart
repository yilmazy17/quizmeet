import '../../../../core/utils/result.dart';
import '../../../../shared/domain/quiz_language.dart';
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
    required QuizLanguage language,
  });

  /// Writes the quiz + its questions and makes it the user's active quiz.
  /// If `draft.editingQuizId` is set, updates that existing quiz doc in
  /// place instead of creating a new one. Returns the quiz id.
  Future<Result<String>> publishQuiz(QuizDraft draft);

  /// Loads an existing quiz's categories, questions (with their correct
  /// answers, readable by the owner) and threshold back into a [QuizDraft]
  /// for editing, tagged with `editingQuizId` so `publishQuiz` updates it
  /// in place.
  Future<Result<QuizDraft>> loadQuizForEdit(String quizId);

  /// Whether the user already has an active quiz — drives the app-level
  /// routing gate between quiz setup and the main app.
  Future<Result<bool>> hasActiveQuiz(String uid);
}
