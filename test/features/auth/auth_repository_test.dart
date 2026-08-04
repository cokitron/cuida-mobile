import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:cuida_plus/core/utils/result.dart';
import 'package:cuida_plus/features/auth/data/datasources/auth_api_datasource.dart';
import 'package:cuida_plus/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:cuida_plus/features/auth/data/storage/session_store.dart';
import 'package:cuida_plus/features/auth/domain/entities/session.dart';

class _FakeDataSource extends Mock implements AuthApiDataSource {}

class _FakeStore extends Mock implements SessionStore {}

Session _session({bool expired = false}) => Session(
  userId: 'u1',
  email: 'ana@cuida.mx',
  displayName: 'Ana María',
  role: CareRole.caretaker,
  accessToken: 'access-1',
  refreshToken: 'refresh-1',
  sessionId: 's1',
  expiresAt: DateTime.now().add(
    expired ? const Duration(minutes: -1) : const Duration(hours: 1),
  ),
);

void main() {
  late _FakeDataSource ds;
  late _FakeStore store;
  late AuthRepositoryImpl repo;

  setUp(() {
    ds = _FakeDataSource();
    store = _FakeStore();
    repo = AuthRepositoryImpl(datasource: ds, store: store);
    registerFallbackValue(_session());
  });

  group('signIn', () {
    test('maps a successful login to Ok and persists the session', () async {
      final session = _session();
      when(
        () => ds.login('ana@cuida.mx', 'secreto'),
      ).thenAnswer((_) async => session);
      when(() => store.write(any())).thenAnswer((_) async => const Ok(null));

      final result = await repo.signIn(
        email: 'ana@cuida.mx',
        password: 'secreto',
      );

      expect(result, isA<Ok<Session>>());
      expect((result as Ok<Session>).value.accessToken, 'access-1');
      verify(() => store.write(session)).called(1);
    });

    test('401 maps to InvalidCredentialsFailure and stores nothing', () async {
      when(
        () => ds.login(any(), any()),
      ).thenThrow(const InvalidCredentialsApiException());

      final result = await repo.signIn(email: 'a@b.c', password: 'x');

      expect(result, isA<Err<Session>>());
      expect(
        (result as Err<Session>).failure,
        isA<InvalidCredentialsFailure>(),
      );
      verifyNever(() => store.write(any()));
    });

    test('offline maps to NetworkFailure', () async {
      when(() => ds.login(any(), any())).thenThrow(const NetworkApiException());

      final result = await repo.signIn(email: 'a@b.c', password: 'x');

      expect((result as Err<Session>).failure, isA<NetworkFailure>());
    });

    test(
      'storage failure surfaces as StorageFailure, never a kept session',
      () async {
        when(() => ds.login(any(), any())).thenAnswer((_) async => _session());
        when(
          () => store.write(any()),
        ).thenAnswer((_) async => const Err(StorageFailure()));

        final result = await repo.signIn(email: 'a@b.c', password: 'x');

        expect((result as Err<Session>).failure, isA<StorageFailure>());
      },
    );
  });

  group('register', () {
    test(
      'maps a successful registration to Ok and persists the session',
      () async {
        final session = _session();
        when(
          () => ds.register(
            name: 'Ana María',
            email: 'ana@cuida.mx',
            password: 'secreto',
            phone: null,
          ),
        ).thenAnswer((_) async => session);
        when(() => store.write(any())).thenAnswer((_) async => const Ok(null));

        final result = await repo.register(
          name: 'Ana María',
          email: 'ana@cuida.mx',
          password: 'secreto',
          phone: null,
        );

        expect(result, isA<Ok<Session>>());
        expect((result as Ok<Session>).value.displayName, 'Ana María');
        verify(() => store.write(session)).called(1);
      },
    );

    test('409 maps to DuplicateEmailFailure and stores nothing', () async {
      when(
        () => ds.register(
          name: any(named: 'name'),
          email: any(named: 'email'),
          password: any(named: 'password'),
          phone: any(named: 'phone'),
        ),
      ).thenThrow(const DuplicateEmailApiException());

      final result = await repo.register(
        name: 'Ana',
        email: 'tomada@cuida.mx',
        password: 'x',
      );

      expect(result, isA<Err<Session>>());
      expect((result as Err<Session>).failure, isA<DuplicateEmailFailure>());
      verifyNever(() => store.write(any()));
    });

    test('offline maps to NetworkFailure', () async {
      when(
        () => ds.register(
          name: any(named: 'name'),
          email: any(named: 'email'),
          password: any(named: 'password'),
          phone: any(named: 'phone'),
        ),
      ).thenThrow(const NetworkApiException());

      final result = await repo.register(
        name: 'Ana',
        email: 'a@b.c',
        password: 'x',
      );

      expect((result as Err<Session>).failure, isA<NetworkFailure>());
    });

    test(
      'storage failure surfaces as StorageFailure, no kept session',
      () async {
        when(
          () => ds.register(
            name: any(named: 'name'),
            email: any(named: 'email'),
            password: any(named: 'password'),
            phone: any(named: 'phone'),
          ),
        ).thenAnswer((_) async => _session());
        when(
          () => store.write(any()),
        ).thenAnswer((_) async => const Err(StorageFailure()));

        final result = await repo.register(
          name: 'Ana',
          email: 'a@b.c',
          password: 'x',
        );

        expect((result as Err<Session>).failure, isA<StorageFailure>());
      },
    );
  });

  group('restore', () {
    test('no stored session → Ok(null), no network', () async {
      when(() => store.read()).thenAnswer((_) async => const Ok(null));

      final result = await repo.restore();

      expect(result, isA<Ok<Session?>>());
      expect((result as Ok<Session?>).value, isNull);
      verifyNever(() => ds.refresh(any()));
    });

    test('fresh stored session → returned without network', () async {
      final session = _session();
      when(() => store.read()).thenAnswer((_) async => Ok(session));

      final result = await repo.restore();

      expect((result as Ok<Session?>).value, same(session));
      verifyNever(() => ds.refresh(any()));
    });

    test('expired access → refresh rotates pair and persists', () async {
      final stored = _session(expired: true);
      when(() => store.read()).thenAnswer((_) async => Ok(stored));
      when(() => ds.refresh('refresh-1')).thenAnswer(
        (_) async => RefreshedTokens(
          accessToken: 'access-2',
          refreshToken: 'refresh-2',
          sessionId: 's2',
          expiresAt: DateTime.now().add(const Duration(hours: 1)),
        ),
      );
      when(() => store.write(any())).thenAnswer((_) async => const Ok(null));

      final result = await repo.restore();

      final fresh = (result as Ok<Session?>).value!;
      expect(fresh.accessToken, 'access-2');
      expect(fresh.refreshToken, 'refresh-2');
      expect(fresh.displayName, 'Ana María'); // profile survives rotation
      verify(() => store.write(any())).called(1);
    });

    test('dead refresh token → clears storage, signs out (Ok null)', () async {
      final stored = _session(expired: true);
      when(() => store.read()).thenAnswer((_) async => Ok(stored));
      when(
        () => ds.refresh(any()),
      ).thenThrow(const SessionExpiredApiException());
      when(() => store.clear()).thenAnswer((_) async => const Ok(null));

      final result = await repo.restore();

      expect((result as Ok<Session?>).value, isNull);
      verify(() => store.clear()).called(1);
    });

    test('offline refresh → Ok(null) but stored session survives', () async {
      final stored = _session(expired: true);
      when(() => store.read()).thenAnswer((_) async => Ok(stored));
      when(() => ds.refresh(any())).thenThrow(const NetworkApiException());

      final result = await repo.restore();

      expect((result as Ok<Session?>).value, isNull);
      verifyNever(() => store.clear());
      verifyNever(() => store.write(any()));
    });
  });

  group('signOut', () {
    test(
      'clears storage and best-effort logs out with the access token',
      () async {
        final session = _session();
        when(() => store.read()).thenAnswer((_) async => Ok(session));
        when(() => ds.logout('access-1')).thenAnswer((_) async {});
        when(() => store.clear()).thenAnswer((_) async => const Ok(null));

        final result = await repo.signOut();

        expect(result, isA<Ok<void>>());
        verify(() => ds.logout('access-1')).called(1);
        verify(() => store.clear()).called(1);
      },
    );

    test('local sign-out still succeeds when the API is unreachable', () async {
      final session = _session();
      when(() => store.read()).thenAnswer((_) async => Ok(session));
      when(() => ds.logout(any())).thenThrow(const NetworkApiException());
      when(() => store.clear()).thenAnswer((_) async => const Ok(null));

      final result = await repo.signOut();

      expect(result, isA<Ok<void>>());
      verify(() => store.clear()).called(1);
    });
  });
}
