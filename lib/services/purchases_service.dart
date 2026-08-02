import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// Thin wrapper around the RevenueCat SDK. Repositories depend on this
/// instead of touching `Purchases` directly.
///
/// The API key comes from `REVENUECAT_API_KEY` in `env.json` (gitignored)
/// via `--dart-define-from-file=env.json` — same pattern as
/// `GOOGLE_MAPS_API_KEY`, see `location_repository_impl.dart`. RevenueCat's
/// Flutter quickstart issues a single cross-platform project key that
/// works for both iOS and Android (the SDK detects which store it's 
/// running under at runtime) — unlike the older per-store-key model, no
/// `Platform.isIOS` branching is needed here. Until a real key is filled
/// in, [configure] is a no-op (offerings/purchase calls will fail —
/// expected until a RevenueCat project + products exist).
class PurchasesService {
  static const _apiKey = String.fromEnvironment('REVENUECAT_API_KEY');

  bool _configured = false; 

  Future<void> configure() async {
    if (_apiKey.isEmpty || _apiKey == 'YOUR_API_KEY_HERE') return;
    await Purchases.configure(PurchasesConfiguration(_apiKey)
    ..storeKitVersion = StoreKitVersion.storeKit1);
    _configured = true;
  }

  /// Aliases the RevenueCat subscriber to our own Firebase uid, so purchase
  /// history follows the account rather than the device. Called once auth
  /// resolves; a no-op if [configure] never ran (no API key yet).
  Future<void> logIn(String uid) async {
    if (!_configured) return;
    await Purchases.logIn(uid);
  }

  Future<void> logOut() async {
    if (!_configured) return;
    try {
      await Purchases.logOut();
    } on PlatformException catch (e) {
      // No identified RevenueCat subscriber to log out of — e.g. a fresh
      // install/launch where `logIn` never ran this session, or a session
      // that already ended. `AuthBloc._onUserChanged` awaits this with no
      // try/catch of its own, so letting this escape blocks it from ever
      // emitting `AuthState.unauthenticated()`, stranding the app on the
      // splash screen indefinitely. Nothing to undo, so swallow just this
      // one expected case and rethrow anything else.
      if (PurchasesErrorHelper.getErrorCode(e) != PurchasesErrorCode.logOutWithAnonymousUserError) rethrow;
    }
  }

  Future<Offerings> getOfferings() => Purchases.getOfferings();

  Future<PurchaseResult> purchasePackage(Package package) => Purchases.purchase(PurchaseParams.package(package));

  Future<CustomerInfo> restorePurchases() => Purchases.restorePurchases();

  bool isUserCancelled(Object error) =>
      error is PlatformException &&
      PurchasesErrorHelper.getErrorCode(error) == PurchasesErrorCode.purchaseCancelledError;
}
