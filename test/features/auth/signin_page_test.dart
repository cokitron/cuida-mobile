import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:cuida_plus/app.dart';
import 'package:cuida_plus/core/di/providers.dart';
import 'package:cuida_plus/core/utils/result.dart';
import 'package:cuida_plus/features/auth/domain/entities/session.dart';
import 'package:cuida_plus/features/auth/domain/repositories/auth_repository.dart';

class FakeAuthRepository extends Mock implements AuthRepository {}

Session testSession() => Session(
  userId: 'u1',
  email: 'ana@cuida.mx',
  displayName: 'Ana María',
  role: CareRole.caretaker,
  accessToken: 'SECRET-TOKEN-ABC',
  refreshToken: 'SECRET-REFRESH-1',
  sessionId: 's1',
  expiresAt: DateTime.now().add(const Duration(hours: 1)),
);

/// Scripted app harness: fresh repository fake per test.
Future<(FakeAuthRepository, WidgetTester)> pumpApp(
  WidgetTester tester, {
  Future<Result<Session?>> Function()? restore,
}) async {
  final repo = FakeAuthRepository();
  when(
    () => repo.restore(),
  ).thenAnswer((_) async => restore?.call() ?? const Ok(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
      child: const CuidaApp(),
    ),
  );
  await tester.pumpAndSettle();
  return (repo, tester);
}

Future<void> openSignIn(WidgetTester tester) async {
  await tester.ensureVisible(find.bySemanticsLabel('Ya tengo cuenta'));
  await tester.tap(find.bySemanticsLabel('Ya tengo cuenta'));
  await tester.pumpAndSettle();
}

Future<void> fillCredentials(
  WidgetTester tester, {
  String email = 'ana@cuida.mx',
  String password = 'secreto',
}) async {
  await tester.enterText(find.byType(TextFormField).at(0), email);
  await tester.enterText(find.byType(TextFormField).at(1), password);
}

void main() {
  testWidgets('fields have visible labels + hints', (tester) async {
    await pumpApp(tester);
    await openSignIn(tester);

    // Visible labels, not placeholder-only (WCAG 3.3.2).
    expect(find.text('Correo'), findsWidgets);
    expect(find.text('Contraseña'), findsWidgets);
    // Hints explain the format.
    expect(find.text('ejemplo@correo.com'), findsOneWidget);
    expect(find.text('Ingresa tu contraseña'), findsOneWidget);
    // Actions announced with purpose.
    expect(find.bySemanticsLabel('Entrar'), findsOneWidget);
    expect(find.bySemanticsLabel('Mostrar'), findsOneWidget);
    expect(find.bySemanticsLabel('¿Olvidaste tu contraseña?'), findsOneWidget);
    expect(
      find.bySemanticsLabel('¿No tienes cuenta? Regístrate'),
      findsOneWidget,
    );
  });

  testWidgets('Mostrar toggles password visibility', (tester) async {
    await pumpApp(tester);
    await openSignIn(tester);

    bool passwordObscured() => tester
        .widgetList<TextField>(find.byType(TextField))
        .any((f) => f.obscureText);
    expect(passwordObscured(), isTrue);

    await tester.tap(find.bySemanticsLabel('Mostrar'));
    await tester.pumpAndSettle();
    expect(passwordObscured(), isFalse);
    expect(find.bySemanticsLabel('Ocultar'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Ocultar'));
    await tester.pumpAndSettle();
    expect(passwordObscured(), isTrue);
  });

  testWidgets('submits email + password to the repository', (tester) async {
    final (repo, _) = await pumpApp(tester);
    await openSignIn(tester);

    final session = testSession();
    when(
      () => repo.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => Ok(session));

    await fillCredentials(tester);
    await tester.tap(find.bySemanticsLabel('Entrar'));
    await tester.pumpAndSettle();

    verify(
      () => repo.signIn(email: 'ana@cuida.mx', password: 'secreto'),
    ).called(1);
  });
}
