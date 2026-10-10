import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/onboarding_repository.dart';
import 'onboarding_event.dart';
import 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc(this._repository) : super(const OnboardingState()) {
    on<OnboardingBasicInfoChanged>(_onBasicInfoChanged);
    on<OnboardingPreferencesChanged>(_onPreferencesChanged);
    on<OnboardingPhotoPicked>(_onPhotoPicked, transformer: sequential());
    on<OnboardingPhotoCleared>(_onPhotoCleared);
    on<OnboardingPhotosReordered>(_onPhotosReordered);
    on<OnboardingExtendedInfoChanged>(_onExtendedInfoChanged);
    on<OnboardingStepBackRequested>(_onStepBack);
    on<OnboardingStepNextRequested>(_onStepNext);
  }

  final OnboardingRepository _repository;

  void _onBasicInfoChanged(
    OnboardingBasicInfoChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          fullName: event.fullName,
          birthday: event.birthday,
          gender: event.gender,
        ),
      ),
    );
  }

  void _onPreferencesChanged(
    OnboardingPreferencesChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          interestedInGender: event.interestedInGender,
          meetableByGender: event.meetableByGender,
        ),
      ),
    );
  }

  Future<void> _onPhotoPicked(
    OnboardingPhotoPicked event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(
      state.copyWith(
        uploadingSlots: {...state.uploadingSlots, event.slotIndex},
        clearActionFailure: true,
      ),
    );
    final result = await _repository.uploadPhoto(
      file: event.file,
      slotIndex: event.slotIndex,
    );
    final remainingSlots = {...state.uploadingSlots}..remove(event.slotIndex);
    result.when(
      ok: (photo) {
        final photos = [...state.draft.photos];
        photos[event.slotIndex] = photo;
        emit(
          state.copyWith(
            draft: state.draft.copyWith(photos: photos),
            uploadingSlots: remainingSlots,
          ),
        );
      },
      err: (failure) => emit(
        state.copyWith(uploadingSlots: remainingSlots, actionFailure: failure),
      ),
    );
  }

  void _onPhotoCleared(
    OnboardingPhotoCleared event,
    Emitter<OnboardingState> emit,
  ) {
    final photos = [...state.draft.photos];
    photos[event.slotIndex] = null;
    emit(state.copyWith(draft: state.draft.copyWith(photos: photos)));
  }

  void _onPhotosReordered(
    OnboardingPhotosReordered event,
    Emitter<OnboardingState> emit,
  ) {
    if (event.fromIndex == event.toIndex) return;
    final photos = [...state.draft.photos];
    final moved = photos[event.fromIndex];
    photos[event.fromIndex] = photos[event.toIndex];
    photos[event.toIndex] = moved;
    for (var index = 0; index < photos.length; index++) {
      photos[index] = photos[index]?.copyWith(order: index);
    }
    emit(state.copyWith(draft: state.draft.copyWith(photos: photos)));
  }

  void _onExtendedInfoChanged(
    OnboardingExtendedInfoChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          extendedInfo: state.draft.extendedInfo.copyWith(
            job: event.job,
            school: event.school,
            height: event.height,
            relationshipGoal: event.relationshipGoal,
            smoking: event.smoking,
            drinking: event.drinking,
            religion: event.religion,
            zodiacSign: event.zodiacSign,
          ),
        ),
      ),
    );
  }

  void _onStepBack(
    OnboardingStepBackRequested event,
    Emitter<OnboardingState> emit,
  ) {
    if (state.currentStep == 0) return;
    emit(state.copyWith(currentStep: state.currentStep - 1));
  }

  Future<void> _onStepNext(
    OnboardingStepNextRequested event,
    Emitter<OnboardingState> emit,
  ) async {
    if (!state.canProceedFromCurrentStep) return;

    if (!state.isLastStep) {
      emit(
        state.copyWith(
          currentStep: state.currentStep + 1,
          clearActionFailure: true,
        ),
      );
      return;
    }

    emit(state.copyWith(isSubmitting: true, clearActionFailure: true));
    final result = await _repository.submitOnboarding(state.draft);
    result.when(
      ok: (_) => emit(state.copyWith(isSubmitting: false, isComplete: true)),
      err: (failure) =>
          emit(state.copyWith(isSubmitting: false, actionFailure: failure)),
    );
  }
}
