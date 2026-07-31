import 'package:equatable/equatable.dart';

/// [selectedOptionIndex] is the index into the question's original
/// (unshuffled) `options` list — the UI shuffles option order per render for
/// display only and must translate the tapped position back to this index
/// before submitting (see `QuizSolveBloc`'s `optionOrder` map).
class SubmittedAnswer extends Equatable {
  const SubmittedAnswer({required this.questionId, required this.selectedOptionIndex});

  final String questionId;
  final int selectedOptionIndex;

  @override
  List<Object?> get props => [questionId, selectedOptionIndex];
}
