import 'package:equatable/equatable.dart';

import '../../domain/entities/purchasable_plan.dart';

sealed class PremiumEvent extends Equatable {
  const PremiumEvent();

  @override
  List<Object?> get props => [];
}

class PremiumStarted extends PremiumEvent {
  const PremiumStarted();
}

class PremiumPurchaseRequested extends PremiumEvent {
  const PremiumPurchaseRequested(this.plan);
  final PurchasablePlan plan;

  @override
  List<Object?> get props => [plan];
}

class PremiumRestoreRequested extends PremiumEvent {
  const PremiumRestoreRequested();
}

/// Buys one retry-credit consumable (screen 5, `RetryCreditsPaywallPage`)
/// and immediately spends it on [targetId] in one action — used when that
/// screen was opened from the retry paywall (screen 3) for a specific
/// locked pair, so the purchase both banks the rest of the pack *and*
/// clears this target's cooldown right away. Already-owned credits (no
/// purchase needed) are spent directly via
/// `PremiumRepository.useRetryCredit`, called straight from
/// `QuizSolvePage`'s failed-result "Retry" action instead of through this
/// bloc.
class PremiumRetryCreditPurchaseRequested extends PremiumEvent {
  const PremiumRetryCreditPurchaseRequested({required this.plan, required this.targetId});
  final PurchasablePlan plan;
  final String targetId;

  @override
  List<Object?> get props => [plan, targetId];
}
