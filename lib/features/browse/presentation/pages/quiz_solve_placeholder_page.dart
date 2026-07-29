import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

/// Stand-in for tapping a browse candidate until the `quiz_solve` feature
/// lands (next phase per the project spec's build order).
class QuizSolvePlaceholderPage extends StatelessWidget {
  const QuizSolvePlaceholderPage({super.key, required this.candidateName});

  final String candidateName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.quizSolveComingSoonTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.quizSolveComingSoonMessage(candidateName),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
