import 'package:flutter/foundation.dart';

/// Single funnel for every error the app captures — every repository catch
/// block (via [FriendlyError]) and the global handlers wired up in
/// `main.dart` all report through here. Debug-prints for now; once
/// `firebase_crashlytics` is added, swap the body for
/// `FirebaseCrashlytics.instance.recordError(...)` — no call site anywhere
/// else in the app needs to change.
class ErrorReporter {
  const ErrorReporter._();

  static void capture(Object error, StackTrace stackTrace, {String? context, bool fatal = false}) {
    if (kDebugMode) {
      debugPrint('[ErrorReporter]${context != null ? ' ($context)' : ''}: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
    // TODO(crashlytics): once firebase_crashlytics is added —
    // FirebaseCrashlytics.instance.recordError(error, stackTrace, reason: context, fatal: fatal);
  }
}
