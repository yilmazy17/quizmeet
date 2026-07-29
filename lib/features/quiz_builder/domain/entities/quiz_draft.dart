import 'package:equatable/equatable.dart';

const kQuizCategoryCount = 5;

/// One of the 5 category slots chosen for a quiz. [subcategoryId] is
/// optional — a category can be picked without narrowing to a subcategory.
class QuizCategorySelection extends Equatable {
  const QuizCategorySelection({required this.categoryId, this.subcategoryId});

  final String categoryId;
  final String? subcategoryId;

  QuizCategorySelection copyWith({String? subcategoryId, bool clearSubcategory = false}) {
    return QuizCategorySelection(
      categoryId: categoryId,
      subcategoryId: clearSubcategory ? null : (subcategoryId ?? this.subcategoryId),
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
  List<Object?> get props => [localId, categoryId, subcategoryId, questionText, options, correctOptionIndex];
}

class QuizDraft extends Equatable {
  const QuizDraft({
    this.categorySelections = const [],
    this.questions = const [],
    this.threshold = 1,
  });

  final List<QuizCategorySelection> categorySelections;
  final List<QuizQuestionDraft> questions;
  final int threshold;

  int get totalQuestionCount => questions.length;

  bool get hasAllCategorySelected => categorySelections.length == kQuizCategoryCount;

  int questionCountFor(String categoryId) => questions.where((q) => q.categoryId == categoryId).length;

  bool get everyCategoryHasAtLeastOneQuestion =>
      hasAllCategorySelected && categorySelections.every((c) => questionCountFor(c.categoryId) > 0);

  QuizDraft copyWith({
    List<QuizCategorySelection>? categorySelections,
    List<QuizQuestionDraft>? questions,
    int? threshold,
  }) {
    return QuizDraft(
      categorySelections: categorySelections ?? this.categorySelections,
      questions: questions ?? this.questions,
      threshold: threshold ?? this.threshold,
    );
  }

  @override
  List<Object?> get props => [categorySelections, questions, threshold];
}
