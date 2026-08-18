import 'failure.dart';

/// A tiny Either: a use case either succeeds with a value or fails with a
/// [Failure]. Keeps error handling explicit instead of relying on exceptions
/// crossing layer boundaries.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;

  T? get valueOrNull => this is Success<T> ? (this as Success<T>).value : null;

  Failure? get failureOrNull =>
      this is ResultFailure<T> ? (this as ResultFailure<T>).failure : null;

  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(Failure failure) onFailure,
  }) {
    final Result<T> self = this;
    return switch (self) {
      Success<T>(value: final T v) => onSuccess(v),
      ResultFailure<T>(failure: final Failure f) => onFailure(f),
    };
  }
}

class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

class ResultFailure<T> extends Result<T> {
  const ResultFailure(this.failure);

  final Failure failure;
}
