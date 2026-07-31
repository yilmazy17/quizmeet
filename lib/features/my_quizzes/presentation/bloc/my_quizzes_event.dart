import 'package:equatable/equatable.dart';

sealed class MyQuizzesEvent extends Equatable {
  const MyQuizzesEvent();

  @override
  List<Object?> get props => [];
}

class MyQuizzesStarted extends MyQuizzesEvent {
  const MyQuizzesStarted();
}

class MyQuizzesRefreshRequested extends MyQuizzesEvent {
  const MyQuizzesRefreshRequested();
}

class MyQuizzesActivateRequested extends MyQuizzesEvent {
  const MyQuizzesActivateRequested(this.quizId);
  final String quizId;

  @override
  List<Object?> get props => [quizId];
}

class MyQuizzesDeleteRequested extends MyQuizzesEvent {
  const MyQuizzesDeleteRequested(this.quizId);
  final String quizId;

  @override
  List<Object?> get props => [quizId];
}
