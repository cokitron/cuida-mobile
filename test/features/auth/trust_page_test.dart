import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuida_plus/app.dart';
import 'package:cuida_plus/core/theme/tokens.dart';

/// Phase 2, view 2 — acceptance stream (SPEC scenario:
/// "The trust screen builds confidence and sets expectations").
/// Design source: Figma `s00-2-welcome-trust` (43-49), UX revision 2026-08-01
/// (clean brand header — no "Confianza" pill; "Comenzar" CTA).
void main() {
  Widget buildApp() => const ProviderScope(child: CuidaApp());

  Future<void> openTrust(WidgetTester tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.bySemanticsLabel('Comenzar'));
    await tester.tap(find.bySemanticsLabel('Comenzar'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows brand, stats card, 911 notice, two actions', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openTrust(tester);

    // Clean header: the Cuida+ brand only.
    expect(find.text('Cuida+'), findsOneWidget);
    expect(find.text('Confianza'), findsNothing);

    // Social-proof card.
    expect(find.text('+2,000'), findsOneWidget);
    expect(find.text('Familias confían en Cuida+'), findsOneWidget);
    expect(
      find.text(
        'La plataforma de cuidado familiar de mayor crecimiento en México '
        'y LATAM para la tranquilidad del hogar.',
      ),
      findsOneWidget,
    );

    // Critical notice: no automatic 911.
    expect(find.text('Aviso Importante'), findsOneWidget);
    expect(
      find.text(
        'Cuida+ no llama al 911 automáticamente. Solo se notifica de '
        'inmediato a tu círculo de cuidado registrado.',
      ),
      findsOneWidget,
    );

    // Primary action (senior-floor 56dp) + link.
    expect(find.bySemanticsLabel('Comenzar'), findsOneWidget);
    expect(find.bySemanticsLabel('Ya tengo cuenta'), findsOneWidget);
    final primary = tester.getSize(find.bySemanticsLabel('Comenzar'));
    expect(primary.height, greaterThanOrEqualTo(TouchTargets.senior));

    // Accessibility gate (WCAG 2.2 AA — Cuida+ floors: 7:1, 44px targets).
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('Comenzar leads to role selection', (tester) async {
    await openTrust(tester);

    await tester.ensureVisible(find.bySemanticsLabel('Comenzar'));
    await tester.tap(find.bySemanticsLabel('Comenzar'));
    await tester.pumpAndSettle();

    expect(find.text('¿Quién eres?'), findsOneWidget);
  });

  testWidgets('Ya tengo cuenta leads to the sign-in form', (tester) async {
    await openTrust(tester);

    await tester.ensureVisible(find.bySemanticsLabel('Ya tengo cuenta'));
    await tester.tap(find.bySemanticsLabel('Ya tengo cuenta'));
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sesión'), findsOneWidget);
  });
}
