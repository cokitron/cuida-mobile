import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuida_plus/app.dart';
import 'package:cuida_plus/core/theme/tokens.dart';

/// Phase 2, view 1 — acceptance stream (SPEC scenario 1 + 2:
/// "A warm welcome with the Cuida+ brand", "Signing in starts from
/// 'Ya tengo cuenta'"). Design source: Figma `welcome-hero` (43-6),
/// UX revision 2026-08-01: CTA is "Comenzar", leads to the trust screen.
void main() {
  Widget buildApp() => const ProviderScope(child: CuidaApp());

  testWidgets('shows brand, hero, value cards, two actions', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Brand + tagline on the warm cream background.
    expect(find.text('Cuida+'), findsOneWidget);
    expect(
      find.text('El cuidado de tu familia, siempre cerca'),
      findsOneWidget,
    );
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, AppColors.warm50);

    // Hero image is present and announced to screen readers, not silent.
    expect(
      find.bySemanticsLabel('Personas mayores acompañadas por su familia'),
      findsOneWidget,
    );

    // Three value cards.
    expect(find.text('Coordina el cuidado'), findsOneWidget);
    expect(
      find.text('Organiza medicamentos, citas y tareas entre toda la familia.'),
      findsOneWidget,
    );
    expect(find.text('Siempre conectados'), findsOneWidget);
    expect(find.text('Fácil para todos'), findsOneWidget);

    // Primary action + link, each announced with its purpose.
    expect(find.bySemanticsLabel('Comenzar'), findsOneWidget);
    expect(find.bySemanticsLabel('Ya tengo cuenta'), findsOneWidget);

    // Big enough to tap — senior floor 56dp for the primary, >= 44 link.
    final primary = tester.getSize(find.bySemanticsLabel('Comenzar'));
    final link = tester.getSize(find.bySemanticsLabel('Ya tengo cuenta'));
    expect(primary.height, greaterThanOrEqualTo(TouchTargets.senior));
    expect(primary.width, greaterThanOrEqualTo(64));
    expect(link.height, greaterThanOrEqualTo(44));

    // Accessibility gate (WCAG 2.2 AA — Cuida+ floors: 7:1, 44px targets).
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('Ya tengo cuenta leads to the sign-in form', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // The link sits below the fold on the 600px test surface — scroll first.
    await tester.ensureVisible(find.bySemanticsLabel('Ya tengo cuenta'));
    await tester.tap(find.bySemanticsLabel('Ya tengo cuenta'));
    await tester.pumpAndSettle();

    // The welcome screen is gone; the sign-in view took its place.
    expect(find.text('Comenzar'), findsNothing);
    expect(find.text('Iniciar sesión'), findsOneWidget);
  });

  testWidgets('Comenzar leads to the trust screen', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.bySemanticsLabel('Comenzar'));
    await tester.tap(find.bySemanticsLabel('Comenzar'));
    await tester.pumpAndSettle();

    // View 2 (s00-2 trust) — UX revision 2026-08-01.
    expect(find.text('Familias confían en Cuida+'), findsOneWidget);
  });
}
