import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/purchasable_plan.dart';
import 'plan_tile.dart';

/// The "1 Month / 6 Months / 12 Months" tile row shared by every
/// subscription paywall (screens 1, 2, 3, 6) — [plans] is whatever subset
/// of the three tiers is actually configured in RevenueCat (a missing
/// `sixMonth` product just leaves that tile out, rather than the whole row
/// breaking). Renders top-badges for the semi-annual/annual savings and a
/// gradient fill on [selectedIndex]'s tile; the screen supplies its own
/// single "Subscribe" button below, which purchases `plans[selectedIndex]`.
class SubscriptionTierPicker extends StatelessWidget {
  const SubscriptionTierPicker({
    super.key,
    required this.plans,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<PurchasablePlan> plans;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < plans.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: PlanTile(
              title: _titleFor(plans[i].period, l10n),
              priceLabel: _priceLabelFor(plans[i], l10n),
              badge: _badgeFor(plans[i].period, l10n),
              selected: i == selectedIndex,
              onTap: () => onSelect(i),
            ),
          ),
        ],
      ],
    );
  }

  String _titleFor(PlanPeriod period, AppLocalizations l10n) =>
      switch (period) {
        PlanPeriod.monthly => l10n.planMonthlyTitle,
        PlanPeriod.semiAnnual => l10n.planSemiAnnualTitle,
        PlanPeriod.annual => l10n.planAnnualTitle,
        PlanPeriod.oneTime => '',
      };

  String? _badgeFor(PlanPeriod period, AppLocalizations l10n) =>
      switch (period) {
        PlanPeriod.semiAnnual => l10n.planSemiAnnualBadge,
        PlanPeriod.annual => l10n.planAnnualBadge,
        _ => null,
      };

  String _priceLabelFor(PurchasablePlan plan, AppLocalizations l10n) =>
      switch (plan.period) {
        PlanPeriod.monthly => l10n.planMonthlyPriceLabel(plan.priceString),
        PlanPeriod.semiAnnual => l10n.planSemiAnnualPriceLabel(
          plan.priceString,
        ),
        PlanPeriod.annual => l10n.planAnnualPriceLabel(plan.priceString),
        PlanPeriod.oneTime => plan.priceString,
      };
}
