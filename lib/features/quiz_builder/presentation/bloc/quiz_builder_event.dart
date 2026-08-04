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

class QuizBuilderCategoryToggled extends QuizBuilderEvent {
  const QuizBuilderCategoryToggled(this.categoryId);
  final String categoryId;

  @override
  List<Object?> get props => [categoryId];
}

class QuizBuilderLanguageChanged extends QuizBuilderEvent {
  const QuizBuilderLanguageChanged(this.language);

  final QuizLanguage language;

  @override
  List<Object?> get props => [language];
}

class QuizBuilderCategoryRemoved extends QuizBuilderEvent {
  const QuizBuilderCategoryRemoved(this.categoryId);
  final String categoryId;

  @override
  List<Object?> get props => [categoryId];
}

class QuizBuilderCategoryFocused extends QuizBuilderEvent {
  const QuizBuilderCategoryFocused(this.categoryId);
  final String categoryId;

  @override
  List<Object?> get props => [categoryId];
}

class QuizBuilderSubcategoryChosen extends QuizBuilderEvent {
  const QuizBuilderSubcategoryChosen({
    required this.categoryId,
    this.subcategoryId,
  });
  final String categoryId;
  final String? subcategoryId;

  @override
  List<Object?> get props => [categoryId, subcategoryId];
}

class QuizBuilderSubcategoryRemoved extends QuizBuilderEvent {
  const QuizBuilderSubcategoryRemoved({required this.categoryId});
  final String categoryId;

  @override
  List<Object?> get props => [categoryId];
}

class QuizBuilderStepNextRequested extends QuizBuilderEvent {
  const QuizBuilderStepNextRequested();
}

class QuizBuilderStepBackRequested extends QuizBuilderEvent {
  const QuizBuilderStepBackRequested();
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
