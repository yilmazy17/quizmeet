import 'package:equatable/equatable.dart';

enum AuthProviderType { google, apple, phone }

class AppUser extends Equatable {
  const AppUser({
    required this.uid,
    required this.provider,
    this.email,
    this.displayName,
    this.photoUrl,
  });

  final String uid;
  final AuthProviderType provider;
  final String? email;
  final String? displayName;
  final String? photoUrl;

  @override
  List<Object?> get props => [uid, provider, email, displayName, photoUrl];
}
