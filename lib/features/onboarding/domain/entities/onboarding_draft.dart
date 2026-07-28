import 'package:equatable/equatable.dart';

import 'extended_info_options.dart';
import 'gender.dart';

const kOnboardingPhotoCount = 5;

class ExtendedInfoDraft extends Equatable {
  const ExtendedInfoDraft({
    this.job = '',
    this.school = '',
    this.city = '',
    this.height,
    this.relationshipGoal,
    this.smokingDrinking,
    this.religion = '',
    this.zodiacSign,
  });

  final String job;
  final String school;
  final String city;
  final int? height;
  final RelationshipGoal? relationshipGoal;
  final SmokingDrinkingStatus? smokingDrinking;
  final String religion;
  final ZodiacSign? zodiacSign;

  ExtendedInfoDraft copyWith({
    String? job,
    String? school,
    String? city,
    int? height,
    RelationshipGoal? relationshipGoal,
    SmokingDrinkingStatus? smokingDrinking,
    String? religion,
    ZodiacSign? zodiacSign,
  }) {
    return ExtendedInfoDraft(
      job: job ?? this.job,
      school: school ?? this.school,
      city: city ?? this.city,
      height: height ?? this.height,
      relationshipGoal: relationshipGoal ?? this.relationshipGoal,
      smokingDrinking: smokingDrinking ?? this.smokingDrinking,
      religion: religion ?? this.religion,
      zodiacSign: zodiacSign ?? this.zodiacSign,
    );
  }

  @override
  List<Object?> get props => [job, school, city, height, relationshipGoal, smokingDrinking, religion, zodiacSign];
}

class OnboardingDraft extends Equatable {
  const OnboardingDraft({
    this.fullName = '',
    this.birthday,
    this.gender,
    this.interestedInGender,
    this.meetableByGender,
    this.photoUrls = const [null, null, null, null, null],
    this.extendedInfo = const ExtendedInfoDraft(),
  });

  final String fullName;
  final DateTime? birthday;
  final Gender? gender;
  final GenderFilter? interestedInGender;
  final GenderFilter? meetableByGender;

  /// Fixed-length list of [kOnboardingPhotoCount]; a null slot means no
  /// photo uploaded yet. Index 0 is always the main photo.
  final List<String?> photoUrls;

  final ExtendedInfoDraft extendedInfo;

  bool get hasAllPhotos => photoUrls.every((url) => url != null && url.isNotEmpty);

  OnboardingDraft copyWith({
    String? fullName,
    DateTime? birthday,
    Gender? gender,
    GenderFilter? interestedInGender,
    GenderFilter? meetableByGender,
    List<String?>? photoUrls,
    ExtendedInfoDraft? extendedInfo,
  }) {
    return OnboardingDraft(
      fullName: fullName ?? this.fullName,
      birthday: birthday ?? this.birthday,
      gender: gender ?? this.gender,
      interestedInGender: interestedInGender ?? this.interestedInGender,
      meetableByGender: meetableByGender ?? this.meetableByGender,
      photoUrls: photoUrls ?? this.photoUrls,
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
        photoUrls,
        extendedInfo,
      ];
}
