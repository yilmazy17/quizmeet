import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:purchases_flutter/purchases_flutter.dart'
    show Offerings, Package;

import '../../../../core/error/error_reporter.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/friendly_error.dart';
import '../../../../core/utils/result.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/cloud_functions_service.dart';
import '../../../../services/firestore_paths.dart';
import '../../../../services/purchases_service.dart';
import '../../domain/entities/premium_status.dart';
import '../../domain/entities/purchasable_plan.dart';
import '../../domain/repositories/premium_repository.dart';

/// Expects three separate RevenueCat offerings — [_premiumOfferingId],
/// [_quizCreditOfferingId], [_retryCreditOfferingId] — rather than one
/// "current" offering holding everything: subscriptions, quiz credits, and
/// retry credits are each merchandised on their own paywall screen with
/// their own package set, so they're configured as their own offerings in
/// the dashboard. [_premiumOfferingId] needs `monthly`/`sixMonth`/`annual`
/// package types (entitlement `TriviaMeet Premium` — only the
/// `revenueCatWebhook` Cloud Function needs that identifier, this client
/// never checks entitlements directly); the other two need the custom,
/// non-subscription consumable packages named in
/// [_quizCreditPackageQuantities]/[_retryCreditPackageQuantities] — see the
/// paywall pages for what each unlocks.
///
/// **Security model**: `isPremium`/`extraQuizCredits`/`extraRetryCredits`
/// are granted *only* by the `revenueCatWebhook` Cloud Function, driven by
/// a real, RevenueCat-verified purchase event — never written by this
/// client. `firestore.rules` denies client writes to those three fields on
/// `users/{uid}` entirely, so a modified app can't self-grant premium or
/// credits by writing to Firestore directly; [purchase] below only ever
/// triggers the actual store transaction. `fetchStatus` reads Firestore's
/// `isPremium` alone — no local RevenueCat SDK cross-check — so it's a
/// single, always-authoritative source of truth that never disagrees with
/// itself: a fresh subscribe reflects with the same few-second webhook
/// delay `ProfilePage`'s post-purchase poll already tolerates, and a manual
/// Firestore edit (or the webhook revoking on `EXPIRATION`) is reflected
/// immediately instead of being masked by a stale local SDK cache.
class PremiumRepositoryImpl implements PremiumRepository {
  PremiumRepositoryImpl({
    required AuthService authService,
    required PurchasesService purchasesService,
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  }) : _authService = authService,
       _purchasesService = purchasesService,
       _firestore = firestore ?? FirestorePaths.instance,
       _functions = functions ?? CloudFunctionsService.instance;

  final AuthService _authService;
  final PurchasesService _purchasesService;
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  /// RevenueCat entitlement identifier — must match
  /// `PREMIUM_ENTITLEMENT_ID` in `functions/src/index.ts` exactly, since
  /// that's what the dashboard has configured. Only used here to read the
  /// *currently* active subscription's product id off `CustomerInfo` for
  /// [fetchActiveSubscriptionProductId] — the webhook (server-side) is still
  /// the only place `isPremium` itself is ever granted.
  static const _premiumEntitlementId = 'TriviaMeet Premium';

  static const _premiumOfferingId = 'premium';
  static const _quizCreditOfferingId = 'quiz_credit';
  static const _retryCreditOfferingId = 'retry_credit';

  /// Custom package identifier -> how many quiz-solve credits it grants —
  /// must be configured with these exact identifiers in the
  /// [_quizCreditOfferingId] offering.
  static const _quizCreditPackageQuantities = {
    'quiz_credit_1': 1,
    'quiz_credit_5': 5,
    'quiz_credit_10': 10,
  };

  /// Same idea as [_quizCreditPackageQuantities], for the one-time "extra
  /// retry credit" packs offered by the retry paywall (screen 5), in
  /// [_retryCreditOfferingId].
  static const _retryCreditPackageQuantities = {
    'retry_credit_1': 1,
    'retry_credit_5': 5,
    'retry_credit_10': 10,
  };

  String get _uid => _authService.currentUser!.uid;

  @override
  Future<Result<PremiumStatus>> fetchStatus() async {
    try {
      final snapshot = await FirestorePaths.userDoc(_firestore, _uid).get();
      return Ok(_toStatus(snapshot.data()));
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'fetch-premium-status',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'fetch-premium-status-failed'),
      );
    }
  }

  @override
  Stream<PremiumStatus> watchStatus() {
    // The shell has several simultaneous premium listeners. During sign-out
    // Firebase Auth becomes null just before Flutter disposes that shell, so
    // Firestore can deliver one final permission-denied event to each one.
    // Own the subscription here so that expected event closes quietly and
    // never escapes into raw `.listen()` consumers or the global zone.
    late final StreamController<PremiumStatus> controller;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? subscription;

    controller = StreamController<PremiumStatus>(
      onListen: () {
        subscription = FirestorePaths.userDoc(_firestore, _uid)
            .snapshots()
            .listen(
              (snapshot) => controller.add(_toStatus(snapshot.data())),
              onError: (Object error, StackTrace stackTrace) {
                final signedOutPermissionError =
                    _authService.currentUser == null &&
                    error is FirebaseException &&
                    error.code == 'permission-denied';
                if (!signedOutPermissionError) {
                  ErrorReporter.capture(
                    error,
                    stackTrace,
                    context: 'watch-premium-status',
                  );
                }
                if (!controller.isClosed) {
                  controller.close();
                }
              },
            );
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  PremiumStatus _toStatus(Map<String, dynamic>? data) {
    final map = data ?? const {};
    return PremiumStatus(
      isPremium: map['isPremium'] == true,
      extraRetryCredits: (map['extraRetryCredits'] as num?)?.toInt() ?? 0,
      extraQuizCredits: (map['extraQuizCredits'] as num?)?.toInt() ?? 0,
      dailySolveCount: (map['dailySolveCount'] as num?)?.toInt() ?? 0,
      dailySolveResetAt: (map['dailySolveResetAt'] as Timestamp?)?.toDate(),
    );
  }

  @override
  Future<Result<List<PurchasablePlan>>> fetchSubscriptionPlans() async {
    try {
      final offering = (await _purchasesService.getOfferings()).getOffering(
        _premiumOfferingId,
      );
      if (offering == null) return const Ok([]);
      final plans = <PurchasablePlan>[];
      if (offering.monthly != null)
        plans.add(_toPlan(offering.monthly!, PlanPeriod.monthly));
      if (offering.sixMonth != null)
        plans.add(_toPlan(offering.sixMonth!, PlanPeriod.semiAnnual));
      if (offering.annual != null)
        plans.add(_toPlan(offering.annual!, PlanPeriod.annual));
      return Ok(plans);
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'fetch-subscription-plans-failed'),
      );
    }
  }

  @override
  Future<Result<String?>> fetchActiveSubscriptionProductId() async {
    try {
      final info = await _purchasesService.getCustomerInfo();
      final entitlement = info.entitlements.active[_premiumEntitlementId];
      return Ok(entitlement?.productIdentifier);
    } catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'fetch-active-subscription-product-id-failed',
        ),
      );
    }
  }

  @override
  Future<Result<List<PurchasablePlan>>> fetchRetryCreditPlans() async {
    try {
      final offering = (await _purchasesService.getOfferings()).getOffering(
        _retryCreditOfferingId,
      );
      if (offering == null) return const Ok([]);
      final plans = <PurchasablePlan>[];
      for (final entry in _retryCreditPackageQuantities.entries) {
        final package = _findPackage(offering.availablePackages, entry.key);

        if (package != null) {
          plans.add(
            _toPlan(package, PlanPeriod.oneTime, quantity: entry.value),
          );
        }
      }
      return Ok(plans);
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'fetch-retry-credit-plans-failed'),
      );
    }
  }

  @override
  Future<Result<List<PurchasablePlan>>> fetchQuizCreditPlans() async {
    try {
      final offering = (await _purchasesService.getOfferings()).getOffering(
        _quizCreditOfferingId,
      );
      if (offering == null) return const Ok([]);
      final plans = <PurchasablePlan>[];
      for (final entry in _quizCreditPackageQuantities.entries) {
        final package = _findPackage(offering.availablePackages, entry.key);
        if (package != null)
          plans.add(
            _toPlan(package, PlanPeriod.oneTime, quantity: entry.value),
          );
      }
      return Ok(plans);
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'fetch-quiz-credit-plans-failed'),
      );
    }
  }

  @override
  Future<Result<void>> purchase(PurchasablePlan plan) async {
    try {
      // The plan's package can live in any of the three offerings
      // depending on which paywall it came from, so search across all of
      // them rather than assuming one "current" offering holds everything.
      final offerings = await _purchasesService.getOfferings();
      final package = _findPackageInAnyOffering(offerings, plan.identifier);
      if (package == null) return const Err(NotFoundFailure('plan-not-found'));

      // That's it — granting `isPremium`/the credit fields is entirely the
      // `revenueCatWebhook` Cloud Function's job now (see the class doc),
      // triggered by RevenueCat once it independently confirms this
      // transaction with the store. Writing them here directly would let
      // any client call `purchase()` semantics without ever completing a
      // real store transaction.
      await _purchasesService.purchasePackage(package);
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
      await _functions
          .httpsCallable('useRetryCredit')
          .call<Map<String, dynamic>>({'targetId': targetId});
      return const Ok(null);
    } on FirebaseFunctionsException catch (e, st) {
      final code = e.message ?? e.code;
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'use-retry-credit',
          fallback: BusinessRuleFailure(code),
        ),
      );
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
      return Err(
        FriendlyError.from(e, st, context: 'restore-purchases-failed'),
      );
    }
  }

  Package? _findPackage(List<Package> packages, String identifier) {
    for (final package in packages) {
      if (package.identifier == identifier) return package;
    }
    return null;
  }

  Package? _findPackageInAnyOffering(Offerings offerings, String identifier) {
    for (final offering in offerings.all.values) {
      final package = _findPackage(offering.availablePackages, identifier);
      if (package != null) return package;
    }
    return null;
  }

  PurchasablePlan _toPlan(
    Package package,
    PlanPeriod period, {
    int quantity = 1,
  }) {
    return PurchasablePlan(
      identifier: package.identifier,
      productIdentifier: package.storeProduct.identifier,
      priceString: package.storeProduct.priceString,
      period: period,
      quantity: quantity,
    );
  }
}
