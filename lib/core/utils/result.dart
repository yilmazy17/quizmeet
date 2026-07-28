import '../error/failure.dart';

/// Lightweight `Either<Failure, T>` substitute: repositories return this
/// instead of throwing, so BLoCs can pattern-match without depending on
/// data-source exception types.
sealed class Result<T> {
  const Result();

  R when<R>({
    required R Function(T value) ok,
    required R Function(Failure failure) err,
  }) {
    return switch (this) {
      Ok<T>(value: final value) => ok(value),
      Err<T>(failure: final failure) => err(failure),
    };
  }
}

class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
