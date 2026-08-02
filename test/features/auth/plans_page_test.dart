import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuida_plus/app.dart';
import 'package:cuida_plus/core/theme/tokens.dart';

/// Phase 2, view 4 — acceptance stream (SPEC scenario:
/// "Choosing a plan happens before signing up (caregiver path)").
/// Design source: Figma `welcome-plans` (43-83), UX revision 2026-08-01:
/// arrow-only back + centered brand header; all plan CTAs lead to sign-in.
void main() {
  Widget buildApp() => const ProviderScope(child: CuidaApp());

  Future<void> openPlans(WidgetTester tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.bySemanticsLabel('Comenzar'));
    await tester.tap(find.bySemanticsLabel('Comenzar'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.bySemanticsLabel('Comenzar'));
    await tester.tap(find.bySemanticsLabel('Comenzar'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.bySemanticsLabel(
        'Soy cuidador, Cuido a un familiar o ser querido. '
        'Quiero coordinar su cuidado con mi familia.',
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows arrow-back, brand, two plans, skip link', (tester) async {
    final handle = tester.ensureSemantics();
    await openPlans(tester);

    // Header: arrow-only back action + centered brand (no "PLANES").
    expect(find.bySemanticsLabel('Atrás'), findsOneWidget);
    expect(find.text('Cuida+'), findsOneWidget);
    expect(find.text('PLANES'), findsNothing);

    // Title.
    expect(find.text('Elige tu plan'), findsOneWidget);

    // Both plans with name, description, and price.
    expect(find.text('Plan Básico'), findsOneWidget);
    expect(find.text('Ideal para probar la app'), findsOneWidget);
    expect(find.text('Gratis'), findsOneWidget);
    expect(find.text('Plan Familia'), findsOneWidget);
    expect(find.text('Cuidado ilimitado y completo'), findsOneWidget);
    expect(find.text('\$99'), findsOneWidget);
    expect(find.text('MXN/mes'), findsOneWidget);
    expect(find.text('RECOMENDADO'), findsOneWidget);

    // Feature lists.
    expect(find.text('1 Adulto Mayor registrado'), findsOneWidget);
    expect(find.text('Hasta 2 cuidadores en el círculo'), findsOneWidget);
    expect(find.text('Adultos mayores ilimitados'), findsOneWidget);
    expect(find.text('Cuidadores ilimitados'), findsOneWidget);
    expect(find.text('Sincronización sin internet'), findsOneWidget);

    // The featured (Family) card stands out: teal fill, teal border.
    final featured = tester.widget<Container>(
      find
          .ancestor(
            of: find.text('Plan Familia'),
            matching: find.byType(Container),
          )
          .first,
    );
    final featuredBox = featured.decoration as BoxDecoration?;
    expect(featuredBox?.color, AppColors.teal100);
    expect((featuredBox?.border as Border?)?.top.color, AppColors.teal600);

    // Two "Seleccionar" actions + the skip link, all announced + tappable.
    expect(find.bySemanticsLabel('Seleccionar'), findsNWidgets(2));
    expect(find.bySemanticsLabel('Continuar sin plan'), findsOneWidget);

    // Accessibility gate (WCAG 2.2 AA — Cuida+ floors: 7:1, 44px targets).
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('back returns to role selection', (tester) async {
    await openPlans(tester);

    await tester.tap(find.bySemanticsLabel('Atrás'));
    await tester.pumpAndSettle();

    expect(find.text('¿Quién eres?'), findsOneWidget);
  });

  testWidgets('Seleccionar leads to the sign-in form', (tester) async {
    await openPlans(tester);

    await tester.ensureVisible(find.bySemanticsLabel('Seleccionar').first);
    await tester.tap(find.bySemanticsLabel('Seleccionar').first);
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sesión'), findsOneWidget);
  });

  testWidgets('Continuar sin plan also leads to the sign-in form', (
    tester,
  ) async {
    await openPlans(tester);

    await tester.ensureVisible(find.bySemanticsLabel('Continuar sin plan'));
    await tester.tap(find.bySemanticsLabel('Continuar sin plan'));
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sesión'), findsOneWidget);
  });
}
