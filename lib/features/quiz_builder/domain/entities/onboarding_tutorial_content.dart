import 'package:equatable/equatable.dart';

enum OnboardingTutorialStep {
  categorySelection('categorySelection'),
  categoryList('categoryList'),
  addQuestion('addQuestion'),
  thresholdReview('thresholdReview');

  const OnboardingTutorialStep(this.configKey);

  final String configKey;
}

class OnboardingTutorialContent extends Equatable {
  const OnboardingTutorialContent({required this.title, required this.body});

  final String title;
  final String body;

  @override
  List<Object?> get props => [title, body];
}
