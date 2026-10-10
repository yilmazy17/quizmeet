import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:triviameet/core/utils/result.dart';
import 'package:triviameet/features/onboarding/domain/entities/gender.dart';
import 'package:triviameet/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:triviameet/features/profile/domain/entities/profile.dart';
import 'package:triviameet/features/profile/domain/repositories/profile_repository.dart';
import 'package:triviameet/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:triviameet/features/profile/presentation/bloc/profile_event.dart';
import 'package:triviameet/shared/domain/user_photo.dart';

void main() {
  test('profile updates when photo moderation changes', () async {
    final repository = _WatchProfileRepository();
    final bloc = ProfileBloc(repository);
    addTearDown(bloc.close);
    addTearDown(repository.close);

    bloc.add(const ProfileStarted());
    repository.emit(_profile(UserPhotoStatus.pending));
    await bloc.stream.firstWhere(
      (state) => state.profile?.photos.first?.status == UserPhotoStatus.pending,
    );

    final approvedState = bloc.stream.firstWhere(
      (state) =>
          state.profile?.photos.first?.status == UserPhotoStatus.approved,
    );
    repository.emit(_profile(UserPhotoStatus.approved));

    expect((await approvedState).profile?.photos.first?.isVerified, isTrue);
  });
}

Profile _profile(UserPhotoStatus status) => Profile(
  name: 'User',
  birthday: null,
  gender: null,
  photos: [
    UserPhoto(
      id: 'photo',
      url: 'https://example.com/photo.jpg',
      isVerified: status == UserPhotoStatus.approved,
      status: status,
      order: 0,
    ),
    null,
    null,
    null,
    null,
  ],
  extendedInfo: const ExtendedInfoDraft(),
  locationDisplayName: null,
);

class _WatchProfileRepository implements ProfileRepository {
  final _controller = StreamController<Result<Profile>>();

  void emit(Profile profile) => _controller.add(Ok(profile));
  Future<void> close() => _controller.close();

  @override
  Stream<Result<Profile>> watchProfile() => _controller.stream;

  @override
  Future<Result<Profile>> fetchProfile() => throw UnimplementedError();

  @override
  Future<Result<void>> updateBirthday(DateTime birthday) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> updateGender(Gender gender) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> updateExtendedInfo(ExtendedInfoDraft info) =>
      throw UnimplementedError();

  @override
  Future<Result<UserPhoto>> uploadPhoto({
    required File file,
    required int slotIndex,
  }) => throw UnimplementedError();

  @override
  Future<Result<List<UserPhoto?>>> updatePhotos(List<UserPhoto?> photos) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> signOut() => throw UnimplementedError();

  @override
  Future<Result<void>> deleteAccount() => throw UnimplementedError();
}
