import 'package:flutter/widgets.dart';

/// The design system's signature "bubble corner" shape: a mostly-rounded
/// rect with exactly one noticeably sharper corner. Used on avatars, cards,
/// primary buttons and chat bubbles throughout the design file.
class AppRadii {
  const AppRadii._();

  static BorderRadius bubble(
    double radius, {
    double sharp = 4,
    AppSharpCorner sharpCorner = AppSharpCorner.bottomLeft,
  }) {
    switch (sharpCorner) {
      case AppSharpCorner.bottomLeft:
        return BorderRadius.only(
          topLeft: Radius.circular(radius),
          topRight: Radius.circular(radius),
          bottomRight: Radius.circular(radius),
          bottomLeft: Radius.circular(sharp),
        );
      case AppSharpCorner.bottomRight:
        return BorderRadius.only(
          topLeft: Radius.circular(radius),
          topRight: Radius.circular(radius),
          bottomRight: Radius.circular(sharp),
          bottomLeft: Radius.circular(radius),
        );
      case AppSharpCorner.topRight:
        return BorderRadius.only(
          topLeft: Radius.circular(radius),
          topRight: Radius.circular(sharp),
          bottomRight: Radius.circular(radius),
          bottomLeft: Radius.circular(radius),
        );
    }
  }

  /// `bubble-avatar`, chat "in" bubble: 15/15/15/4.
  static final avatar = bubble(15, sharp: 4);

  /// `list-row`: 18/18/18/6.
  static final listRow = bubble(18, sharp: 6);

  /// `btn-primary`: 17/17/17/5.
  static final buttonPrimary = bubble(17, sharp: 5);

  /// `premium-card`: 22/22/22/6.
  static final premiumCard = bubble(22, sharp: 6);

  /// `option` / quiz answer row: 15/15/15/5.
  static final option = bubble(15, sharp: 5);

  /// Chat bubble sent by the current user, mirrored (sharp bottom-right).
  static final chatBubbleOut = bubble(
    15,
    sharp: 4,
    sharpCorner: AppSharpCorner.bottomRight,
  );

  /// Chat bubble received, sharp bottom-left (same as [avatar]).
  static final chatBubbleIn = avatar;

  /// Fully rounded pill, used for chips and status pills.
  static const pill = BorderRadius.all(Radius.circular(20));

  /// Standard form input / secondary button corners (no sharp corner).
  static const input = BorderRadius.all(Radius.circular(13));

  static const card = BorderRadius.all(Radius.circular(16));
}

enum AppSharpCorner { bottomLeft, bottomRight, topRight }
