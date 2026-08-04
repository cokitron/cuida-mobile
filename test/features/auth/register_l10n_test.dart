import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuida_plus/core/di/providers.dart';
import 'package:cuida_plus/features/auth/presentation/pages/register_page.dart';
import 'package:cuida_plus/l10n/app_localizations.dart';

import 'register_page_test.dart' show openRegister;
import 'signin_page_test.dart' show FakeAuthRepository, pumpApp;

/// SPEC scenario "Registration copy exists in Spanish and English":
/// es-MX default; en-US renders the full registration copy.
void main() {
  testWidgets('es-MX is the default locale for the registration form', (
    tester,
  ) async {
    await pumpApp(tester);
    await openRegister(tester);

    expect(find.text('Crear cuenta'), findsOneWidget);
    expect(find.text('Nombre completo'), findsWidgets);
    expect(find.text('Correo electrónico'), findsWidgets);
    expect(find.text('Registrarme'), findsOneWidget);
    expect(find.text('¿Ya tienes cuenta? Inicia sesión'), findsOneWidget);
    expect(find.text('Acepto los Términos y Condiciones'), findsOneWidget);
  });

  testWidgets('en-US renders the full registration copy', (tester) async {
    // Register page stands alone in an English MaterialApp (CuidaApp pins
    // es-MX by design — standard 07 default).
    final repo = FakeAuthRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          locale: const Locale('en', 'US'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const RegisterPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Full name'), findsWidgets);
    expect(find.text('Email address'), findsWidgets);
    expect(find.text('Phone (optional)'), findsWidgets);
    expect(find.text('Sign up'), findsOneWidget);
    expect(find.text('Already have an account? Log in'), findsOneWidget);
    expect(find.text('I accept the Terms and Conditions'), findsOneWidget);
    expect(find.text('I accept the Privacy Notice'), findsOneWidget);
  });
}
