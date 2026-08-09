import 'package:flutter_test/flutter_test.dart';

import 'package:cuida_plus/core/utils/result.dart';
import 'package:cuida_plus/features/auth/data/datasources/auth_api_datasource.dart';
import 'package:cuida_plus/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:cuida_plus/features/auth/data/storage/session_store.dart';
import 'package:cuida_plus/features/auth/domain/entities/session.dart';

/// LIVE API smoke — real execution rung (standard 06).
///
/// Talks to the running `cuida-` REST API (default `http://localhost:3000`,
/// override with `--dart-define=API_BASE_URL=...`). Proves the app's own
/// datasource → repository stack against the live server, not a fake:
///   register 201 → duplicate 409 → login 200 → wrong-password 401 (uniform)
///   → refresh rotation (old token replay rejected) → logout revocation.
///
/// Run (NOT part of the default `flutter test` suite on purpose — real
/// network):
///   flutter test integration_test/live_auth_smoke_test.dart
///
/// Creates a throwaway account per run; the email is time-unique so reruns
/// never collide with 409.
void main() {
  final ds = AuthApiDataSource();

  // In-memory store: the smoke proves the API contract; secure-storage
  // platform channels are covered by unit tests.
  final repo = AuthRepositoryImpl(datasource: ds, store: _MemoryStore());

  final runStamp = DateTime.now().millisecondsSinceEpoch;
  final email = 'smoke.$runStamp@example.com';
  const password = 'Smoke-Pass-2026!';
  const name = 'Prueba Cuida';
  const phone = '5551234567';

  late Session registered;
  late Session loggedIn;

  test(
    'live: register returns 201-shaped session (role caretaker, tokens parsed)',
    () async {
      final res = await repo.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
      expect(
        res,
        isA<Ok<Session>>(),
        reason: 'expected 201 + valid body, got: $res',
      );
      registered = (res as Ok<Session>).value;

      expect(registered.displayName, name);
      expect(registered.email, email);
      expect(registered.role, CareRole.caretaker);
      expect(registered.userId, isNotEmpty);
      expect(registered.accessToken, isNotEmpty);
      expect(registered.refreshToken, isNotEmpty);
      expect(registered.sessionId, isNotEmpty);
      expect(registered.isAccessExpired, isFalse);
    },
  );

  test(
    'live: duplicate email fails with DuplicateEmailFailure (409)',
    () async {
      final res = await repo.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
      expect(res, isA<Err<Session>>(), reason: 'expected 409, got: $res');
      expect((res as Err<Session>).failure, isA<DuplicateEmailFailure>());
    },
  );

  test(
    'live: login with the created account returns a session (200)',
    () async {
      final res = await repo.signIn(email: email, password: password);
      expect(res, isA<Ok<Session>>(), reason: 'expected 200, got: $res');
      loggedIn = (res as Ok<Session>).value;
      expect(loggedIn.userId, registered.userId);
      expect(loggedIn.accessToken, isNotEmpty);
    },
  );

  test(
    'live: wrong password → uniform InvalidCredentialsFailure (401, no field hint)',
    () async {
      final res = await repo.signIn(email: email, password: 'definitely-wrong');
      expect(res, isA<Err<Session>>(), reason: 'expected 401, got: $res');
      final failure = (res as Err<Session>).failure;
      expect(failure, isA<InvalidCredentialsFailure>());
      // Uniform message — never says which factor was wrong.
      expect(failure.message, contains('email or password'));
    },
  );

  test(
    'live: refresh rotates the pair; replaying the old token is rejected',
    () async {
      // Rotate the REGISTER session (untouched by the login tests above).
      final rotated = await ds.refresh(registered.refreshToken);
      expect(rotated.refreshToken, isNot(registered.refreshToken));
      expect(rotated.accessToken, isNotEmpty);

      // Rotation means the old refresh token is dead server-side.
      await expectLater(
        ds.refresh(registered.refreshToken),
        throwsA(isA<SessionExpiredApiException>()),
        reason: 'old token must be revoked after rotation',
      );
    },
  );

  test('live: logout revokes the session server-side', () async {
    // The stored session is `loggedIn` (login test) — untouched by the
    // rotation proof, so its refresh token is the only live key.
    final res = await repo.signOut();
    expect(
      res,
      isA<Ok<void>>(),
      reason: 'expected local+server sign-out, got: $res',
    );

    await expectLater(
      ds.refresh(loggedIn.refreshToken),
      throwsA(isA<SessionExpiredApiException>()),
      reason: 'sign-out must revoke the server session',
    );
  });
}

class _MemoryStore implements SessionStore {
  Session? _session;

  @override
  Future<Result<void>> write(Session s) async {
    _session = s;
    return const Ok(null);
  }

  @override
  Future<Result<Session?>> read() async => Ok(_session);

  @override
  Future<Result<void>> clear() async {
    _session = null;
    return const Ok(null);
  }
}
