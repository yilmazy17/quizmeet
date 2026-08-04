import 'package:equatable/equatable.dart';

/// A starting-point question suggestion pulled from
/// `categories/{c}/subcategories/{s}/seedQuestions`. Deliberately carries no
/// "correct answer" — seed questions are just prompts + options; the quiz
/// creator picks which option counts as correct for their own quiz (quiz
/// answers are subjective/opinion-based by design, not objective trivia).
class SeedQuestionSuggestion extends Equatable {
  const SeedQuestionSuggestion({
    required this.questionText,
    required this.options,
  });

  final String questionText;
  final List<String> options;

  @override
  List<Object?> get props => [questionText, options];
}
