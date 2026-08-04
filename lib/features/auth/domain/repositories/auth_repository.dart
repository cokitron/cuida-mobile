import '../../../../core/utils/result.dart';
import '../entities/session.dart';

/// Auth boundary the presentation talks to (standard 01 — presentation
/// depends on this abstraction, never on the datasource).
abstract interface class AuthRepository {
  /// Exchanges email+password for a session. `InvalidCredentialsFailure`
  /// on 401 (uniform), `NetworkFailure` when unreachable.
  Future<Result<Session>> signIn({
    required String email,
    required String password,
  });

  /// Creates an account and signs the person in. `DuplicateEmailFailure`
  /// when the email already exists (safe message, no other disclosure),
  /// `NetworkFailure` when unreachable.
  Future<Result<Session>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  });

  /// Restores the persisted session for this device. Returns `null` when
  /// there is nothing stored or the stored session can no longer be
  /// refreshed (dead sessions are cleared). Network failures keep the
  /// stored session intact and return `null`.
  Future<Result<Session?>> restore();

  /// Best-effort server logout, always clears local storage afterwards.
  Future<Result<void>> signOut();
}
