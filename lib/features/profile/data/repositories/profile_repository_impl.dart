import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;

import '../../../../core/error/failure.dart';
import '../../../../core/error/friendly_error.dart';
import '../../../../core/utils/result.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/cloud_functions_service.dart';
import '../../../../services/firestore_paths.dart';
import '../../../../services/storage_service.dart';
import '../../../../shared/domain/user_photo.dart';
import '../../../onboarding/domain/entities/extended_info_options.dart';
import '../../../onboarding/domain/entities/gender.dart';
import '../../../onboarding/domain/entities/onboarding_draft.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({
    required AuthService authService,
    required StorageService storageService,
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  }) : _authService = authService,
       _storageService = storageService,
       _firestore = firestore ?? FirestorePaths.instance,
       _functions = functions ?? CloudFunctionsService.instance;

  final AuthService _authService;
  final StorageService _storageService;
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  String get _uid => _authService.currentUser!.uid;

  @override
  Future<Result<Profile>> fetchProfile() async {
    try {
      final snapshot = await FirestorePaths.userDoc(_firestore, _uid).get();
      return Ok(_profileFromData(snapshot.data() ?? const {}));
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'fetch-profile',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'fetch-profile-failed'));
    }
  }

  @override
  Stream<Result<Profile>> watchProfile() async* {
    try {
      await for (final snapshot in FirestorePaths.userDoc(
        _firestore,
        _uid,
      ).snapshots()) {
        yield Ok(_profileFromData(snapshot.data() ?? const {}));
      }
    } on FirebaseException catch (e, st) {
      yield Err(
        FriendlyError.from(
          e,
          st,
          context: 'watch-profile',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      yield Err(FriendlyError.from(e, st, context: 'watch-profile-failed'));
    }
  }

  @override
  Future<Result<void>> updateBirthday(DateTime birthday) => _update({
    'birthday': Timestamp.fromDate(birthday),
  }, context: 'update-birthday');

  @override
  Future<Result<void>> updateGender(Gender gender) =>
      _update({'gender': gender.name}, context: 'update-gender');

  @override
  Future<Result<void>> updateExtendedInfo(ExtendedInfoDraft info) => _update({
    'extendedInfo': {
      'job': _orNull(info.job),
      'school': _orNull(info.school),
      'height': info.height,
      'relationshipGoal': info.relationshipGoal?.name,
      'smoking': info.smoking?.name,
      'drinking': info.drinking?.name,
      'religion': _orNull(info.religion),
      'zodiacSign': info.zodiacSign?.name,
    },
  }, context: 'update-extended-info');

  @override
  Future<Result<UserPhoto>> uploadPhoto({
    required File file,
    required int slotIndex,
  }) async {
    try {
      final photoId =
          'photo_${DateTime.now().microsecondsSinceEpoch}_$slotIndex';
      final url = await _storageService.uploadUserPhoto(
        uid: _uid,
        photoId: photoId,
        file: file,
      );
      return Ok(UserPhoto.pending(id: photoId, url: url, order: slotIndex));
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'profile-photo-upload-failed'),
      );
    }
  }

  @override
  Future<Result<List<UserPhoto?>>> updatePhotos(List<UserPhoto?> photos) async {
    try {
      final userRef = FirestorePaths.userDoc(_firestore, _uid);
      final savedPhotos = await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(userRef);
        final existingPhotos = userPhotoSlotsFromFirestore(
          snapshot.data()?['photos'],
        );
        final existingById = {
          for (final photo in existingPhotos.whereType<UserPhoto>())
            photo.id: photo,
        };
        final mergedPhotos = <UserPhoto?>[
          for (var index = 0; index < photos.length; index++)
            if (photos[index] case final requested?)
              existingById[requested.id]?.url == requested.url
                  ? existingById[requested.id]!.copyWith(order: index)
                  : UserPhoto.pending(
                      id: requested.id,
                      url: requested.url,
                      order: index,
                    )
            else
              null,
        ];

        transaction.update(userRef, {
          'photos': userPhotoSlotsToFirestore(mergedPhotos),
        });
        return mergedPhotos;
      });
      return Ok(savedPhotos);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'update-photos',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'update-photos-failed'));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _authService.signOut();
      return const Ok(null);
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'profile-sign-out-failed'));
    }
  }

  @override
  Future<Result<void>> deleteAccount() async {
    try {
      await _functions
          .httpsCallable('deleteAccount')
          .call<Map<String, dynamic>>();
      // The Admin SDK deletion above doesn't push a local auth-state change
      // by itself (the client SDK only notices a revoked account once it
      // next tries to refresh the ID token, which could be up to an hour
      // away) — sign out locally right after so the app redirects to
      // sign-in immediately, same as a regular sign-out.
      await _authService.signOut();
      return const Ok(null);
    } on FirebaseFunctionsException catch (e, st) {
      final code = e.message ?? e.code;
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'delete-account',
          fallback: BusinessRuleFailure(code),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'delete-account-failed'));
    }
  }

  Future<Result<void>> _update(
    Map<String, dynamic> data, {
    required String context,
  }) async {
    try {
      await FirestorePaths.userDoc(_firestore, _uid).update(data);
      return const Ok(null);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: context,
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: '$context-failed'));
    }
  }

  Profile _profileFromData(Map<String, dynamic> data) {
    final extendedInfoData =
        data['extendedInfo'] as Map<String, dynamic>? ?? const {};
    return Profile(
      name: data['name'] as String? ?? '',
      birthday: (data['birthday'] as Timestamp?)?.toDate(),
      gender: _genderFromName(data['gender'] as String?),
      photos: userPhotoSlotsFromFirestore(data['photos']),
      extendedInfo: ExtendedInfoDraft(
        job: extendedInfoData['job'] as String? ?? '',
        school: extendedInfoData['school'] as String? ?? '',
        height: (extendedInfoData['height'] as num?)?.toInt(),
        relationshipGoal: _relationshipGoalFromName(
          extendedInfoData['relationshipGoal'] as String?,
        ),
        smoking: _smokingFromName(extendedInfoData['smoking'] as String?),
        drinking: _drinkingFromName(extendedInfoData['drinking'] as String?),
        religion: extendedInfoData['religion'] as String? ?? '',
        zodiacSign: _zodiacSignFromName(
          extendedInfoData['zodiacSign'] as String?,
        ),
      ),
      locationDisplayName: data['locationDisplayName'] as String?,
    );
  }

  String? _orNull(String value) => value.trim().isEmpty ? null : value.trim();

  String? _photoUrlFrom(dynamic raw) {
    final url = raw is Map ? raw['url'] : raw;
    return url is String && url.isNotEmpty ? url : null;
  }

  Gender? _genderFromName(String? name) => _findByName(Gender.values, name);

  RelationshipGoal? _relationshipGoalFromName(String? name) =>
      _findByName(RelationshipGoal.values, name);

  SmokingStatus? _smokingFromName(String? name) =>
      _findByName(SmokingStatus.values, name);
  DrinkingStatus? _drinkingFromName(String? name) =>
      _findByName(DrinkingStatus.values, name);

  ZodiacSign? _zodiacSignFromName(String? name) =>
      _findByName(ZodiacSign.values, name);

  T? _findByName<T extends Enum>(List<T> values, String? name) {
    if (name == null) return null;
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
