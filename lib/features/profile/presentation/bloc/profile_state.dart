import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/profile.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.isLoading = false,
    this.profile,
    this.uploadingSlots = const {},
    this.failure,
    this.actionFailure,
    this.isSigningOut = false,
    this.isDeletingAccount = false,
  });

  final bool isLoading;
  final Profile? profile;
  final Set<int> uploadingSlots;

  /// Set when the initial fetch fails.
  final Failure? failure;

  /// Set when an individual field edit fails to save (distinct from
  /// [failure]) — surfaced as a one-off SnackBar, not a full-page error.
  final Failure? actionFailure;

  final bool isSigningOut;
  final bool isDeletingAccount;

  ProfileState copyWith({
    bool? isLoading,
    Profile? profile,
    Set<int>? uploadingSlots,
    Failure? failure,
    bool clearFailure = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
    bool? isSigningOut,
    bool? isDeletingAccount,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      profile: profile ?? this.profile,
      uploadingSlots: uploadingSlots ?? this.uploadingSlots,
      failure: clearFailure ? null : (failure ?? this.failure),
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
      isSigningOut: isSigningOut ?? this.isSigningOut,
      isDeletingAccount: isDeletingAccount ?? this.isDeletingAccount,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    profile,
    uploadingSlots,
    failure,
    actionFailure,
    isSigningOut,
    isDeletingAccount,
  ];
}
