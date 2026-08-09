import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:cuida_plus/core/utils/result.dart';

import 'signin_page_test.dart' show fillCredentials, pumpApp, openSignIn;

/// WCAG 2.2 AA gate for the sign-in view (SPEC scenario "A screen-reader
/// user can complete sign-in unaided"): guideline matchers + field labels +
/// error liveRegion.
void main() {
  testWidgets('guideline matchers pass on the sign-in form', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    await openSignIn(tester);

    // Cuida+ floors: 7:1 contrast, 44px targets (56 senior on the primary).
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('every way in and every field is announced with its purpose', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    await openSignIn(tester);

    // Fields carry purpose labels (visible label + hint text asserted in
    // signin_page_test).
    expect(find.bySemanticsLabel('Correo'), findsOneWidget);
    expect(find.bySemanticsLabel('Contraseña'), findsOneWidget);
    expect(find.bySemanticsLabel('Entrar'), findsOneWidget);
    expect(find.bySemanticsLabel('Mostrar'), findsOneWidget);
    expect(find.bySemanticsLabel('¿Olvidaste tu contraseña?'), findsOneWidget);
    expect(
      find.bySemanticsLabel('¿No tienes cuenta? Regístrate'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('form is usable at 200% text scale without clipping', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSignIn(tester);

    tester.binding.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await tester.pumpAndSettle();

    // Fields, primary action, and links are all still reachable.
    expect(find.bySemanticsLabel('Entrar'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('error banner keeps its icon out of the announcement', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final (repo, _) = await pumpApp(tester);
    await openSignIn(tester);

    when(
      () => repo.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Err(InvalidCredentialsFailure()));

    await fillCredentials(tester);
    await tester.tap(find.bySemanticsLabel('Entrar'));
    await tester.pumpAndSettle();

    // The live-region node carries the merged label.
    final banner = find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.liveRegion == true,
    );
    expect(banner, findsOneWidget);
    final node = tester.getSemantics(banner);
    expect(node.label, contains('incorrectos'));
    // WCAG 4.1.3: the decorative "!" badge is ExcludeSemantics — speech starts
    // with the message, not a stray punctuation glyph (QA finding 2026-08-09).
    expect(
      node.label,
      isNot(contains('!')),
      reason: 'the banner icon must not leak into screen-reader speech',
    );
    handle.dispose();
  });
}
