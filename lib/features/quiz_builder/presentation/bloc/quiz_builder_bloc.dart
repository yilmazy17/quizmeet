import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/result.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/quiz_draft.dart';
import '../../domain/repositories/quiz_builder_repository.dart';
import 'quiz_builder_event.dart';
import 'quiz_builder_state.dart';

class QuizBuilderBloc extends Bloc<QuizBuilderEvent, QuizBuilderState> {
  QuizBuilderBloc(this._repository) : super(const QuizBuilderState()) {
    on<QuizBuilderStarted>(_onStarted);
    on<QuizBuilderLanguageChanged>(_onLanguageChanged);
    on<QuizBuilderPendingCategoryChosen>(_onPendingCategoryChosen);
    on<QuizBuilderPendingSubcategoryChosen>(_onPendingSubcategoryChosen);
    on<QuizBuilderSlotEditRequested>(_onSlotEditRequested);
    on<QuizBuilderSlotEditCancelled>(_onSlotEditCancelled);
    on<QuizBuilderStepBackRequested>(_onStepBack);
    on<QuizBuilderQuestionAdded>(_onQuestionAdded);
    on<QuizBuilderQuestionUpdated>(_onQuestionUpdated);
    on<QuizBuilderQuestionRemoved>(_onQuestionRemoved);
    on<QuizBuilderThresholdChanged>(_onThresholdChanged);
    on<QuizBuilderPublishRequested>(_onPublishRequested);
    on<QuizBuilderSeedSuggestionsRequested>(_onSeedSuggestionsRequested);
  }

  final QuizBuilderRepository _repository;

  void _onLanguageChanged(
    QuizBuilderLanguageChanged event,
    Emitter<QuizBuilderState> emit,
  ) {
    emit(state.copyWith(draft: state.draft.copyWith(language: event.language)));
  }

  Future<void> _onStarted(
    QuizBuilderStarted event,
    Emitter<QuizBuilderState> emit,
  ) async {
    emit(state.copyWith(isLoadingCategories: true));
    final categoriesResult = await _repository.fetchCategories();
    if (categoriesResult case Err(:final failure)) {
      emit(state.copyWith(isLoadingCategories: false, actionFailure: failure));
      return;
    }
    final categories = (categoriesResult as Ok<List<Category>>).value;

    final editingQuizId = event.editingQuizId;
    if (editingQuizId == null) {
      final hasGeneral = categories.any((element) => element.id == 'general');

      if (hasGeneral) {
        const categoryId = 'general';

        // First slot defaults to the "general" category so it's always
        // covered — user still picks its subcategory and writes its
        // question themselves.
        final subResult = await _repository.fetchSubcategories(categoryId);
        Map<String, List<Subcategory>> subMap = {};

        if (subResult case Ok(:final value)) {
          subMap = {categoryId: value};
        }

        emit(
          state.copyWith(
            categories: categories,
            isLoadingCategories: false,
            pendingCategoryId: categoryId,
            subcategoriesByCategory: subMap,
          ),
        );
        return;
      } else {
        emit(
          state.copyWith(categories: categories, isLoadingCategories: false),
        );
        return;
      }
    }

    // Edit işlemleri aynen kalıyor... — an already-published quiz always
    // has all 5 interest+question slots filled, so editing jumps straight
    // to review; each slot is then reachable there via "edit".
    final draftResult = await _repository.loadQuizForEdit(editingQuizId);
    draftResult.when(
      ok: (draft) => emit(
        state.copyWith(
          categories: categories,
          isLoadingCategories: false,
          draft: draft,
          step: draft.hasAllFiveQuestions
              ? QuizBuilderStep.review
              : QuizBuilderStep.interestQuestion,
        ),
      ),
      err: (failure) => emit(
        state.copyWith(
          categories: categories,
          isLoadingCategories: false,
          actionFailure: failure,
        ),
      ),
    );
  }

  Future<void> _onPendingCategoryChosen(
    QuizBuilderPendingCategoryChosen event,
    Emitter<QuizBuilderState> emit,
  ) async {
    emit(
      state.copyWith(
        pendingCategoryId: event.categoryId,
        clearPendingSubcategoryId: true,
      ),
    );
    if (state.subcategoriesByCategory.containsKey(event.categoryId)) return;

    emit(state.copyWith(loadingSubcategoriesFor: event.categoryId));
    final result = await _repository.fetchSubcategories(event.categoryId);
    result.when(
      ok: (subs) => emit(
        state.copyWith(
          subcategoriesByCategory: {
            ...state.subcategoriesByCategory,
            event.categoryId: subs,
          },
          clearLoadingSubcategoriesFor: true,
        ),
      ),
      err: (failure) => emit(
        state.copyWith(
          clearLoadingSubcategoriesFor: true,
          actionFailure: failure,
        ),
      ),
    );
  }

  void _onPendingSubcategoryChosen(
    QuizBuilderPendingSubcategoryChosen event,
    Emitter<QuizBuilderState> emit,
  ) {
    emit(
      state.copyWith(
        pendingSubcategoryId: event.subcategoryId,
        clearPendingSubcategoryId: event.subcategoryId == null,
      ),
    );
  }

  Future<void> _onSlotEditRequested(
    QuizBuilderSlotEditRequested event,
    Emitter<QuizBuilderState> emit,
  ) async {
    final question = state.draft.questions.firstWhere(
      (q) => q.localId == event.localId,
    );
    emit(
      state.copyWith(
        step: QuizBuilderStep.interestQuestion,
        editingLocalId: question.localId,
        pendingCategoryId: question.categoryId,
        pendingSubcategoryId: question.subcategoryId,
        clearPendingSubcategoryId: question.subcategoryId == null,
      ),
    );
    if (state.subcategoriesByCategory.containsKey(question.categoryId)) {
      return;
    }
    emit(state.copyWith(loadingSubcategoriesFor: question.categoryId));
    final result = await _repository.fetchSubcategories(question.categoryId);
    result.when(
      ok: (subs) => emit(
        state.copyWith(
          subcategoriesByCategory: {
            ...state.subcategoriesByCategory,
            question.categoryId: subs,
          },
          clearLoadingSubcategoriesFor: true,
        ),
      ),
      err: (failure) => emit(
        state.copyWith(
          clearLoadingSubcategoriesFor: true,
          actionFailure: failure,
        ),
      ),
    );
  }

  void _onSlotEditCancelled(
    QuizBuilderSlotEditCancelled event,
    Emitter<QuizBuilderState> emit,
  ) {
    emit(
      state.copyWith(
        step: QuizBuilderStep.review,
        clearEditingLocalId: true,
        clearPendingCategoryId: true,
        clearPendingSubcategoryId: true,
      ),
    );
  }

  void _onStepBack(
    QuizBuilderStepBackRequested event,
    Emitter<QuizBuilderState> emit,
  ) {
    if (state.step != QuizBuilderStep.review) return;
    if (state.draft.questions.isEmpty) return;
    add(QuizBuilderSlotEditRequested(state.draft.questions.last.localId));
  }

  void _onQuestionAdded(
    QuizBuilderQuestionAdded event,
    Emitter<QuizBuilderState> emit,
  ) {
    final questions = [...state.draft.questions, event.question];
    final reachedFive = questions.length >= kQuizCategoryCount;
    final defaultThreshold = (questions.length / 2).ceil().clamp(
      1,
      questions.length,
    );
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          questions: questions,
          threshold: reachedFive ? defaultThreshold : null,
        ),
        step: reachedFive ? QuizBuilderStep.review : state.step,
        clearPendingCategoryId: true,
        clearPendingSubcategoryId: true,
      ),
    );
  }

  void _onQuestionUpdated(
    QuizBuilderQuestionUpdated event,
    Emitter<QuizBuilderState> emit,
  ) {
    final questions = state.draft.questions
        .map((q) => q.localId == event.question.localId ? event.question : q)
        .toList();
    emit(
      state.copyWith(
        draft: state.draft.copyWith(questions: questions),
        step: QuizBuilderStep.review,
        clearEditingLocalId: true,
        clearPendingCategoryId: true,
        clearPendingSubcategoryId: true,
      ),
    );
  }

  void _onQuestionRemoved(
    QuizBuilderQuestionRemoved event,
    Emitter<QuizBuilderState> emit,
  ) {
    final questions = state.draft.questions
        .where((q) => q.localId != event.localId)
        .toList();
    final threshold = state.draft.threshold.clamp(
      1,
      questions.isEmpty ? 1 : questions.length,
    );
    final belowFive = questions.length < kQuizCategoryCount;
    emit(
      state.copyWith(
        draft: state.draft.copyWith(questions: questions, threshold: threshold),
        step: belowFive ? QuizBuilderStep.interestQuestion : state.step,
        clearEditingLocalId: true,
        clearPendingCategoryId: true,
        clearPendingSubcategoryId: true,
      ),
    );
  }

  void _onThresholdChanged(
    QuizBuilderThresholdChanged event,
    Emitter<QuizBuilderState> emit,
  ) {
    final clamped = event.threshold.clamp(1, state.draft.totalQuestionCount);
    emit(state.copyWith(draft: state.draft.copyWith(threshold: clamped)));
  }

  Future<void> _onPublishRequested(
    QuizBuilderPublishRequested event,
    Emitter<QuizBuilderState> emit,
  ) async {
    emit(state.copyWith(isPublishing: true, clearActionFailure: true));
    final result = await _repository.publishQuiz(state.draft);
    result.when(
      ok: (_) => emit(state.copyWith(isPublishing: false, isComplete: true)),
      err: (failure) =>
          emit(state.copyWith(isPublishing: false, actionFailure: failure)),
    );
  }

  Future<void> _onSeedSuggestionsRequested(
    QuizBuilderSeedSuggestionsRequested event,
    Emitter<QuizBuilderState> emit,
  ) async {
    emit(
      state.copyWith(isLoadingSeedSuggestions: true, seedSuggestions: const []),
    );
    final result = await _repository.fetchSeedSuggestions(
      categoryId: event.categoryId,
      subcategoryId: event.subcategoryId,
      language: event.language,
    );
    result.when(
      ok: (suggestions) => emit(
        state.copyWith(
          seedSuggestions: suggestions,
          isLoadingSeedSuggestions: false,
        ),
      ),
      err: (failure) => emit(
        state.copyWith(isLoadingSeedSuggestions: false, actionFailure: failure),
      ),
    );
  }
}
