import 'dart:async';

import 'package:flutter/foundation.dart';

/// Bridges a Bloc's state stream to go_router's `refreshListenable`, so the
/// router re-evaluates `redirect` on every auth state change.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
