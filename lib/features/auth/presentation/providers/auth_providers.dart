import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/session.dart';

/// The signed-in session (or null). Restores from secure storage on boot;
/// `AsyncLoading` while the stored session is being checked.
final authControllerProvider = AsyncNotifierProvider<AuthController, Session?>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<Session?> {
  @override
  Future<Session?> build() {
    final repo = ref.watch(authRepositoryProvider);
    return repo.restore().then(
      (r) => switch (r) {
        Ok(:final value) => value,
        Err() => null,
      },
    );
  }

  /// Returns the typed result so the view can show the right banner.
  Future<Result<Session>> signIn({
    required String email,
    required String password,
  }) async {
    final result = await ref
        .read(authRepositoryProvider)
        .signIn(email: email, password: password);
    // Provider may be disposed (e.g. app torn down mid-submit) — never touch
    // state after the ref is gone (adversarial self-attack: unmount mid-await).
    if (!ref.mounted) return result;
    if (result is Ok<Session>) {
      state = AsyncData(result.value);
    }
    return result;
  }

  /// Same contract as [signIn] for first-time registration.
  Future<Result<Session>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final result = await ref
        .read(authRepositoryProvider)
        .register(name: name, email: email, password: password, phone: phone);
    if (!ref.mounted) return result;
    if (result is Ok<Session>) {
      state = AsyncData(result.value);
    }
    return result;
  }

  /// Local sign-out always succeeds (offline-safe); router sends the person
  /// back to the welcome screen from the view layer.
  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    if (!ref.mounted) return;
    state = const AsyncData(null);
  }
}

/// Bridges auth state to go_router so the guard re-runs on sign-in/out.
final authListenableProvider = Provider<Listenable>((ref) {
  final notifier = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, _) => notifier.value++);
  ref.onDispose(notifier.dispose);
  return notifier;
});
