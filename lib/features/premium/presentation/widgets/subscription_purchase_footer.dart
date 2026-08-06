import 'package:flutter/material.dart';

import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_legal_notice.dart';

class SubscriptionPurchaseFooter extends StatelessWidget {
  const SubscriptionPurchaseFooter({
    super.key,
    required this.isLoading,
    required this.onRestore,
  });

  final bool isLoading;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                l10n.subscriptionRenewalNote,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.quizmeetColors.muted,
                ),
              ),
            ),
            const SizedBox(width: 6),
            TextButton(
              onPressed: isLoading ? null : onRestore,
              child: Text(l10n.restorePurchasesAction),
            ),
          ],
        ),
        const SizedBox(height: 2),
        const AppLegalNotice(),
      ],
    );
  }
}
