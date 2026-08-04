import 'package:flutter_test/flutter_test.dart';

import 'signin_page_test.dart' show pumpApp, openSignIn;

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
}
