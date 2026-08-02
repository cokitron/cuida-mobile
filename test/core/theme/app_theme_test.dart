import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuida_plus/app.dart';
import 'package:cuida_plus/core/theme/tokens.dart';

void main() {
  Widget buildApp() => const ProviderScope(child: CuidaApp());

  testWidgets('CuidaApp renders the Cuida+ theme, not the demo purple', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());

    // Rendered shell shows the wordmark.
    expect(find.text('Cuida+'), findsOneWidget);

    final ctx = tester.element(find.text('Cuida+'));
    final theme = Theme.of(ctx);

    // Warm cream surface (was purple in the demo).
    expect(theme.scaffoldBackgroundColor, AppColors.warm50);
    expect(theme.colorScheme.surface, AppColors.warm50);

    // Teal primary (was deepPurple).
    expect(theme.colorScheme.primary, AppColors.teal600);
    expect(theme.colorScheme.onPrimary, AppColors.textInverse);

    // Navy titles.
    expect(theme.textTheme.bodyMedium?.color, AppColors.textPrimary);
  });

  testWidgets(
    'theme wire-up: body font is Rethink Sans, buttons are teal pills',
    (tester) async {
      await tester.pumpWidget(buildApp());

      final ctx = tester.element(find.text('Cuida+'));
      final theme = Theme.of(ctx);

      // Font family flows from the theme into rendered text.
      expect(theme.textTheme.bodyMedium?.fontFamily, 'RethinkSans');
      expect(theme.textTheme.displayLarge?.fontFamily, 'Outfit');

      // DS Button/Primary: teal bg, white label, pill shape, >= 56dp tall.
      final filled = theme.filledButtonTheme.style;
      final primary =
          filled?.backgroundColor?.resolve({}) ?? Colors.transparent;
      expect(primary, AppColors.teal600);
      final minSize = filled?.minimumSize?.resolve({});
      expect(minSize?.height, greaterThanOrEqualTo(TouchTargets.caretaker));
      expect(filled?.shape?.resolve({}), isA<StadiumBorder>());
    },
  );

  testWidgets('accessibility gate: text contrast and tap targets pass', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(buildApp());
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
  });
}
