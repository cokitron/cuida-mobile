import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:cuida_plus/app.dart';
import 'package:cuida_plus/core/di/providers.dart';
import 'package:cuida_plus/core/utils/result.dart';
import 'package:cuida_plus/features/auth/domain/entities/session.dart';

import 'signin_page_test.dart' show FakeAuthRepository, testSession, pumpApp;

/// SPEC journeys (welcome-signin.spec.md §Behavior contract):
/// valid login, remembered session, sign-out, wrong details, no connection.
void main() {
  testWidgets('valid login reaches home, hides every secret', (tester) async {
    final (repo, _) = await pumpApp(tester);
    when(
      () => repo.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => Ok(testSession()));

    await tester.ensureVisible(find.bySemanticsLabel('Ya tengo cuenta'));
    await tester.tap(find.bySemanticsLabel('Ya tengo cuenta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'ana@cuida.mx');
    await tester.enterText(find.byType(TextFormField).at(1), 'secreto');
    await tester.tap(find.bySemanticsLabel('Entrar'));
    await tester.pumpAndSettle();

    // Home confirms who is signed in — by name and role (SPEC).
    expect(find.text('Hola, Ana María'), findsOneWidget);
    expect(find.text('Cuidador'), findsOneWidget);
    // Neither the password nor any token is ever shown (SPEC).
    expect(find.textContaining('secreto'), findsNothing);
    expect(find.textContaining('SECRET-TOKEN-ABC'), findsNothing);
    expect(find.textContaining('SECRET-REFRESH-1'), findsNothing);
  });

  testWidgets('seeded session skips sign-in on relaunch', (tester) async {
    final repo = FakeAuthRepository();
    when(() => repo.restore()).thenAnswer((_) async => Ok(testSession()));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: const CuidaApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Straight to home; no sign-in form in between.
    expect(find.text('Hola, Ana María'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsNothing);
    verifyNever(
      () => repo.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('sign-out clears the session and returns to welcome', (
    tester,
  ) async {
    final repo = FakeAuthRepository();
    when(() => repo.restore()).thenAnswer((_) async => Ok(testSession()));
    when(() => repo.signOut()).thenAnswer((_) async => const Ok(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: const CuidaApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Cerrar sesión'));
    await tester.pumpAndSettle();

    // Back on the welcome screen; home is gone.
    expect(find.text('Comenzar'), findsOneWidget);
    expect(find.text('Hola, Ana María'), findsNothing);
    verify(() => repo.signOut()).called(1);
  });

  testWidgets('invalid credentials show one uniform live-region message', (
    tester,
  ) async {
    final (repo, _) = await pumpApp(tester);
    when(
      () => repo.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Err(InvalidCredentialsFailure()));

    await tester.ensureVisible(find.bySemanticsLabel('Ya tengo cuenta'));
    await tester.tap(find.bySemanticsLabel('Ya tengo cuenta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'ana@cuida.mx');
    await tester.enterText(find.byType(TextFormField).at(1), 'mala');
    await tester.tap(find.bySemanticsLabel('Entrar'));
    await tester.pumpAndSettle();

    // The neutral message — never reveals which field was wrong.
    const neutral =
        'Correo o contraseña incorrectos. '
        'Vuelve a intentarlo o recupérala abajo.';
    expect(find.text(neutral), findsOneWidget);
    // Announced aloud as a live region (WCAG 4.1.3), not just red text.
    final liveWrappers = tester.widgetList<Semantics>(
      find.ancestor(of: find.text(neutral), matching: find.byType(Semantics)),
    );
    expect(
      liveWrappers.any((s) => s.properties.liveRegion == true),
      isTrue,
      reason: 'the error must be announced via a live region',
    );
    // Still on the sign-in screen (no silent redirect).
    expect(find.text('Entrar'), findsOneWidget);
  });

  testWidgets('unreachable service keeps fields and offers retry', (
    tester,
  ) async {
    final (repo, _) = await pumpApp(tester);
    when(
      () => repo.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Err(NetworkFailure()));

    await tester.ensureVisible(find.bySemanticsLabel('Ya tengo cuenta'));
    await tester.tap(find.bySemanticsLabel('Ya tengo cuenta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'ana@cuida.mx');
    await tester.enterText(find.byType(TextFormField).at(1), 'secreto');
    await tester.tap(find.bySemanticsLabel('Entrar'));
    await tester.pumpAndSettle();

    // Friendly connection message in Spanish.
    expect(find.text('No pudimos conectarnos'), findsOneWidget);
    // What was typed is still there.
    expect(find.text('ana@cuida.mx'), findsOneWidget);
    expect(find.text('secreto'), findsOneWidget);

    // Retry resubmits with the same credentials.
    await tester.tap(find.bySemanticsLabel('Reintentar'));
    await tester.pumpAndSettle();
    verify(
      () => repo.signIn(email: 'ana@cuida.mx', password: 'secreto'),
    ).called(2);
  });

  testWidgets('double-tapping Entrar issues exactly one request', (
    tester,
  ) async {
    final (repo, _) = await pumpApp(tester);
    final gate = Completer<Result<Session>>();
    when(
      () => repo.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) => gate.future);

    await tester.ensureVisible(find.bySemanticsLabel('Ya tengo cuenta'));
    await tester.tap(find.bySemanticsLabel('Ya tengo cuenta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'ana@cuida.mx');
    await tester.enterText(find.byType(TextFormField).at(1), 'secreto');

    // Two taps while the first request is in flight.
    await tester.tap(find.bySemanticsLabel('Entrar'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Entrar'), warnIfMissed: false);
    await tester.pump();

    verify(
      () => repo.signIn(email: 'ana@cuida.mx', password: 'secreto'),
    ).called(1);

    gate.complete(Ok(testSession()));
    await tester.pumpAndSettle();
    expect(find.text('Hola, Ana María'), findsOneWidget);
  });

  testWidgets('unmounting mid-submit never crashes', (tester) async {
    final (repo, _) = await pumpApp(tester);
    final never = Completer<Result<Session>>();
    when(
      () => repo.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) => never.future);

    await tester.ensureVisible(find.bySemanticsLabel('Ya tengo cuenta'));
    await tester.tap(find.bySemanticsLabel('Ya tengo cuenta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'ana@cuida.mx');
    await tester.enterText(find.byType(TextFormField).at(1), 'secreto');
    await tester.tap(find.bySemanticsLabel('Entrar'));
    await tester.pump();

    // App is torn down while the request is still in flight.
    await tester.pumpWidget(const SizedBox.shrink());
    never.complete(Ok(testSession()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
