import 'package:equatable/equatable.dart';

import '../../../../shared/domain/quiz_language.dart';
import '../../domain/entities/quiz_draft.dart';

sealed class QuizBuilderEvent extends Equatable {
  const QuizBuilderEvent();

  @override
  List<Object?> get props => [];
}

class QuizBuilderStarted extends QuizBuilderEvent {
  const QuizBuilderStarted({this.editingQuizId});

  /// When set, the bloc loads this existing quiz's data into the draft
  /// instead of starting from an empty one — see My Quizzes' "Edit" action.
  final String? editingQuizId;

  @override
  List<Object?> get props => [editingQuizId];
}

class QuizBuilderLanguageChanged extends QuizBuilderEvent {
  const QuizBuilderLanguageChanged(this.language);

  final QuizLanguage language;

  @override
  List<Object?> get props => [language];
}

/// Picks the category for the interest+question slot currently being
/// filled in (or being edited, when [QuizBuilderState.editingLocalId] is
/// set) — see the combined interest+question step. Fetches its
/// subcategories if they haven't been loaded yet.
class QuizBuilderPendingCategoryChosen extends QuizBuilderEvent {
  const QuizBuilderPendingCategoryChosen(this.categoryId);
  final String categoryId;

  @override
  List<Object?> get props => [categoryId];
}

class QuizBuilderPendingSubcategoryChosen extends QuizBuilderEvent {
  const QuizBuilderPendingSubcategoryChosen(this.subcategoryId);
  final String? subcategoryId;

  @override
  List<Object?> get props => [subcategoryId];
}

/// Loads an already-saved slot's category+subcategory back into the
/// pending selection so it can be edited — see the review step's "edit"
/// entry point.
class QuizBuilderSlotEditRequested extends QuizBuilderEvent {
  const QuizBuilderSlotEditRequested(this.localId);
  final String localId;

  @override
  List<Object?> get props => [localId];
}

class QuizBuilderSlotEditCancelled extends QuizBuilderEvent {
  const QuizBuilderSlotEditCancelled();
}

/// Sent from the review step's "add another question" action — reopens the
/// interest+question step on a brand-new (non-editing) slot, once the
/// minimum of 5 has already been met, so the draft can grow up to
/// [kMaxQuizQuestionCount].
class QuizBuilderAddAnotherQuestionRequested extends QuizBuilderEvent {
  const QuizBuilderAddAnotherQuestionRequested();
}

class QuizBuilderQuestionAdded extends QuizBuilderEvent {
  const QuizBuilderQuestionAdded(this.question);
  final QuizQuestionDraft question;

  @override
  List<Object?> get props => [question];
}

class QuizBuilderQuestionUpdated extends QuizBuilderEvent {
  const QuizBuilderQuestionUpdated(this.question);
  final QuizQuestionDraft question;

  @override
  List<Object?> get props => [question];
}

class QuizBuilderQuestionRemoved extends QuizBuilderEvent {
  const QuizBuilderQuestionRemoved(this.localId);
  final String localId;

  @override
  List<Object?> get props => [localId];
}

class QuizBuilderThresholdChanged extends QuizBuilderEvent {
  const QuizBuilderThresholdChanged(this.threshold);
  final int threshold;

  @override
  List<Object?> get props => [threshold];
}

class QuizBuilderPublishRequested extends QuizBuilderEvent {
  const QuizBuilderPublishRequested();
}

class QuizBuilderSeedSuggestionsRequested extends QuizBuilderEvent {
  const QuizBuilderSeedSuggestionsRequested({
    required this.categoryId,
    this.subcategoryId,
    required this.language,
  });

  final String categoryId;
  final String? subcategoryId;
  final QuizLanguage language;

  @override
  List<Object?> get props => [categoryId, subcategoryId, language];
}
