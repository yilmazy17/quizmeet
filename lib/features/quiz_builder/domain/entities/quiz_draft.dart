import 'package:equatable/equatable.dart';

import '../../../../shared/domain/quiz_language.dart';

/// A quiz must have at least this many interest+question slots to publish.
const kMinQuizQuestionCount = 5;

/// A quiz may have at most this many interest+question slots.
const kMaxQuizQuestionCount = 15;

/// A user may have at most this many quizzes at once (one active, the rest
/// inactive) — see My Quizzes' "create new"/"delete" flows.
const kMaxQuizzesPerOwner = 3;

/// The lowest passing threshold allowed for a quiz with [questionCount]
/// questions — a strict majority, so a quiz can never be trivially easy to
/// pass. Matches the product's fixed table (5→3, 6-7→4, 8-9→5, 10-12→6-7,
/// 13-15→7-8); the user can still raise it, just never lower it past this.
int minRecommendedThreshold(int questionCount) => (questionCount ~/ 2) + 1;

/// One of the category slots (5-15) chosen for a quiz. [subcategoryId] is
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
    this.questions = const [],
    this.threshold = 1,
    this.editingQuizId,
  });

  final QuizLanguage language;
  final List<QuizQuestionDraft> questions;
  final int threshold;

  /// Non-null when this draft is editing an already-published quiz in
  /// place (see My Quizzes' "Edit" action) rather than creating a new one —
  /// carries the existing quiz's doc id through to `publishQuiz` so it
  /// updates that doc instead of creating a fresh one.
  final String? editingQuizId;

  int get totalQuestionCount => questions.length;

  /// Each question is authored together with its own interest
  /// (category+subcategory) — see the interest+question combined flow —
  /// so the quiz's category list is just each question's category, in
  /// order. The same top-level category may appear more than once (e.g.
  /// two different subcategories of the same interest).
  List<QuizCategorySelection> get categorySelections => questions
      .map(
        (q) => QuizCategorySelection(
          categoryId: q.categoryId,
          subcategoryId: q.subcategoryId,
        ),
      )
      .toList();

  bool get hasMinimumQuestions => questions.length >= kMinQuizQuestionCount;

  bool get hasMaximumQuestions => questions.length >= kMaxQuizQuestionCount;

  QuizDraft copyWith({
    QuizLanguage? language,
    List<QuizQuestionDraft>? questions,
    int? threshold,
    String? editingQuizId,
  }) {
    return QuizDraft(
      language: language ?? this.language,
      questions: questions ?? this.questions,
      threshold: threshold ?? this.threshold,
      editingQuizId: editingQuizId ?? this.editingQuizId,
    );
  }

  @override
  List<Object?> get props => [language, questions, threshold, editingQuizId];
}
