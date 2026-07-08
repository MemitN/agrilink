/// A lightweight Result type so service calls return explicit success or
/// failure instead of throwing. This matters once `ApiClient` is swapped
/// for real HTTP calls — network failures, 401s, and validation errors all
/// flow through the same shape that screens already know how to render.
sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok<T>;
  const factory Result.error(String message) = Err<T>;

  bool get isOk => this is Ok<T>;

  R when<R>({
    required R Function(T value) ok,
    required R Function(String message) error,
  }) {
    final self = this;
    if (self is Ok<T>) return ok(self.value);
    if (self is Err<T>) return error(self.message);
    throw StateError('Unreachable');
  }
}

class Ok<T> extends Result<T> {
  final T value;
  const Ok(this.value);
}

class Err<T> extends Result<T> {
  final String message;
  const Err(this.message);
}
