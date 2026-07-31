import 'package:flutter/material.dart';

import '../../../core/theme/quizmeet_colors.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Stand-in body for a bottom-tab destination whose real feature hasn't
/// landed yet (Chat, My Quizzes, Profile) — swap out per-tab as each phase
/// ships.
class NotImplementedPage extends StatelessWidget {
  const NotImplementedPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          l10n.notImplementedMessage,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: brand.muted),
        ),
      ),
    );
  }
}
