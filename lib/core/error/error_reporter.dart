import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Single funnel for every error the app captures — every repository catch
/// block (via [FriendlyError]) and the global handlers wired up in
/// `main.dart` all report through here. Debug-prints locally and forwards
/// to Crashlytics — no other call site in the app needs to know about
/// either sink.
class ErrorReporter {
  const ErrorReporter._();

  static void capture(Object error, StackTrace stackTrace, {String? context, bool fatal = false}) {
    if (kDebugMode) {
      debugPrint('[ErrorReporter]${context != null ? ' ($context)' : ''}: $error');
      debugPrintStack(stackTrace: stackTrace);
    } else {
      FirebaseCrashlytics.instance.recordError(
        error,
        stackTrace,
        reason: context,
        fatal: fatal,
      );
    }
  }
}
