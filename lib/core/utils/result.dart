/// Typed results at data/domain boundaries (standard 01 — no raw try/catch
/// leaking to widgets). `Ok`/`Err` map API outcomes; presentation switches.
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}

sealed class Failure {
  const Failure(this.message);
  final String message;
}

/// The server said the email/password pair is wrong — uniform, never says
/// which field (no account enumeration, SPEC scenario "one safe message").
final class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure([super.m = 'Invalid email or password']);
}

/// The service could not be reached (offline, DNS, timeout).
final class NetworkFailure extends Failure {
  const NetworkFailure([super.m = 'No connection']);
}

/// The server answered but not with what we expected (5xx, malformed body).
final class ServerFailure extends Failure {
  const ServerFailure([super.m = 'Server error']);
}

/// The session expired or was revoked and cannot be refreshed.
final class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure([super.m = 'Session expired']);
}

/// Secure storage could not be read/written.
final class StorageFailure extends Failure {
  const StorageFailure([super.m = 'Storage error']);
}

/// Registration hit an email that already has an account (409). The message
/// discloses only that — no other details (SPEC: "A duplicate account fails
/// safely").
final class DuplicateEmailFailure extends Failure {
  const DuplicateEmailFailure([
    super.m = 'An account already exists for this email',
  ]);
}
