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
    on<QuizBuilderCategoryToggled>(_onCategoryToggled);
    on<QuizBuilderCategoryRemoved>(_onCategoryRemoved);
    on<QuizBuilderCategoryFocused>(_onCategoryFocused);
    on<QuizBuilderSubcategoryChosen>(_onSubcategoryChosen);
    on<QuizBuilderStepNextRequested>(_onStepNext);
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

        // 1. Kategoriyi seçilenlere ekle
        final selections = [...state.draft.categorySelections];
        selections.add(const QuizCategorySelection(categoryId: categoryId));

        // 2. Focused yap ve alt kategorilerini yükle
        final subResult = await _repository.fetchSubcategories(categoryId);
        Map<String, List<Subcategory>> subMap = {};

        if (subResult case Ok(:final value)) {
          subMap = {categoryId: value};
        }

        emit(
          state.copyWith(
            categories: categories,
            isLoadingCategories: false,
            draft: state.draft.copyWith(categorySelections: selections),
            focusedCategoryId: categoryId,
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

    // Edit işlemleri aynen kalıyor...
    final draftResult = await _repository.loadQuizForEdit(editingQuizId);
    draftResult.when(
      ok: (draft) => emit(
        state.copyWith(
          categories: categories,
          isLoadingCategories: false,
          draft: draft,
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

  void _onCategoryRemoved(
    QuizBuilderCategoryRemoved event,
    Emitter<QuizBuilderState> emit,
  ) {
    final selections = [...state.draft.categorySelections];
    final existingIndex = selections.indexWhere(
      (s) => s.categoryId == event.categoryId,
    );

    if (existingIndex == -1) return;

    selections.removeAt(existingIndex);

    final updatedQuestions = state.draft.questions
        .where((q) => q.categoryId != event.categoryId)
        .toList();

    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          categorySelections: selections,
          questions: updatedQuestions, // <-- Temizlenmiş sorular
        ),
        clearFocusedCategoryId: state.focusedCategoryId == event.categoryId,
      ),
    );
  }

  void _onCategoryToggled(
    QuizBuilderCategoryToggled event,
    Emitter<QuizBuilderState> emit,
  ) {
    final selections = [...state.draft.categorySelections];
    if (selections.length >= kQuizCategoryCount) return;
    selections.add(QuizCategorySelection(categoryId: event.categoryId));
    emit(
      state.copyWith(
        draft: state.draft.copyWith(categorySelections: selections),
      ),
    );
  }

  Future<void> _onCategoryFocused(
    QuizBuilderCategoryFocused event,
    Emitter<QuizBuilderState> emit,
  ) async {
    // Tapping "Detaylandır" on the already-expanded card collapses it.
    if (state.focusedCategoryId == event.categoryId) {
      emit(state.copyWith(clearFocusedCategoryId: true));
      return;
    }
    emit(state.copyWith(focusedCategoryId: event.categoryId));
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

  void _onSubcategoryChosen(
    QuizBuilderSubcategoryChosen event,
    Emitter<QuizBuilderState> emit,
  ) {
    final selections = state.draft.categorySelections.map((s) {
      if (s.categoryId != event.categoryId) return s;
      return event.subcategoryId == null
          ? s.copyWith(clearSubcategory: true)
          : s.copyWith(subcategoryId: event.subcategoryId);
    }).toList();
    emit(
      state.copyWith(
        draft: state.draft.copyWith(categorySelections: selections),
      ),
    );
  }

  void _onStepNext(
    QuizBuilderStepNextRequested event,
    Emitter<QuizBuilderState> emit,
  ) {
    switch (state.step) {
      case QuizBuilderStep.categorySelection:
        if (!state.canProceedFromCategorySelection) return;
        emit(state.copyWith(step: QuizBuilderStep.categoryList));
      case QuizBuilderStep.categoryList:
        if (!state.canProceedFromCategoryList) return;
        final defaultThreshold = (state.draft.totalQuestionCount / 2)
            .ceil()
            .clamp(1, state.draft.totalQuestionCount);
        emit(
          state.copyWith(
            step: QuizBuilderStep.review,
            draft: state.draft.copyWith(threshold: defaultThreshold),
          ),
        );
      case QuizBuilderStep.review:
        return;
    }
  }

  void _onStepBack(
    QuizBuilderStepBackRequested event,
    Emitter<QuizBuilderState> emit,
  ) {
    switch (state.step) {
      case QuizBuilderStep.categorySelection:
        return;
      case QuizBuilderStep.categoryList:
        emit(state.copyWith(step: QuizBuilderStep.categorySelection));
      case QuizBuilderStep.review:
        emit(state.copyWith(step: QuizBuilderStep.categoryList));
    }
  }

  void _onQuestionAdded(
    QuizBuilderQuestionAdded event,
    Emitter<QuizBuilderState> emit,
  ) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          questions: [...state.draft.questions, event.question],
        ),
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
    emit(state.copyWith(draft: state.draft.copyWith(questions: questions)));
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
    emit(
      state.copyWith(
        draft: state.draft.copyWith(questions: questions, threshold: threshold),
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
