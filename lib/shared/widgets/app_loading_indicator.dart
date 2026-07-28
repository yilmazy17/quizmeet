import 'package:flutter/material.dart';

/// The single reusable loading indicator for the whole app. Every screen
/// that waits on an async BLoC state (auth, Firestore, Cloud Functions,
/// uploads, ...) should render this instead of a bespoke spinner, so
/// loading always looks and behaves the same way.
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({super.key, this.label, this.size = 28});

  final String? label;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(strokeWidth: 2.6),
          ),
          if (label != null) ...[
            const SizedBox(height: 12),
            Text(
              label!,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// Dims and blocks [child] behind a centered [AppLoadingIndicator] while
/// [isLoading] is true. Use this to keep a screen's layout mounted (so
/// scroll position / form input isn't lost) while an action is in flight,
/// e.g. submitting a form or waiting on a Cloud Function call.
class AppLoadingOverlay extends StatelessWidget {
  const AppLoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.label,
  });

  final bool isLoading;
  final Widget child;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: AbsorbPointer(
              child: ColoredBox(
                color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.72),
                child: AppLoadingIndicator(label: label),
              ),
            ),
          ),
      ],
    );
  }
}
