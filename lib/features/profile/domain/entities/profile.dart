import 'package:equatable/equatable.dart';

import '../../../onboarding/domain/entities/gender.dart';
import '../../../onboarding/domain/entities/onboarding_draft.dart';

/// The current user's own profile — same shape onboarding collects, read
/// back for viewing/editing in the Profile tab. Reuses onboarding's
/// [Gender]/[ExtendedInfoDraft] entities rather than duplicating them.
class Profile extends Equatable {
  const Profile({
    required this.name,
    required this.birthday,
    required this.gender,
    required this.photos,
    required this.extendedInfo,
    required this.locationDisplayName,
  });

  final String name;
  final DateTime? birthday;
  final Gender? gender;

  /// Fixed-length list of [kOnboardingPhotoCount]; a null slot means empty.
  final List<String?> photos;
  final ExtendedInfoDraft extendedInfo;
  final String? locationDisplayName;

  Profile copyWith({
    String? name,
    DateTime? birthday,
    Gender? gender,
    List<String?>? photos,
    ExtendedInfoDraft? extendedInfo,
    String? locationDisplayName,
  }) {
    return Profile(
      name: name ?? this.name,
      birthday: birthday ?? this.birthday,
      gender: gender ?? this.gender,
      photos: photos ?? this.photos,
      extendedInfo: extendedInfo ?? this.extendedInfo,
      locationDisplayName: locationDisplayName ?? this.locationDisplayName,
    );
  }

  @override
  List<Object?> get props => [name, birthday, gender, photos, extendedInfo, locationDisplayName];
}
