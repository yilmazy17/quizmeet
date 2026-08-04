import 'package:equatable/equatable.dart';

import '../../../../shared/domain/quiz_language.dart';

const kQuizCategoryCount = 5;

/// A user may have at most this many quizzes at once (one active, the rest
/// inactive) — see My Quizzes' "create new"/"delete" flows.
const kMaxQuizzesPerOwner = 3;

/// One of the 5 category slots chosen for a quiz. [subcategoryId] is
/// optional — a category can be picked without narrowing to a subcategory.
class QuizCategorySelection extends Equatable {
  const QuizCategorySelection({required this.categoryId, this.subcategoryId});

  final String categoryId;
  final String? subcategoryId;

  QuizCategorySelection copyWith({
    String? subcategoryId,
    bool clearSubcategory = false,
  }) {
    return QuizCategorySelection(
      categoryId: categoryId,
      subcategoryId: clearSubcategory
          ? null
          : (subcategoryId ?? this.subcategoryId),
    );
  }

  @override
  List<Object?> get props => [categoryId, subcategoryId];
}

/// A question belonging to a quiz being drafted. A category can have more
/// than one of these (minimum 1, no fixed maximum) — see
/// QUIZMEET_PROJECT_SPEC.md §3.1 amendment.
class QuizQuestionDraft extends Equatable {
  const QuizQuestionDraft({
    required this.localId,
    required this.categoryId,
    this.subcategoryId,
    required this.questionText,
    required this.options,
    required this.correctOptionIndex,
  });

  /// Client-generated id used only to identify this draft question locally
  /// before it's written to Firestore (which assigns its own doc id).
  final String localId;
  final String categoryId;
  final String? subcategoryId;
  final String questionText;
  final List<String> options;
  final int correctOptionIndex;

  @override
  List<Object?> get props => [
    localId,
    categoryId,
    subcategoryId,
    questionText,
    options,
    correctOptionIndex,
  ];
}

class QuizDraft extends Equatable {
  const QuizDraft({
    this.language = QuizLanguage.turkish,
    this.categorySelections = const [],
    this.questions = const [],
    this.threshold = 1,
    this.editingQuizId,
  });

  final QuizLanguage language;
  final List<QuizCategorySelection> categorySelections;
  final List<QuizQuestionDraft> questions;
  final int threshold;

  /// Non-null when this draft is editing an already-published quiz in
  /// place (see My Quizzes' "Edit" action) rather than creating a new one —
  /// carries the existing quiz's doc id through to `publishQuiz` so it
  /// updates that doc instead of creating a fresh one.
  final String? editingQuizId;

  int get totalQuestionCount => questions.length;

  bool get hasAllCategorySelected =>
      categorySelections.length == kQuizCategoryCount;

  int questionCountFor(String categoryId) =>
      questions.where((q) => q.categoryId == categoryId).length;

  bool get everyCategoryHasAtLeastOneQuestion =>
      hasAllCategorySelected &&
      categorySelections.every((c) => questionCountFor(c.categoryId) > 0);

  QuizDraft copyWith({
    QuizLanguage? language,
    List<QuizCategorySelection>? categorySelections,
    List<QuizQuestionDraft>? questions,
    int? threshold,
    String? editingQuizId,
  }) {
    return QuizDraft(
      language: language ?? this.language,
      categorySelections: categorySelections ?? this.categorySelections,
      questions: questions ?? this.questions,
      threshold: threshold ?? this.threshold,
      editingQuizId: editingQuizId ?? this.editingQuizId,
    );
  }

  @override
  List<Object?> get props => [
    language,
    categorySelections,
    questions,
    threshold,
    editingQuizId,
  ];
}
