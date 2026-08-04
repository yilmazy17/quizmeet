import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/quiz_draft.dart';
import '../../domain/entities/seed_question_suggestion.dart';

enum QuizBuilderStep { categorySelection, categoryList, review }

class QuizBuilderState extends Equatable {
  const QuizBuilderState({
    this.step = QuizBuilderStep.categorySelection,
    this.categories = const [],
    this.isLoadingCategories = false,
    this.subcategoriesByCategory = const {},
    this.loadingSubcategoriesFor,
    this.focusedCategoryId,
    this.draft = const QuizDraft(),
    this.isPublishing = false,
    this.actionFailure,
    this.isComplete = false,
    this.seedSuggestions = const [],
    this.isLoadingSeedSuggestions = false,
  });

  final QuizBuilderStep step;
  final List<Category> categories;
  final bool isLoadingCategories;
  final Map<String, List<Subcategory>> subcategoriesByCategory;
  final String? loadingSubcategoriesFor;
  final String? focusedCategoryId;
  final QuizDraft draft;
  final bool isPublishing;
  final Failure? actionFailure;
  final bool isComplete;

  /// Transient, only used while the add-question screen is open — not part
  /// of the persisted draft.
  final List<SeedQuestionSuggestion> seedSuggestions;
  final bool isLoadingSeedSuggestions;

  bool get canProceedFromCategorySelection => draft.hasAllCategorySelected;
  bool get canProceedFromCategoryList =>
      draft.everyCategoryHasAtLeastOneQuestion;

  QuizBuilderState copyWith({
    QuizBuilderStep? step,
    List<Category>? categories,
    bool? isLoadingCategories,
    Map<String, List<Subcategory>>? subcategoriesByCategory,
    String? loadingSubcategoriesFor,
    bool clearLoadingSubcategoriesFor = false,
    String? focusedCategoryId,
    bool clearFocusedCategoryId = false,
    QuizDraft? draft,
    bool? isPublishing,
    Failure? actionFailure,
    bool clearActionFailure = false,
    bool? isComplete,
    List<SeedQuestionSuggestion>? seedSuggestions,
    bool? isLoadingSeedSuggestions,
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
      focusedCategoryId: clearFocusedCategoryId
          ? null
          : (focusedCategoryId ?? this.focusedCategoryId),
      draft: draft ?? this.draft,
      isPublishing: isPublishing ?? this.isPublishing,
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
      isComplete: isComplete ?? this.isComplete,
      seedSuggestions: seedSuggestions ?? this.seedSuggestions,
      isLoadingSeedSuggestions:
          isLoadingSeedSuggestions ?? this.isLoadingSeedSuggestions,
    );
  }

  @override
  List<Object?> get props => [
    step,
    categories,
    isLoadingCategories,
    subcategoriesByCategory,
    loadingSubcategoriesFor,
    focusedCategoryId,
    draft,
    isPublishing,
    actionFailure,
    isComplete,
    seedSuggestions,
    isLoadingSeedSuggestions,
  ];
}
