import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:purchases_flutter/purchases_flutter.dart' show Package;

import '../../../../core/error/failure.dart';
import '../../../../core/error/friendly_error.dart';
import '../../../../core/utils/result.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/firestore_paths.dart';
import '../../../../services/purchases_service.dart';
import '../../domain/entities/premium_status.dart';
import '../../domain/entities/purchasable_plan.dart';
import '../../domain/repositories/premium_repository.dart';

/// Expects the RevenueCat dashboard's *current offering* to contain
/// `monthly`/`sixMonth`/`annual` package types (for subscriptions,
/// entitlement `premium`) and the custom, non-subscription consumable
/// packages named in
/// [_quizCreditPackageQuantities]/[_retryCreditPackageQuantities] — see the
/// paywall pages for what each unlocks.
///
/// **Security note**: `isPremium`/`extraRetryCredits` are written directly
/// by this client right after a purchase succeeds, for instant UI feedback
/// — same trust level as every other field on `users/{uid}` (already fully
/// owner-writable, see `firestore.rules`). This is *not* the authoritative
/// source of truth for a production launch: wire RevenueCat's webhook or
/// Firebase integration to set these fields server-side before shipping,
/// so a modified client can't self-grant premium. `submitQuizAttempt`'s
/// Cloud Function already trusts `isPremium` for its cooldown-bypass logic.
class PremiumRepositoryImpl implements PremiumRepository {
  PremiumRepositoryImpl({
    required AuthService authService,
    required PurchasesService purchasesService,
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  })  : _authService = authService,
        _purchasesService = purchasesService,
        _firestore = firestore ?? FirestorePaths.instance,
        _functions = functions ?? FirebaseFunctions.instance;

  final AuthService _authService;
  final PurchasesService _purchasesService;
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  /// Custom package identifier -> how many quiz-solve credits it grants —
  /// must be configured with these exact identifiers in the RevenueCat
  /// dashboard's current offering.
  static const _quizCreditPackageQuantities = {
    'quiz_credits_1': 1,
    'quiz_credits_5': 5,
    'quiz_credits_10': 10,
  };

  /// Same idea as [_quizCreditPackageQuantities], for the one-time "extra
  /// retry credit" packs offered by the retry paywall (screen 5).
  static const _retryCreditPackageQuantities = {
    'retry_credits_1': 1,
    'retry_credits_5': 5,
    'retry_credits_10': 10,
  };

  String get _uid => _authService.currentUser!.uid;

  @override
  Future<Result<PremiumStatus>> fetchStatus() async {
    try {
      final snapshot = await FirestorePaths.userDoc(_firestore, _uid).get();
      final data = snapshot.data() ?? const {};
      return Ok(PremiumStatus(
        isPremium: data['isPremium'] == true,
        extraRetryCredits: (data['extraRetryCredits'] as num?)?.toInt() ?? 0,
        extraQuizCredits: (data['extraQuizCredits'] as num?)?.toInt() ?? 0,
        dailySolveCount: (data['dailySolveCount'] as num?)?.toInt() ?? 0,
        dailySolveResetAt: (data['dailySolveResetAt'] as Timestamp?)?.toDate(),
      ));
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'fetch-premium-status', fallback: UnknownFailure(e.message ?? e.code)),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'fetch-premium-status-failed'));
    }
  }

  @override
  Future<Result<List<PurchasablePlan>>> fetchSubscriptionPlans() async {
    try {
      final offering = (await _purchasesService.getOfferings()).current;
      if (offering == null) return const Ok([]);
      final plans = <PurchasablePlan>[];
      if (offering.monthly != null) plans.add(_toPlan(offering.monthly!, PlanPeriod.monthly));
      if (offering.sixMonth != null) plans.add(_toPlan(offering.sixMonth!, PlanPeriod.semiAnnual));
      if (offering.annual != null) plans.add(_toPlan(offering.annual!, PlanPeriod.annual));
      return Ok(plans);
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'fetch-subscription-plans-failed'));
    }
  }

  @override
  Future<Result<List<PurchasablePlan>>> fetchRetryCreditPlans() async {
    try {
      final offering = (await _purchasesService.getOfferings()).current;
      if (offering == null) return const Ok([]);
      final plans = <PurchasablePlan>[];
      for (final entry in _retryCreditPackageQuantities.entries) {
        final package = _findPackage(offering.availablePackages, entry.key);
        if (package != null) plans.add(_toPlan(package, PlanPeriod.oneTime, quantity: entry.value));
      }
      return Ok(plans);
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'fetch-retry-credit-plans-failed'));
    }
  }

  @override
  Future<Result<List<PurchasablePlan>>> fetchQuizCreditPlans() async {
    try {
      final offering = (await _purchasesService.getOfferings()).current;
      if (offering == null) return const Ok([]);
      final plans = <PurchasablePlan>[];
      for (final entry in _quizCreditPackageQuantities.entries) {
        final package = _findPackage(offering.availablePackages, entry.key);
        if (package != null) plans.add(_toPlan(package, PlanPeriod.oneTime, quantity: entry.value));
      }
      return Ok(plans);
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'fetch-quiz-credit-plans-failed'));
    }
  }

  @override
  Future<Result<void>> purchase(PurchasablePlan plan) async {
    try {
      final offering = (await _purchasesService.getOfferings()).current;
      final package = offering == null ? null : _findPackage(offering.availablePackages, plan.identifier);
      if (package == null) return const Err(NotFoundFailure('plan-not-found'));

      await _purchasesService.purchasePackage(package);

      if (plan.period == PlanPeriod.oneTime) {
        final creditField =
            _retryCreditPackageQuantities.containsKey(plan.identifier) ? 'extraRetryCredits' : 'extraQuizCredits';
        await FirestorePaths.userDoc(_firestore, _uid)
            .set({creditField: FieldValue.increment(plan.quantity)}, SetOptions(merge: true));
      } else {
        await FirestorePaths.userDoc(_firestore, _uid).set({'isPremium': true}, SetOptions(merge: true));
      }
      return const Ok(null);
    } catch (e, st) {
      if (_purchasesService.isUserCancelled(e)) {
        return const Err(BusinessRuleFailure('purchase-cancelled'));
      }
      return Err(FriendlyError.from(e, st, context: 'purchase-failed'));
    }
  }

  @override
  Future<Result<void>> useRetryCredit(String targetId) async {
    try {
      await _functions.httpsCallable('useRetryCredit').call<Map<String, dynamic>>({'targetId': targetId});
      return const Ok(null);
    } on FirebaseFunctionsException catch (e, st) {
      final code = e.message ?? e.code;
      return Err(FriendlyError.from(e, st, context: 'use-retry-credit', fallback: BusinessRuleFailure(code)));
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'use-retry-credit-failed'));
    }
  }

  @override
  Future<Result<void>> restorePurchases() async {
    try {
      await _purchasesService.restorePurchases();
      return const Ok(null);
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'restore-purchases-failed'));
    }
  }

  Package? _findPackage(List<Package> packages, String identifier) {
    for (final package in packages) {
      if (package.identifier == identifier) return package;
    }
    return null;
  }

  PurchasablePlan _toPlan(Package package, PlanPeriod period, {int quantity = 1}) {
    return PurchasablePlan(
      identifier: package.identifier,
      priceString: package.storeProduct.priceString,
      period: period,
      quantity: quantity,
    );
  }
}
