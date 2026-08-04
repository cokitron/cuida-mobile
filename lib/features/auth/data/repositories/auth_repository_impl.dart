import '../../../../core/utils/result.dart';
import '../../domain/entities/session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_api_datasource.dart';
import '../storage/session_store.dart';

/// Maps API outcomes to typed `Result`s; persists sessions in secure storage
/// (standard 01: catch at the boundary, no exceptions reach presentation).
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthApiDataSource datasource,
    required SessionStore store,
  }) : this._(datasource, store);

  AuthRepositoryImpl._(this._ds, this._store);
  final AuthApiDataSource _ds;
  final SessionStore _store;

  @override
  Future<Result<Session>> signIn({
    required String email,
    required String password,
  }) async {
    final Session session;
    try {
      session = await _ds.login(email, password);
    } on ApiException catch (e) {
      return Err(toFailure(e));
    }
    return switch (await _store.write(session)) {
      Ok<void>() => Ok(session),
      // Never keep a session we can't store.
      Err<void>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<Session>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final Session session;
    try {
      session = await _ds.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
    } on ApiException catch (e) {
      return Err(toFailure(e));
    }
    return switch (await _store.write(session)) {
      Ok<void>() => Ok(session),
      Err<void>(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<Session?>> restore() async {
    return switch (await _store.read()) {
      Err<Session?>(:final failure) => Err(failure),
      Ok<Session?>(:final value) => _restoreStored(value),
    };
  }

  Future<Result<Session?>> _restoreStored(Session? session) async {
    if (session == null) return const Ok(null);
    if (!session.isAccessExpired) return Ok(session);

    // Access token expired — rotate via the refresh token.
    try {
      final tokens = await _ds.refresh(session.refreshToken);
      final fresh = _withTokens(session, tokens);
      return switch (await _store.write(fresh)) {
        Ok<void>() => Ok(fresh),
        Err<void>(:final failure) => Err(failure),
      };
    } on SessionExpiredApiException {
      // Dead session — clear and treat as signed out (re-login needed).
      await _store.clear();
      return const Ok(null);
    } on ApiException {
      // Offline / server trouble: keep the stored session, sign-in screen.
      return const Ok(null);
    }
  }

  @override
  Future<Result<void>> signOut() async {
    final stored = await _store.read();
    switch (stored) {
      case Ok<Session?>(:final value?) when value.accessToken.isNotEmpty:
        try {
          // Best effort — never blocks local sign-out.
          await _ds.logout(value.accessToken);
        } on ApiException {
          // Offline sign-out: local state still clears below.
        }
      case _:
        break;
    }
    return switch (await _store.clear()) {
      Ok<void>() => const Ok(null),
      Err<void>(:final failure) => Err(failure),
    };
  }

  Session _withTokens(Session session, RefreshedTokens tokens) => Session(
    userId: session.userId,
    email: session.email,
    displayName: session.displayName,
    role: session.role,
    accessToken: tokens.accessToken,
    refreshToken: tokens.refreshToken,
    sessionId: tokens.sessionId,
    expiresAt: tokens.expiresAt,
  );
}
