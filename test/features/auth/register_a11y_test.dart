import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'register_page_test.dart' show openRegister, fillRequired;
import 'signin_page_test.dart' show pumpApp;

/// WCAG 2.2 AA gate for the registration view (SPEC scenario "A screen-reader
/// user can complete registration unaided"): guideline matchers, purpose
/// labels, the design's numbered focus order 1–9, error liveRegion, 200%.
void main() {
  testWidgets('guideline matchers pass on the registration form', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    await openRegister(tester);

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('every field and all three consent boxes are announced', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    await openRegister(tester);

    expect(find.bySemanticsLabel('Nombre completo'), findsOneWidget);
    expect(find.bySemanticsLabel('Correo electrónico'), findsOneWidget);
    expect(find.bySemanticsLabel('Contraseña'), findsOneWidget);
    expect(find.bySemanticsLabel('Teléfono (opcional)'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Acepto los Términos y Condiciones'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Acepto el Aviso de Privacidad'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Acepto el uso de mi ubicación y la activación de alertas de emergencia a mi círculo',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Registrarme'), findsOneWidget);
    expect(
      find.bySemanticsLabel('¿Ya tienes cuenta? Inicia sesión'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('focus follows the design order 1–9, never jumping', (
    tester,
  ) async {
    await pumpApp(tester);
    await openRegister(tester);

    // The numbered circles in the design are focus-order annotations
    // (1–9): nombre, correo, contraseña, teléfono, T&C, privacidad,
    // ubicación/emergencias, Registrarme, link — each wrapped in a
    // NumericFocusOrder.
    final orders = tester
        .widgetList<FocusTraversalOrder>(find.byType(FocusTraversalOrder))
        .map((w) => (w.order as NumericFocusOrder).order)
        .toList();
    expect(orders, [1, 2, 3, 4, 5, 6, 7, 8, 9]);
  });

  testWidgets('consent refusal is announced as a live region', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    await openRegister(tester);
    await fillRequired(tester);

    await tester.ensureVisible(find.bySemanticsLabel('Registrarme'));
    await tester.tap(find.bySemanticsLabel('Registrarme'));
    await tester.pumpAndSettle();

    final message = find.textContaining('Debes aceptar los Términos');
    expect(message, findsOneWidget);
    final liveWrappers = tester.widgetList<Semantics>(
      find.ancestor(of: message, matching: find.byType(Semantics)),
    );
    expect(
      liveWrappers.any((s) => s.properties.liveRegion == true),
      isTrue,
      reason: 'validation errors must be announced via a live region',
    );
    handle.dispose();
  });

  testWidgets('form is usable at 200% text scale without clipping', (
    tester,
  ) async {
    await pumpApp(tester);
    await openRegister(tester);

    tester.binding.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Registrarme'), findsOneWidget);
    expect(
      find.bySemanticsLabel('¿Ya tienes cuenta? Inicia sesión'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
