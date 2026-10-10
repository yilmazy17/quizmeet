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
    on<QuizBuilderAddAnotherQuestionRequested>(_onAddAnotherQuestionRequested);
    on<QuizBuilderQuestionAdded>(_onQuestionAdded);
    on<QuizBuilderQuestionUpdated>(_onQuestionUpdated);
    on<QuizBuilderQuestionRemoved>(_onQuestionRemoved);
    on<QuizBuilderThresholdChanged>(_onThresholdChanged);
    on<QuizBuilderPublishRequested>(_onPublishRequested);
    on<QuizBuilderSeedSuggestionsRequested>(_onSeedSuggestionsRequested);
  }

  final QuizBuilderRepository _repository;

  /// Changing the language once questions already exist would leave
  /// already-written questions in the wrong language, so it wipes the draft
  /// back to a blank one instead of just swapping the field — the widget
  /// confirms this with the user before dispatching (see
  /// `_LanguageSelector`).
  void _onLanguageChanged(
    QuizBuilderLanguageChanged event,
    Emitter<QuizBuilderState> emit,
  ) {
    if (event.language == state.draft.language) return;
    final hasProgress = state.draft.questions.isNotEmpty;
    emit(
      state.copyWith(
        draft: hasProgress
            ? QuizDraft(
                language: event.language,
                editingQuizId: state.draft.editingQuizId,
              )
            : state.draft.copyWith(language: event.language),
        step: QuizBuilderStep.interestQuestion,
        clearEditingLocalId: true,
        clearPendingCategoryId: true,
        clearPendingSubcategoryId: true,
        seedSuggestions: const [],
      ),
    );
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
          step: draft.hasMinimumQuestions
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
    // Below the minimum, there's no review step to return to yet — an
    // earlier slot can now be reopened for editing before the 5th question
    // is even saved, so cancelling that edit must land back on a fresh new
    // slot instead of jumping to review.
    emit(
      state.copyWith(
        step: state.draft.hasMinimumQuestions
            ? QuizBuilderStep.review
            : QuizBuilderStep.interestQuestion,
        clearEditingLocalId: true,
        clearPendingCategoryId: true,
        clearPendingSubcategoryId: true,
      ),
    );
  }

  void _onAddAnotherQuestionRequested(
    QuizBuilderAddAnotherQuestionRequested event,
    Emitter<QuizBuilderState> emit,
  ) {
    if (state.draft.hasMaximumQuestions) return;
    emit(
      state.copyWith(
        step: QuizBuilderStep.interestQuestion,
        clearEditingLocalId: true,
        clearPendingCategoryId: true,
        clearPendingSubcategoryId: true,
      ),
    );
  }

  void _onQuestionAdded(
    QuizBuilderQuestionAdded event,
    Emitter<QuizBuilderState> emit,
  ) {
    final questions = [...state.draft.questions, event.question];
    final reachedMinimum = questions.length >= kMinQuizQuestionCount;
    // Only seed a default threshold the first time the minimum is reached —
    // adding a 6th+ question later (via "add another question" on review)
    // must not clobber a threshold the user already adjusted there. It's
    // still reclamped up (never down) on every add, though: growing the
    // draft raises the required minimum, and an old threshold below it must
    // not survive silently.
    final justReachedMinimum =
        state.draft.questions.length < kMinQuizQuestionCount && reachedMinimum;
    int? newThreshold;
    if (reachedMinimum) {
      final minRequired = minRecommendedThreshold(questions.length);
      newThreshold = justReachedMinimum
          ? minRequired
          : state.draft.threshold.clamp(minRequired, questions.length);
    }
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          questions: questions,
          threshold: newThreshold,
        ),
        step: reachedMinimum ? QuizBuilderStep.review : state.step,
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
    // Editing an earlier slot never changes the count, so whether we land
    // on review vs. a fresh new slot depends on whether the minimum was
    // already met before this edit started.
    final hasMinimum = questions.length >= kMinQuizQuestionCount;
    emit(
      state.copyWith(
        draft: state.draft.copyWith(questions: questions),
        step: hasMinimum
            ? QuizBuilderStep.review
            : QuizBuilderStep.interestQuestion,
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
    final minRequired = questions.length < kMinQuizQuestionCount
        ? 1
        : minRecommendedThreshold(questions.length);
    final threshold = state.draft.threshold.clamp(
      minRequired,
      questions.isEmpty ? 1 : questions.length,
    );
    final belowMinimum = questions.length < kMinQuizQuestionCount;
    emit(
      state.copyWith(
        draft: state.draft.copyWith(questions: questions, threshold: threshold),
        step: belowMinimum ? QuizBuilderStep.interestQuestion : state.step,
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
    final total = state.draft.totalQuestionCount;
    final minRequired = minRecommendedThreshold(total);
    final belowMinimum = event.threshold < minRequired;
    final clamped = event.threshold.clamp(minRequired, total);
    emit(
      state.copyWith(
        draft: state.draft.copyWith(threshold: clamped),
        // Only ever flips false -> true, and never resets — the warning is
        // shown at most once per quiz-creation session (see the page-level
        // listener), regardless of how many more times the user tries to
        // go below the minimum afterward.
        minThresholdWarningShown: belowMinimum ? true : null,
      ),
    );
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
