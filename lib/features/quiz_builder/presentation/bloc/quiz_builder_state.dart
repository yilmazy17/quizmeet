import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/quiz_draft.dart';
import '../../domain/entities/seed_question_suggestion.dart';

enum QuizBuilderStep { interestQuestion, review }

class QuizBuilderState extends Equatable {
  const QuizBuilderState({
    this.step = QuizBuilderStep.interestQuestion,
    this.categories = const [],
    this.isLoadingCategories = false,
    this.subcategoriesByCategory = const {},
    this.loadingSubcategoriesFor,
    this.pendingCategoryId,
    this.pendingSubcategoryId,
    this.editingLocalId,
    this.draft = const QuizDraft(),
    this.isPublishing = false,
    this.actionFailure,
    this.isComplete = false,
    this.seedSuggestions = const [],
    this.isLoadingSeedSuggestions = false,
    this.minThresholdWarningShown = false,
  });

  final QuizBuilderStep step;
  final List<Category> categories;
  final bool isLoadingCategories;
  final Map<String, List<Subcategory>> subcategoriesByCategory;
  final String? loadingSubcategoriesFor;

  /// The category (and, below, subcategory) chosen for the interest+
  /// question slot currently being filled in — cleared once that slot's
  /// question is saved and the next slot starts.
  final String? pendingCategoryId;
  final String? pendingSubcategoryId;

  /// Non-null while editing an already-saved slot (see the review step's
  /// "edit" entry point) instead of authoring a brand-new one.
  final String? editingLocalId;

  final QuizDraft draft;
  final bool isPublishing;
  final Failure? actionFailure;
  final bool isComplete;

  /// Transient, only used while the interest+question step has a category
  /// picked — not part of the persisted draft.
  final List<SeedQuestionSuggestion> seedSuggestions;
  final bool isLoadingSeedSuggestions;

  /// Set the first time the user tries to drop the passing threshold below
  /// [minRecommendedThreshold] — flips false to true once and stays there,
  /// so the "can't go lower" explanation is only ever shown once per
  /// quiz-creation session, not on every subsequent attempt.
  final bool minThresholdWarningShown;

  bool get canProceedFromInterestQuestion => draft.hasMinimumQuestions;

  QuizBuilderState copyWith({
    QuizBuilderStep? step,
    List<Category>? categories,
    bool? isLoadingCategories,
    Map<String, List<Subcategory>>? subcategoriesByCategory,
    String? loadingSubcategoriesFor,
    bool clearLoadingSubcategoriesFor = false,
    String? pendingCategoryId,
    bool clearPendingCategoryId = false,
    String? pendingSubcategoryId,
    bool clearPendingSubcategoryId = false,
    String? editingLocalId,
    bool clearEditingLocalId = false,
    QuizDraft? draft,
    bool? isPublishing,
    Failure? actionFailure,
    bool clearActionFailure = false,
    bool? isComplete,
    List<SeedQuestionSuggestion>? seedSuggestions,
    bool? isLoadingSeedSuggestions,
    bool? minThresholdWarningShown,
  }) {
    return QuizBuilderState(
      step: step ?? this.step,
      categories: categories ?? this.categories,
      isLoadingCategories: isLoadingCategories ?? this.isLoadingCategories,
      subcategoriesByCategory:
          subcategoriesByCategory ?? this.subcategoriesByCategory,
      loadingSubcategoriesFor: clearLoadingSubcategoriesFor
          ? null
          : (loadingSubcategoriesFor ?? this.loadingSubcategoriesFor),
      pendingCategoryId: clearPendingCategoryId
          ? null
          : (pendingCategoryId ?? this.pendingCategoryId),
      pendingSubcategoryId: clearPendingSubcategoryId
          ? null
          : (pendingSubcategoryId ?? this.pendingSubcategoryId),
      editingLocalId: clearEditingLocalId
          ? null
          : (editingLocalId ?? this.editingLocalId),
      draft: draft ?? this.draft,
      isPublishing: isPublishing ?? this.isPublishing,
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
      isComplete: isComplete ?? this.isComplete,
      seedSuggestions: seedSuggestions ?? this.seedSuggestions,
      isLoadingSeedSuggestions:
          isLoadingSeedSuggestions ?? this.isLoadingSeedSuggestions,
      minThresholdWarningShown:
          minThresholdWarningShown ?? this.minThresholdWarningShown,
    );
  }

  @override
  List<Object?> get props => [
    step,
    categories,
    isLoadingCategories,
    subcategoriesByCategory,
    loadingSubcategoriesFor,
    pendingCategoryId,
    pendingSubcategoryId,
    editingLocalId,
    draft,
    isPublishing,
    actionFailure,
    isComplete,
    seedSuggestions,
    isLoadingSeedSuggestions,
    minThresholdWarningShown,
  ];
}
