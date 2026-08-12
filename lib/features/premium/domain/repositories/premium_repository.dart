import '../../../../core/utils/result.dart';
import '../entities/premium_status.dart';
import '../entities/purchasable_plan.dart';

abstract class PremiumRepository {
  Future<Result<PremiumStatus>> fetchStatus();

  /// Live version of [fetchStatus] — emits again on every change to
  /// `users/{uid}`'s `isPremium`/credit fields, whatever the source (the
  /// `revenueCatWebhook` Cloud Function, or a manual Firestore edit). UI
  /// that reflects premium state (photo blur, browse thumbnails, the
  /// Profile premium section) should prefer this over a one-shot
  /// [fetchStatus] + manual re-fetch after actions, so it reacts instantly
  /// instead of only after the next explicit refresh.
  Stream<PremiumStatus> watchStatus();

  /// The current offering's monthly/annual subscription packages, for the
  /// photo-unlock and daily-limit paywalls.
  Future<Result<List<PurchasablePlan>>> fetchSubscriptionPlans();

  /// The store product id of the subscriber's currently active premium
  /// entitlement (e.g. whichever of monthly/semiAnnual/annual is live right
  /// now), or null if not premium / not determinable. Matches
  /// [PurchasablePlan.productIdentifier] — used so an already-premium
  /// solver reopening the subscribe paywall (to change plans) doesn't see
  /// their own current plan offered back to them.
  Future<Result<String?>> fetchActiveSubscriptionProductId();

  /// The one-time "extra retry credit" consumable packs (1/5/10), if
  /// configured — empty (not an error) if none are set up yet.
  Future<Result<List<PurchasablePlan>>> fetchRetryCreditPlans();

  /// The one-time "extra quiz solve" consumable packs (1/5/10), if
  /// configured — empty (not an error) if none are set up yet.
  Future<Result<List<PurchasablePlan>>> fetchQuizCreditPlans();

  /// Buys [plan] (looked up from whichever `fetch*` call returned it).
  /// Only triggers the store transaction — `isPremium`/the credit fields on
  /// `users/{uid}` are granted server-side by the `revenueCatWebhook` Cloud
  /// Function once RevenueCat confirms the purchase, never written by this
  /// client directly (see `PremiumRepositoryImpl`'s security-model doc).
  Future<Result<void>> purchase(PurchasablePlan plan);

  /// Spends one `extraRetryCredits` to void the caller's most recent failed
  /// attempt against [targetId], clearing its cooldown so they can retry
  /// immediately. Fails if there's no credit, or nothing to unblock.
  Future<Result<void>> useRetryCredit(String targetId);

  Future<Result<void>> restorePurchases();
}
