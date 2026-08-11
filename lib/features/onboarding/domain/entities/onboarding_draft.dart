import 'package:equatable/equatable.dart';

import '../../../../shared/domain/user_photo.dart';

import 'extended_info_options.dart';
import 'gender.dart';

const kMinimumOnboardingAge = 18;

/// The newest birthday that belongs to someone old enough to onboard.
DateTime latestEligibleBirthday(DateTime today) =>
    DateTime(today.year - kMinimumOnboardingAge, today.month, today.day);

bool isEligibleOnboardingBirthday(DateTime birthday, DateTime today) {
  final dateOnly = DateTime(birthday.year, birthday.month, birthday.day);
  return !dateOnly.isAfter(latestEligibleBirthday(today));
}

const kOnboardingPhotoCount = kMaximumUserPhotoCount;

class ExtendedInfoDraft extends Equatable {
  const ExtendedInfoDraft({
    this.job = '',
    this.school = '',
    this.height,
    this.relationshipGoal,
    this.smoking,
    this.drinking,
    this.religion = '',
    this.zodiacSign,
  });

  final String job;
  final String school;
  final int? height;
  final RelationshipGoal? relationshipGoal;
  final SmokingStatus? smoking;
  final DrinkingStatus? drinking;
  final String religion;
  final ZodiacSign? zodiacSign;

  ExtendedInfoDraft copyWith({
    String? job,
    String? school,
    int? height,
    RelationshipGoal? relationshipGoal,
    SmokingStatus? smoking,
    DrinkingStatus? drinking,
    String? religion,
    ZodiacSign? zodiacSign,
  }) {
    return ExtendedInfoDraft(
      job: job ?? this.job,
      school: school ?? this.school,
      height: height ?? this.height,
      relationshipGoal: relationshipGoal ?? this.relationshipGoal,
      smoking: smoking ?? this.smoking,
      drinking: drinking ?? this.drinking,
      religion: religion ?? this.religion,
      zodiacSign: zodiacSign ?? this.zodiacSign,
    );
  }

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

class OnboardingDraft extends Equatable {
  const OnboardingDraft({
    this.fullName = '',
    this.birthday,
    this.gender,
    this.interestedInGender,
    this.meetableByGender,
    this.photos = const [null, null, null, null, null],
    this.extendedInfo = const ExtendedInfoDraft(),
  });

  final String fullName;
  final DateTime? birthday;
  final Gender? gender;
  final GenderFilter? interestedInGender;
  final GenderFilter? meetableByGender;

  /// Fixed-length editing slots. Only populated records are persisted.
  final List<UserPhoto?> photos;

  final ExtendedInfoDraft extendedInfo;

  int get photoCount => photos.whereType<UserPhoto>().length;
  bool get hasMinimumPhotos => photoCount >= kMinimumUserPhotoCount;

  OnboardingDraft copyWith({
    String? fullName,
    DateTime? birthday,
    Gender? gender,
    GenderFilter? interestedInGender,
    GenderFilter? meetableByGender,
    List<UserPhoto?>? photos,
    ExtendedInfoDraft? extendedInfo,
  }) {
    return OnboardingDraft(
      fullName: fullName ?? this.fullName,
      birthday: birthday ?? this.birthday,
      gender: gender ?? this.gender,
      interestedInGender: interestedInGender ?? this.interestedInGender,
      meetableByGender: meetableByGender ?? this.meetableByGender,
      photos: photos ?? this.photos,
      extendedInfo: extendedInfo ?? this.extendedInfo,
    );
  }

  @override
  List<Object?> get props => [
    fullName,
    birthday,
    gender,
    interestedInGender,
    meetableByGender,
    photos,
    extendedInfo,
  ];
}
