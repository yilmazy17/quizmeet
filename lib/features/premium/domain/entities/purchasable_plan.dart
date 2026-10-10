import 'package:equatable/equatable.dart';

enum PlanPeriod { monthly, semiAnnual, annual, oneTime }

/// A purchasable RevenueCat package, reduced to what the paywall UI needs
/// to render — keeps `package:purchases_flutter` types out of the domain
/// layer, same as every other repository here wrapping its SDK.
class PurchasablePlan extends Equatable {
  const PurchasablePlan({
    required this.identifier,
    required this.productIdentifier,
    required this.priceString,
    required this.period,
    this.quantity = 1,
  });

  /// The RevenueCat package identifier — passed back to
  /// `PremiumRepository.purchase()` to buy this exact plan.
  final String identifier;

  /// The underlying store product id (App Store/Play product), used to
  /// match this plan against `PremiumRepository.fetchActiveSubscriptionProductId()`
  /// — unlike [identifier], this is stable across offerings and is what
  /// RevenueCat's `CustomerInfo.activeSubscriptions` reports.
  final String productIdentifier;

  /// Localized, store-formatted price (e.g. "₺79,99").
  final String priceString;

  final PlanPeriod period;

  /// For [PlanPeriod.oneTime] plans that grant a stackable credit (quiz
  /// solve credits, retry credits): how many units this purchase grants.
  /// Ignored for subscriptions.
  final int quantity;

  @override
  List<Object?> get props => [identifier, productIdentifier, priceString, period, quantity];
}
