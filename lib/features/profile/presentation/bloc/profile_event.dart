import 'dart:io';

import 'package:equatable/equatable.dart';

import '../../../onboarding/domain/entities/extended_info_options.dart';
import '../../../onboarding/domain/entities/gender.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class ProfileStarted extends ProfileEvent {
  const ProfileStarted();
}

class ProfileNameChanged extends ProfileEvent {
  const ProfileNameChanged(this.name);
  final String name;

  @override
  List<Object?> get props => [name];
}

class ProfileBirthdayChanged extends ProfileEvent {
  const ProfileBirthdayChanged(this.birthday);
  final DateTime birthday;

  @override
  List<Object?> get props => [birthday];
}

class ProfileGenderChanged extends ProfileEvent {
  const ProfileGenderChanged(this.gender);
  final Gender gender;

  @override
  List<Object?> get props => [gender];
}

/// Same partial-field shape as onboarding's own extended-info event — the
/// bloc merges whichever fields are non-null onto the current draft.
class ProfileExtendedInfoChanged extends ProfileEvent {
  const ProfileExtendedInfoChanged({
    this.job,
    this.school,
    this.height,
    this.relationshipGoal,
    this.smokingDrinking,
    this.religion,
    this.zodiacSign,
  });

  final String? job;
  final String? school;
  final int? height;
  final RelationshipGoal? relationshipGoal;
  final SmokingDrinkingStatus? smokingDrinking;
  final String? religion;
  final ZodiacSign? zodiacSign;

  @override
  List<Object?> get props => [job, school, height, relationshipGoal, smokingDrinking, religion, zodiacSign];
}

class ProfilePhotoPicked extends ProfileEvent {
  const ProfilePhotoPicked({required this.slotIndex, required this.file});
  final int slotIndex;
  final File file;

  @override
  List<Object?> get props => [slotIndex, file];
}

class ProfilePhotoRemoved extends ProfileEvent {
  const ProfilePhotoRemoved(this.slotIndex);
  final int slotIndex;

  @override
  List<Object?> get props => [slotIndex];
}

class ProfileSignOutRequested extends ProfileEvent {
  const ProfileSignOutRequested();
}

class ProfileDeleteAccountRequested extends ProfileEvent {
  const ProfileDeleteAccountRequested();
}
