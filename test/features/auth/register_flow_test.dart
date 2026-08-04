import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:cuida_plus/core/utils/result.dart';
import 'package:cuida_plus/features/auth/domain/entities/session.dart';

import 'register_page_test.dart' show fillRequired, openRegister;
import 'signin_page_test.dart' show pumpApp, testSession;

/// SPEC journeys (registration rows): success reaches home signed in, a
/// duplicate account fails safely, no connection keeps fields + retries —
/// plus the adversarial pair (double-tap, unmount mid-request).
void main() {
  testWidgets('valid registration reaches home signed in, no secret shown', (
    tester,
  ) async {
    final (repo, _) = await pumpApp(tester);
    await openRegister(tester);
    await fillRequired(tester);
    when(
      () => repo.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        phone: any(named: 'phone'),
      ),
    ).thenAnswer((_) async => Ok(testSession()));

    await tester.tap(
      find.bySemanticsLabel('Acepto los Términos y Condiciones'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Acepto el Aviso de Privacidad'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.bySemanticsLabel(
        'Acepto el uso de mi ubicación y la activación de alertas de emergencia a mi círculo',
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.bySemanticsLabel('Registrarme'));
    await tester.tap(find.bySemanticsLabel('Registrarme'));
    await tester.pumpAndSettle();

    // Home confirms who is signed in.
    expect(find.text('Hola, Ana María'), findsOneWidget);
    expect(find.text('Cuidador'), findsOneWidget);
    // No password, no tokens ever on screen.
    expect(find.textContaining('secreto'), findsNothing);
    expect(find.textContaining('SECRET-TOKEN-ABC'), findsNothing);
    expect(find.textContaining('SECRET-REFRESH-1'), findsNothing);
  });

  testWidgets('duplicate email shows the safe already-exists message', (
    tester,
  ) async {
    final (repo, _) = await pumpApp(tester);
    await openRegister(tester);
    await fillRequired(tester);
    when(
      () => repo.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        phone: any(named: 'phone'),
      ),
    ).thenAnswer((_) async => const Err(DuplicateEmailFailure()));

    await tester.tap(
      find.bySemanticsLabel('Acepto los Términos y Condiciones'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Acepto el Aviso de Privacidad'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.bySemanticsLabel(
        'Acepto el uso de mi ubicación y la activación de alertas de emergencia a mi círculo',
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.bySemanticsLabel('Registrarme'));
    await tester.tap(find.bySemanticsLabel('Registrarme'));
    await tester.pumpAndSettle();

    // Safe, neutral — discloses only that the email exists (SPEC).
    final message =
        'Ya existe una cuenta con este correo. Inicia sesión en su lugar.';
    expect(find.text(message), findsOneWidget);
    // Announced aloud as a live region (WCAG 4.1.3).
    final liveWrappers = tester.widgetList<Semantics>(
      find.ancestor(of: find.text(message), matching: find.byType(Semantics)),
    );
    expect(
      liveWrappers.any((s) => s.properties.liveRegion == true),
      isTrue,
      reason: 'the duplicate-account message must be a live region',
    );
    // Still on the form — no silent redirect.
    expect(find.text('Crear cuenta'), findsOneWidget);
  });

  testWidgets('no connection keeps every field and offers retry', (
    tester,
  ) async {
    final (repo, _) = await pumpApp(tester);
    await openRegister(tester);
    await fillRequired(tester);
    when(
      () => repo.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        phone: any(named: 'phone'),
      ),
    ).thenAnswer((_) async => const Err(NetworkFailure()));

    await tester.tap(
      find.bySemanticsLabel('Acepto los Términos y Condiciones'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Acepto el Aviso de Privacidad'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.bySemanticsLabel(
        'Acepto el uso de mi ubicación y la activación de alertas de emergencia a mi círculo',
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.bySemanticsLabel('Registrarme'));
    await tester.tap(find.bySemanticsLabel('Registrarme'));
    await tester.pumpAndSettle();

    // Friendly connection message.
    expect(find.text('No pudimos conectarnos'), findsOneWidget);
    // Everything typed is still there.
    expect(find.text('Ana María'), findsOneWidget);
    expect(find.text('ana@cuida.mx'), findsOneWidget);
    expect(find.text('secreto1'), findsOneWidget);

    // Retry resubmits with the same details.
    await tester.ensureVisible(find.bySemanticsLabel('Reintentar'));
    await tester.tap(find.bySemanticsLabel('Reintentar'));
    await tester.pumpAndSettle();
    verify(
      () => repo.register(
        name: 'Ana María',
        email: 'ana@cuida.mx',
        password: 'secreto1',
        phone: null,
      ),
    ).called(2);
  });

  testWidgets('double-tapping Registrarme issues exactly one request', (
    tester,
  ) async {
    final (repo, _) = await pumpApp(tester);
    await openRegister(tester);
    await fillRequired(tester);
    final gate = Completer<Result<Session>>();
    when(
      () => repo.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        phone: any(named: 'phone'),
      ),
    ).thenAnswer((_) => gate.future);

    await tester.tap(
      find.bySemanticsLabel('Acepto los Términos y Condiciones'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Acepto el Aviso de Privacidad'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.bySemanticsLabel(
        'Acepto el uso de mi ubicación y la activación de alertas de emergencia a mi círculo',
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.bySemanticsLabel('Registrarme'));

    await tester.tap(find.bySemanticsLabel('Registrarme'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Registrarme'), warnIfMissed: false);
    await tester.pump();

    verify(
      () => repo.register(
        name: 'Ana María',
        email: 'ana@cuida.mx',
        password: 'secreto1',
        phone: null,
      ),
    ).called(1);

    gate.complete(Ok(testSession()));
    await tester.pumpAndSettle();
    expect(find.text('Hola, Ana María'), findsOneWidget);
  });

  testWidgets('unmounting mid-register never crashes', (tester) async {
    final (repo, _) = await pumpApp(tester);
    await openRegister(tester);
    await fillRequired(tester);
    final never = Completer<Result<Session>>();
    when(
      () => repo.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        phone: any(named: 'phone'),
      ),
    ).thenAnswer((_) => never.future);

    await tester.tap(
      find.bySemanticsLabel('Acepto los Términos y Condiciones'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Acepto el Aviso de Privacidad'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.bySemanticsLabel(
        'Acepto el uso de mi ubicación y la activación de alertas de emergencia a mi círculo',
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.bySemanticsLabel('Registrarme'));
    await tester.tap(find.bySemanticsLabel('Registrarme'));
    await tester.pump();

    // App torn down while the request is in flight.
    await tester.pumpWidget(const SizedBox.shrink());
    never.complete(Ok(testSession()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
