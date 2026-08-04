import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuida_plus/app.dart';
import 'package:cuida_plus/core/di/providers.dart';
import 'package:cuida_plus/features/auth/presentation/pages/signin_page.dart';
import 'package:cuida_plus/l10n/app_localizations.dart';

import 'signin_page_test.dart' show FakeAuthRepository;

/// SPEC scenario "Every word is available in Spanish and English":
/// es-MX is the default; en-US renders the full sign-in copy.
void main() {
  Widget appWith(FakeAuthRepository repo) => ProviderScope(
    overrides: [authRepositoryProvider.overrideWithValue(repo)],
    child: const CuidaApp(),
  );

  testWidgets('es-MX is the default locale for the sign-in form', (
    tester,
  ) async {
    final repo = FakeAuthRepository();
    await tester.pumpWidget(appWith(repo));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.bySemanticsLabel('Ya tengo cuenta'));
    await tester.tap(find.bySemanticsLabel('Ya tengo cuenta'));
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Correo'), findsWidgets);
    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('¿Olvidaste tu contraseña?'), findsOneWidget);
  });

  testWidgets('en-US renders the full sign-in copy', (tester) async {
    // Sign-in page stands alone in an English MaterialApp (CuidaApp pins
    // es-MX by design — standard 07 default).
    final repo = FakeAuthRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          locale: const Locale('en', 'US'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SignInPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsNWidgets(2)); // title + submit button
    expect(
      find.descendant(
        of: find.byType(FilledButton),
        matching: find.text('Sign in'),
      ),
      findsOneWidget,
    );
    expect(find.text('Email'), findsWidgets);
    expect(find.text('Password'), findsWidgets);
    expect(find.text('example@email.com'), findsOneWidget);
    expect(find.text('Forgot your password?'), findsOneWidget);
    expect(find.text('No account? Sign up'), findsOneWidget);
  });
}
