import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/domain/user_photo.dart';
import '../../domain/repositories/profile_repository.dart';
import 'profile_event.dart';
import 'profile_state.dart';

/// Every field edit here is fire-and-forget-with-optimistic-update: the
/// local `profile` is updated immediately so the UI reflects the change
/// without a round trip, and the write happens in the background — an
/// [ProfileState.actionFailure] surfaces if it fails, but nothing rolls the
/// local edit back (matches the "inline autosave" shape the user asked
/// for, not a form with a separate save step).
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(this._repository) : super(const ProfileState()) {
    on<ProfileStarted>(_onStarted);
    on<ProfileSnapshotReceived>(_onSnapshotReceived);
    on<ProfileBirthdayChanged>(_onBirthdayChanged);
    on<ProfileGenderChanged>(_onGenderChanged);
    on<ProfileExtendedInfoChanged>(_onExtendedInfoChanged);
    on<ProfilePhotoPicked>(_onPhotoPicked, transformer: sequential());
    on<ProfilePhotoRemoved>(_onPhotoRemoved);
    on<ProfileSignOutRequested>(_onSignOutRequested);
    on<ProfileDeleteAccountRequested>(_onDeleteAccountRequested);
  }

  final ProfileRepository _repository;
  StreamSubscription? _profileSubscription;

  Future<void> _onStarted(
    ProfileStarted event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearFailure: true));
    await _profileSubscription?.cancel();
    _profileSubscription = _repository.watchProfile().listen(
      (result) => add(ProfileSnapshotReceived(result)),
    );
  }

  void _onSnapshotReceived(
    ProfileSnapshotReceived event,
    Emitter<ProfileState> emit,
  ) {
    event.result.when(
      ok: (profile) => emit(state.copyWith(profile: profile, isLoading: false)),
      err: (failure) =>
          emit(state.copyWith(isLoading: false, failure: failure)),
    );
  }

  @override
  Future<void> close() async {
    await _profileSubscription?.cancel();
    return super.close();
  }

  Future<void> _onBirthdayChanged(
    ProfileBirthdayChanged event,
    Emitter<ProfileState> emit,
  ) async {
    final profile = state.profile;
    if (profile == null) return;
    emit(
      state.copyWith(
        profile: profile.copyWith(birthday: event.birthday),
        clearActionFailure: true,
      ),
    );
    final result = await _repository.updateBirthday(event.birthday);
    result.when(
      ok: (_) {},
      err: (failure) => emit(state.copyWith(actionFailure: failure)),
    );
  }

  Future<void> _onGenderChanged(
    ProfileGenderChanged event,
    Emitter<ProfileState> emit,
  ) async {
    final profile = state.profile;
    if (profile == null) return;
    emit(
      state.copyWith(
        profile: profile.copyWith(gender: event.gender),
        clearActionFailure: true,
      ),
    );
    final result = await _repository.updateGender(event.gender);
    result.when(
      ok: (_) {},
      err: (failure) => emit(state.copyWith(actionFailure: failure)),
    );
  }

  Future<void> _onExtendedInfoChanged(
    ProfileExtendedInfoChanged event,
    Emitter<ProfileState> emit,
  ) async {
    final profile = state.profile;
    if (profile == null) return;
    final updated = profile.extendedInfo.copyWith(
      job: event.job,
      school: event.school,
      height: event.height,
      relationshipGoal: event.relationshipGoal,
      smoking: event.smoking,
      drinking: event.drinking,
      religion: event.religion,
      zodiacSign: event.zodiacSign,
    );
    emit(
      state.copyWith(
        profile: profile.copyWith(extendedInfo: updated),
        clearActionFailure: true,
      ),
    );
    final result = await _repository.updateExtendedInfo(updated);
    result.when(
      ok: (_) {},
      err: (failure) => emit(state.copyWith(actionFailure: failure)),
    );
  }

  Future<void> _onPhotoPicked(
    ProfilePhotoPicked event,
    Emitter<ProfileState> emit,
  ) async {
    if (state.profile == null) return;
    emit(
      state.copyWith(
        uploadingSlots: {...state.uploadingSlots, event.slotIndex},
        clearActionFailure: true,
      ),
    );

    final uploadResult = await _repository.uploadPhoto(
      file: event.file,
      slotIndex: event.slotIndex,
    );
    await uploadResult.when(
      // Reads `state.photos` fresh here (not a value captured before the
      // upload's `await`) so a second photo picked concurrently while this
      // one was still uploading isn't silently overwritten — matches
      // `OnboardingBloc._onPhotoPicked`'s same safeguard.
      ok: (photo) async {
        final photos = [...?state.profile?.photos];
        photos[event.slotIndex] = photo;
        await _savePhotos(photos, event.slotIndex, emit);
      },
      err: (failure) async {
        emit(
          state.copyWith(
            uploadingSlots: {...state.uploadingSlots}..remove(event.slotIndex),
            actionFailure: failure,
          ),
        );
      },
    );
  }

  Future<void> _onPhotoRemoved(
    ProfilePhotoRemoved event,
    Emitter<ProfileState> emit,
  ) async {
    if (state.profile == null) return;
    final photos = [...?state.profile?.photos];
    if (photos.whereType<UserPhoto>().length <= kMinimumUserPhotoCount) return;
    photos[event.slotIndex] = null;
    emit(state.copyWith(clearActionFailure: true));
    await _savePhotos(photos, event.slotIndex, emit);
  }

  Future<void> _savePhotos(
    List<UserPhoto?> photos,
    int slotIndex,
    Emitter<ProfileState> emit,
  ) async {
    final profile = state.profile;
    if (profile == null) return;
    final result = await _repository.updatePhotos(photos);
    result.when(
      ok: (savedPhotos) => emit(
        state.copyWith(
          profile: profile.copyWith(photos: savedPhotos),
          uploadingSlots: {...state.uploadingSlots}..remove(slotIndex),
        ),
      ),
      err: (failure) => emit(
        state.copyWith(
          uploadingSlots: {...state.uploadingSlots}..remove(slotIndex),
          actionFailure: failure,
        ),
      ),
    );
  }

  Future<void> _onSignOutRequested(
    ProfileSignOutRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isSigningOut: true, clearActionFailure: true));
    final result = await _repository.signOut();
    result.when(
      ok: (_) {},
      err: (failure) =>
          emit(state.copyWith(isSigningOut: false, actionFailure: failure)),
    );
  }

  Future<void> _onDeleteAccountRequested(
    ProfileDeleteAccountRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isDeletingAccount: true, clearActionFailure: true));
    final result = await _repository.deleteAccount();
    result.when(
      ok: (_) {},
      err: (failure) => emit(
        state.copyWith(isDeletingAccount: false, actionFailure: failure),
      ),
    );
  }
}
