import 'dart:io';

import 'package:equatable/equatable.dart';

import '../../domain/entities/extended_info_options.dart';
import '../../domain/entities/gender.dart';

sealed class OnboardingEvent extends Equatable {
  const OnboardingEvent();

  @override
  List<Object?> get props => [];
}

class OnboardingBasicInfoChanged extends OnboardingEvent {
  const OnboardingBasicInfoChanged({this.fullName, this.birthday, this.gender});
  final String? fullName;
  final DateTime? birthday;
  final Gender? gender;

  @override
  List<Object?> get props => [fullName, birthday, gender];
}

class OnboardingPreferencesChanged extends OnboardingEvent {
  const OnboardingPreferencesChanged({
    this.interestedInGender,
    this.meetableByGender,
  });
  final GenderFilter? interestedInGender;
  final GenderFilter? meetableByGender;

  @override
  List<Object?> get props => [interestedInGender, meetableByGender];
}

class OnboardingPhotoPicked extends OnboardingEvent {
  const OnboardingPhotoPicked({required this.slotIndex, required this.file});
  final int slotIndex;
  final File file;

  @override
  List<Object?> get props => [slotIndex, file];
}

class OnboardingPhotoCleared extends OnboardingEvent {
  const OnboardingPhotoCleared(this.slotIndex);
  final int slotIndex;

  @override
  List<Object?> get props => [slotIndex];
}

/// Swaps the photos (and their upload/empty state) at two slots — how
/// drag-to-reorder is expressed, since a plain swap works whether the drop
/// target is filled or empty.
class OnboardingPhotosReordered extends OnboardingEvent {
  const OnboardingPhotosReordered({
    required this.fromIndex,
    required this.toIndex,
  });
  final int fromIndex;
  final int toIndex;

  @override
  List<Object?> get props => [fromIndex, toIndex];
}

/// Any field left null is treated as "unchanged", not "clear it" — every
/// extended field's minimum user-entered value is `''`/an enum, never a
/// meaningful null, so this sentinel-free approach is safe here.
class OnboardingExtendedInfoChanged extends OnboardingEvent {
  const OnboardingExtendedInfoChanged({
    this.job,
    this.school,
    this.height,
    this.relationshipGoal,
    this.drinking,
    this.smoking,
    this.religion,
    this.zodiacSign,
  });

  final String? job;
  final String? school;
  final int? height;
  final RelationshipGoal? relationshipGoal;
  final SmokingStatus? smoking;
  final DrinkingStatus? drinking;
  final String? religion;
  final ZodiacSign? zodiacSign;

  @override
  List<Object?> get props => [
    job,
    school,
    height,
    relationshipGoal,
    smoking,
    drinking,
    religion,
    zodiacSign,
  ];
}

class OnboardingStepBackRequested extends OnboardingEvent {
  const OnboardingStepBackRequested();
}

/// Advances to the next step, or — on the last step — submits the draft.
class OnboardingStepNextRequested extends OnboardingEvent {
  const OnboardingStepNextRequested();
}
