import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuida_plus/app.dart';
import 'package:cuida_plus/core/theme/tokens.dart';

/// Phase 2, view 3 — acceptance stream (SPEC scenario:
/// "Choosing a role comes before choosing a plan").
/// Design source: Figma `role-selection` (46-4), UX revision 2026-08-01:
/// caregiver → plans, senior → sign-in (skips plans).
void main() {
  Widget buildApp() => const ProviderScope(child: CuidaApp());

  Future<void> openRoleSelection(WidgetTester tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.bySemanticsLabel('Comenzar'));
    await tester.tap(find.bySemanticsLabel('Comenzar'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.bySemanticsLabel('Comenzar'));
    await tester.tap(find.bySemanticsLabel('Comenzar'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows back, brand, two role cards, help link', (tester) async {
    final handle = tester.ensureSemantics();
    await openRoleSelection(tester);

    // Header: back action + brand, warm cream background.
    expect(find.bySemanticsLabel('Atrás'), findsOneWidget);
    expect(find.text('Cuida+'), findsOneWidget);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, AppColors.warm50);

    // Title + subtitle.
    expect(find.text('¿Quién eres?'), findsOneWidget);
    expect(find.text('Elige tu perfil para continuar'), findsOneWidget);

    // Both role cards — title + profile explanation, announced as one unit.
    expect(
      find.bySemanticsLabel(
        'Soy cuidador, Cuido a un familiar o ser querido. '
        'Quiero coordinar su cuidado con mi familia.',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Soy adulto mayor, Mi familia me invitó a Cuida+. '
        'Tengo un código de invitación.',
      ),
      findsOneWidget,
    );

    // Help link is available.
    expect(find.bySemanticsLabel('¿Necesitas ayuda?'), findsOneWidget);

    // Accessibility gate (WCAG 2.2 AA — Cuida+ floors: 7:1, 44px targets).
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('the caregiver card leads to plan selection', (tester) async {
    await openRoleSelection(tester);

    await tester.tap(
      find.bySemanticsLabel(
        'Soy cuidador, Cuido a un familiar o ser querido. '
        'Quiero coordinar su cuidado con mi familia.',
      ),
    );
    await tester.pumpAndSettle();

    // UX revision 2026-08-01: caregivers choose a plan before sign-in.
    expect(find.text('Elige tu plan'), findsOneWidget);
  });

  testWidgets('the senior card skips plans and leads to the sign-in form', (
    tester,
  ) async {
    await openRoleSelection(tester);

    await tester.tap(
      find.bySemanticsLabel(
        'Soy adulto mayor, Mi familia me invitó a Cuida+. '
        'Tengo un código de invitación.',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sesión'), findsOneWidget);
  });

  testWidgets('back returns to the trust screen', (tester) async {
    await openRoleSelection(tester);

    await tester.tap(find.bySemanticsLabel('Atrás'));
    await tester.pumpAndSettle();

    expect(find.text('Familias confían en Cuida+'), findsOneWidget);
  });

  testWidgets('help link leads to help (stub, later phase)', (tester) async {
    await openRoleSelection(tester);

    await tester.tap(find.bySemanticsLabel('¿Necesitas ayuda?'));
    await tester.pumpAndSettle();

    expect(find.text('Ayuda'), findsOneWidget);
  });
}
