import 'error_reporter.dart';
import 'failure.dart';

/// Every unexpected exception a repository catches should be turned into a
/// [Failure] through here — never construct `UnknownFailure(...)` directly
/// in a `catch` block. Reports the raw error via [ErrorReporter] first (so
/// nothing a repository catches is ever silently swallowed), then returns
/// [fallback] if the caller already knows a more specific [Failure] for
/// this error (e.g. a Firebase error-code mapping), or a generic
/// [UnknownFailure] keyed off [context] otherwise.
class FriendlyError {
  const FriendlyError._();

  static Failure from(Object error, StackTrace stackTrace, {String? context, Failure? fallback}) {
    ErrorReporter.capture(error, stackTrace, context: context);
    return fallback ?? UnknownFailure(context ?? error.toString());
  }
}
