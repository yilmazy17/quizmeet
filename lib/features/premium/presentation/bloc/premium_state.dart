import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/premium_status.dart';
import '../../domain/entities/purchasable_plan.dart';

class PremiumState extends Equatable {
  const PremiumState({
    this.isLoading = true,
    this.status,
    this.activeSubscriptionProductId,
    this.subscriptionPlans = const [],
    this.retryCreditPlans = const [],
    this.quizCreditPlans = const [],
    this.isPurchasing = false,
    this.isComplete = false,
    this.failure,
    this.actionFailure,
  });

  final bool isLoading;
  final PremiumStatus? status;

  /// The store product id of whichever subscription plan is currently
  /// active, or null if not premium / not determinable. See
  /// `PremiumRepository.fetchActiveSubscriptionProductId`.
  final String? activeSubscriptionProductId;
  final List<PurchasablePlan> subscriptionPlans;

  /// The 1/5/10 one-time retry credit packs, if configured — empty if the
  /// RevenueCat offering has none set up yet.
  final List<PurchasablePlan> retryCreditPlans;

  /// The 1/5/10 one-time quiz-solve credit packs, if configured.
  final List<PurchasablePlan> quizCreditPlans;

  final bool isPurchasing;

  /// True once a purchase/restore/credit-use succeeds — the paywall pages
  /// pop themselves on this, mirroring `QuizBuilderPage`'s `isComplete`.
  final bool isComplete;

  /// Set when the initial load fails.
  final Failure? failure;

  /// Set when a purchase/restore/credit-use action fails.
  final Failure? actionFailure;

  PremiumState copyWith({
    bool? isLoading,
    PremiumStatus? status,
    String? activeSubscriptionProductId,
    bool clearActiveSubscriptionProductId = false,
    List<PurchasablePlan>? subscriptionPlans,
    List<PurchasablePlan>? retryCreditPlans,
    List<PurchasablePlan>? quizCreditPlans,
    bool? isPurchasing,
    bool? isComplete,
    Failure? failure,
    bool clearFailure = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
  }) {
    return PremiumState(
      isLoading: isLoading ?? this.isLoading,
      status: status ?? this.status,
      activeSubscriptionProductId: clearActiveSubscriptionProductId
          ? null
          : (activeSubscriptionProductId ?? this.activeSubscriptionProductId),
      subscriptionPlans: subscriptionPlans ?? this.subscriptionPlans,
      retryCreditPlans: retryCreditPlans ?? this.retryCreditPlans,
      quizCreditPlans: quizCreditPlans ?? this.quizCreditPlans,
      isPurchasing: isPurchasing ?? this.isPurchasing,
      isComplete: isComplete ?? this.isComplete,
      failure: clearFailure ? null : (failure ?? this.failure),
      actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        status,
        activeSubscriptionProductId,
        subscriptionPlans,
        retryCreditPlans,
        quizCreditPlans,
        isPurchasing,
        isComplete,
        failure,
        actionFailure,
      ];
}
