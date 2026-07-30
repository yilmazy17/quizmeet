import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The app-wide page transition — every push, whether via [Navigator]
/// ([FadePageRoute]) or a go_router destination ([fadeTransitionPage]),
/// fades in instead of using the platform-default slide/Cupertino
/// transition.
class FadePageRoute<T> extends PageRouteBuilder<T> {
  FadePageRoute({required WidgetBuilder builder, super.settings})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 250),
        );
}

CustomTransitionPage<void> fadeTransitionPage({required LocalKey key, required Widget child}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
    transitionDuration: const Duration(milliseconds: 250),
  );
}
