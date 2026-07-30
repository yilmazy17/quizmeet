import 'package:equatable/equatable.dart';

enum AuthProviderType { google, apple, phone }

class AppUser extends Equatable {
  const AppUser({
    required this.uid,
    required this.provider,
    this.email,
    this.displayName,
    this.photoUrl,
    this.linkedProviders = const [],
  });

  final String uid;

  /// The account's anchor identity — phone once phone-primary accounts
  /// exist, per `auth-flow-spec.md`. See [linkedProviders] for the full set.
  final AuthProviderType provider;
  final String? email;
  final String? displayName;
  final String? photoUrl;

  /// Every provider currently linked to this Firebase user (from
  /// `User.providerData`), so callers can tell "phone-only, never offered
  /// account linking" apart from "already linked Google/Apple" without
  /// depending on FirebaseAuth types directly.
  final List<AuthProviderType> linkedProviders;

  @override
  List<Object?> get props => [uid, provider, email, displayName, photoUrl, linkedProviders];
}
