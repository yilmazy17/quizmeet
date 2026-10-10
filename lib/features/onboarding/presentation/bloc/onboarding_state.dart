import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/onboarding_draft.dart';

const kOnboardingStepCount = 4;

class OnboardingState extends Equatable {
  const OnboardingState({
    this.currentStep = 0,
    this.draft = const OnboardingDraft(),
    this.uploadingSlots = const {},
    this.isSubmitting = false,
    this.actionFailure,
    this.isComplete = false,
  });

  final int currentStep;
  final OnboardingDraft draft;
  final Set<int> uploadingSlots;
  final bool isSubmitting;

  /// Set on the transition immediately following a failed photo upload or
  /// submit, for a one-shot `BlocListener` error display.
  final Failure? actionFailure;
  final bool isComplete;

  bool get isLastStep => currentStep == kOnboardingStepCount - 1;

  bool get canProceedFromCurrentStep => switch (currentStep) {
    0 =>
      draft.fullName.trim().isNotEmpty &&
          draft.birthday != null &&
          isEligibleOnboardingBirthday(draft.birthday!, DateTime.now()) &&
          draft.gender != null,
    1 => draft.interestedInGender != null && draft.meetableByGender != null,
    2 => draft.hasMinimumPhotos && uploadingSlots.isEmpty,
    _ => true,
  };

  OnboardingState copyWith({
    int? currentStep,
    OnboardingDraft? draft,
    Set<int>? uploadingSlots,
    bool? isSubmitting,
    Failure? actionFailure,
    bool clearActionFailure = false,
    bool? isComplete,
  }) {
    return OnboardingState(
      currentStep: currentStep ?? this.currentStep,
      draft: draft ?? this.draft,
      uploadingSlots: uploadingSlots ?? this.uploadingSlots,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
      isComplete: isComplete ?? this.isComplete,
    );
  }

  @override
  List<Object?> get props => [
    currentStep,
    draft,
    uploadingSlots,
    isSubmitting,
    actionFailure,
    isComplete,
  ];
}
