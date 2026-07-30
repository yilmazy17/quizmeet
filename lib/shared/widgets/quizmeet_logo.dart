import 'package:flutter/material.dart';

/// The two-bubble logo mark + wordmark combo from `.logo-mark`/`.wordmark`
/// in the design system, used on the splash/sign-in screen.
class QuizmeetLogo extends StatelessWidget {
  const QuizmeetLogo({super.key, this.markSize = 60});

  final double markSize;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final blockSize = markSize * 0.6;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: markSize,
          height: markSize,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: markSize * 0.2,
                child: Container(
                  width: blockSize,
                  height: blockSize,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(13),
                      topRight: Radius.circular(13),
                      bottomRight: Radius.circular(13),
                      bottomLeft: Radius.circular(3),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: blockSize,
                  height: blockSize,
                  decoration: BoxDecoration(
                    color: colorScheme.secondary,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(13),
                      topRight: Radius.circular(13),
                      bottomRight: Radius.circular(3),
                      bottomLeft: Radius.circular(13),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        RichText(
          text: TextSpan(
            style: Theme.of(context).textTheme.headlineMedium,
            children: [
              TextSpan(text: 'Trivia', style: TextStyle(color: colorScheme.primary)),
              TextSpan(text: 'Meet', style: TextStyle(color: colorScheme.secondary)),
            ],
          ),
        ),
      ],
    );
  }
}
