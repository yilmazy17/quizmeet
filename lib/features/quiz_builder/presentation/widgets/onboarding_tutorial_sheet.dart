import 'package:flutter/material.dart';

import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../domain/entities/onboarding_tutorial_content.dart';

class OnboardingTutorialSheet {
  const OnboardingTutorialSheet._();

  static Future<void> show(
    BuildContext context,
    OnboardingTutorialContent content,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      isDismissible: false,
      builder: (sheetContext) => _TutorialSheetBody(content: content),
    );
  }
}

class _TutorialSheetBody extends StatelessWidget {
  const _TutorialSheetBody({required this.content});

  final OnboardingTutorialContent content;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        4,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              content.title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 14),
            Text(
              content.body,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: brand.muted,
                height: 1.45,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 24),
            AppPrimaryButton(
              label: l10n.continueAction,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
