import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:cuida_plus/core/utils/result.dart';

import 'signin_page_test.dart' show pumpApp, openSignIn, testSession;

/// Walk the app from boot to the registration form.
Future<void> openRegister(WidgetTester tester) async {
  await openSignIn(tester);
  await tester.ensureVisible(
    find.bySemanticsLabel('¿No tienes cuenta? Regístrate'),
  );
  await tester.tap(find.bySemanticsLabel('¿No tienes cuenta? Regístrate'));
  await tester.pumpAndSettle();
}

/// Fill the three required fields; phone intentionally left blank.
Future<void> fillRequired(
  WidgetTester tester, {
  String name = 'Ana María',
  String email = 'ana@cuida.mx',
  String password = 'secreto1',
}) async {
  await tester.enterText(find.byType(TextFormField).at(0), name);
  await tester.enterText(find.byType(TextFormField).at(1), email);
  await tester.enterText(find.byType(TextFormField).at(2), password);
}

/// Tick all three required consent boxes (SPEC: none can be skipped).
Future<void> tickConsent(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Acepto los Términos y Condiciones'));
  await tester.pumpAndSettle();
  await tester.tap(find.bySemanticsLabel('Acepto el Aviso de Privacidad'));
  await tester.pumpAndSettle();
  await tester.tap(
    find.bySemanticsLabel(
      'Acepto el uso de mi ubicación y la activación de alertas de emergencia a mi círculo',
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('¿No tienes cuenta? Regístrate leads to the registration form', (
    tester,
  ) async {
    await pumpApp(tester);
    await openRegister(tester);

    // Header, four fields with visible labels + hints (WCAG 3.3.2).
    expect(find.text('Crear cuenta'), findsOneWidget);
    expect(find.text('Nombre completo'), findsWidgets);
    expect(find.text('Correo electrónico'), findsWidgets);
    expect(find.text('Contraseña'), findsWidgets);
    expect(find.text('Teléfono (opcional)'), findsWidgets);
    // The 911 disclaimer is visible, not just in the trust screen.
    expect(find.textContaining('no llama al 911'), findsOneWidget);
    // Actions: Registrarme + back link.
    expect(find.bySemanticsLabel('Registrarme'), findsOneWidget);
    expect(
      find.bySemanticsLabel('¿Ya tienes cuenta? Inicia sesión'),
      findsOneWidget,
    );
  });

  testWidgets('submit refused until all three consent boxes are ticked', (
    tester,
  ) async {
    final (repo, _) = await pumpApp(tester);
    await openRegister(tester);
    await fillRequired(tester);

    // No consent at all → refused, nothing submitted.
    await tester.ensureVisible(find.bySemanticsLabel('Registrarme'));
    await tester.tap(find.bySemanticsLabel('Registrarme'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Debes aceptar los Términos'), findsOneWidget);
    verifyNever(
      () => repo.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        phone: any(named: 'phone'),
      ),
    );

    // One box ticked is still refused — none can be skipped.
    await tester.tap(
      find.bySemanticsLabel('Acepto los Términos y Condiciones'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Registrarme'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Debes aceptar los Términos'), findsOneWidget);
    verifyNever(
      () => repo.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        phone: any(named: 'phone'),
      ),
    );

    // Two of three ticked is still refused — the location/emergency waiver
    // is required too (API legal_waivers, human decision 2026-08-03).
    await tester.tap(find.bySemanticsLabel('Acepto el Aviso de Privacidad'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Registrarme'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Debes aceptar los Términos'), findsOneWidget);
    verifyNever(
      () => repo.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        phone: any(named: 'phone'),
      ),
    );

    // All three ticked → the form submits.
    when(
      () => repo.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        phone: any(named: 'phone'),
      ),
    ).thenAnswer((_) async => Ok(testSession()));
    await tester.tap(
      find.bySemanticsLabel(
        'Acepto el uso de mi ubicación y la activación de alertas de emergencia a mi círculo',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Registrarme'));
    await tester.pumpAndSettle();
    verify(
      () => repo.register(
        name: 'Ana María',
        email: 'ana@cuida.mx',
        password: 'secreto1',
        phone: null,
      ),
    ).called(1);
  });

  testWidgets('empty or invalid fields are explained, phone stays optional', (
    tester,
  ) async {
    final (repo, _) = await pumpApp(tester);
    await openRegister(tester);

    // Submit empty → every required field explains what is missing.
    await tester.ensureVisible(find.bySemanticsLabel('Registrarme'));
    await tester.tap(find.bySemanticsLabel('Registrarme'));
    await tester.pumpAndSettle();
    expect(find.text('Escribe tu nombre completo'), findsOneWidget);
    expect(find.text('Escribe tu correo electrónico'), findsOneWidget);
    expect(find.text('Escribe una contraseña'), findsOneWidget);
    verifyNever(
      () => repo.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        phone: any(named: 'phone'),
      ),
    );

    // A non-email in the email field is explained too.
    await fillRequired(tester, email: 'no-es-correo');
    await tester.ensureVisible(find.bySemanticsLabel('Registrarme'));
    await tester.tap(find.bySemanticsLabel('Registrarme'));
    await tester.pumpAndSettle();
    expect(find.text('Escribe tu correo electrónico'), findsOneWidget);

    // Valid required fields with phone blank → submitted with phone null.
    await fillRequired(tester);
    // Settle after each ensureVisible: tapping on the pre-scroll frame's
    // stale rect misses (06-testing gotcha — below-fold taps).
    await tester.ensureVisible(find.byType(CheckboxListTile).at(0));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile).at(0));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(CheckboxListTile).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile).at(1));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(CheckboxListTile).at(2));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile).at(2));
    await tester.pumpAndSettle();
    when(
      () => repo.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        phone: any(named: 'phone'),
      ),
    ).thenAnswer((_) async => Ok(testSession()));
    await tester.ensureVisible(find.bySemanticsLabel('Registrarme'));
    await tester.tap(find.bySemanticsLabel('Registrarme'));
    await tester.pumpAndSettle();
    verify(
      () => repo.register(
        name: 'Ana María',
        email: 'ana@cuida.mx',
        password: 'secreto1',
        phone: null,
      ),
    ).called(1);
  });

  testWidgets('¿Ya tienes cuenta? Inicia sesión returns to the sign-in form', (
    tester,
  ) async {
    await pumpApp(tester);
    await openRegister(tester);

    await tester.ensureVisible(
      find.bySemanticsLabel('¿Ya tienes cuenta? Inicia sesión'),
    );
    await tester.tap(find.bySemanticsLabel('¿Ya tienes cuenta? Inicia sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Crear cuenta'), findsNothing);
  });
}
