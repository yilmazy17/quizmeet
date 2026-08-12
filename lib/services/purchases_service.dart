import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// Thin wrapper around the RevenueCat SDK. Repositories depend on this
/// instead of touching `Purchases` directly.
///
/// Public SDK keys come from `REVENUECAT_API_KEY_IOS` and
/// `REVENUECAT_API_KEY_ANDROID` in the gitignored `env.json`, supplied via
/// `--dart-define-from-file=env.json`. RevenueCat generates a different
/// public key for each configured app/store, so the key must match the
/// platform currently running. Until that platform's key is configured,
/// [configure] is a no-op.
class PurchasesService {
  static const _iosApiKey = String.fromEnvironment('REVENUECAT_API_KEY_IOS');
  static const _androidApiKey = String.fromEnvironment(
    'REVENUECAT_API_KEY_ANDROID',
  );

  bool _configured = false;

  String get _apiKey => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => _iosApiKey,
    TargetPlatform.android => _androidApiKey,
    _ => '',
  };

  Future<void> configure() async {
    final apiKey = _apiKey;
    if (apiKey.isEmpty || apiKey == 'YOUR_API_KEY_HERE') return;

    final configuration = PurchasesConfiguration(apiKey);
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      configuration.storeKitVersion = StoreKitVersion.storeKit1;
    }
    await Purchases.configure(configuration);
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
      if (PurchasesErrorHelper.getErrorCode(e) !=
          PurchasesErrorCode.logOutWithAnonymousUserError) {
        rethrow;
      }
    }
  }

  Future<Offerings> getOfferings() => Purchases.getOfferings();

  Future<CustomerInfo> getCustomerInfo() => Purchases.getCustomerInfo();

  Future<PurchaseResult> purchasePackage(Package package) =>
      Purchases.purchase(PurchaseParams.package(package));

  Future<CustomerInfo> restorePurchases() => Purchases.restorePurchases();

  bool isUserCancelled(Object error) =>
      error is PlatformException &&
      PurchasesErrorHelper.getErrorCode(error) ==
          PurchasesErrorCode.purchaseCancelledError;
}
