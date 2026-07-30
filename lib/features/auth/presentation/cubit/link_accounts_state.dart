import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';

class LinkAccountsState extends Equatable {
  const LinkAccountsState({
    this.isLinkingGoogle = false,
    this.isLinkingApple = false,
    this.notice,
    this.linkedProviders = const [],
  });

  final bool isLinkingGoogle;
  final bool isLinkingApple;

  /// One-shot, non-blocking — e.g. "already linked to another account".
  /// Never prevents tapping Continue.
  final Failure? notice;
  final List<AuthProviderType> linkedProviders;

  LinkAccountsState copyWith({
    bool? isLinkingGoogle,
    bool? isLinkingApple,
    Failure? notice,
    bool clearNotice = false,
    List<AuthProviderType>? linkedProviders,
  }) {
    return LinkAccountsState(
      isLinkingGoogle: isLinkingGoogle ?? this.isLinkingGoogle,
      isLinkingApple: isLinkingApple ?? this.isLinkingApple,
      notice: clearNotice ? null : (notice ?? this.notice),
      linkedProviders: linkedProviders ?? this.linkedProviders,
    );
  }

  @override
  List<Object?> get props => [isLinkingGoogle, isLinkingApple, notice, linkedProviders];
}
