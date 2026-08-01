# 01 — Flutter Architecture (Clean Architecture + Result)

**Versions:** Flutter 3.44+ / Dart 3.12+. Null-safe, `sealed`/`final class` where it
sharpens intent. The reference app is `carecircle`; Cuida+ follows the same layering.

## Project layout

```
lib/
  main.dart            # bootstrap: Firebase + Supabase.initialize + ProviderScope
  app.dart             # MaterialApp.router: theme, highContrastTheme, senior mode, router
  core/
    theme/             # tokens.dart (A11yTokens, AppSpacing), app_theme.dart
    router/            # go_router config + guards (app_router.dart)
    network/           # supabase client accessor
    error/             # Failure types (or in core/utils/result.dart)
    di/                # provider wiring for repositories/datasources
    accessibility/     # shared a11y helpers/widgets
    widgets/           # shared widgets (empty/error views, badges)
    utils/             # result.dart, date_format.dart, pure helpers
    notifications/     # push notification service
  features/
    <feature>/
      data/
        datasources/   # SupabaseXDataSource — the ONLY place touching Supabase.instance
        models/        # XModel: fromJson/toJson, maps rows → entities
        repositories/  # XRepositoryImpl: implements domain repo, returns Result<T>
      domain/
        entities/      # X extends Equatable; computed getters live here (L11)
        repositories/  # abstract XRepository (interface)
        usecases/      # optional: one-purpose callables when logic is non-trivial
      presentation/
        pages/         # screens
        providers/     # Riverpod providers/notifiers for this feature
        widgets/       # feature-specific widgets
```

## The dependency rule

`presentation → domain ← data`. Presentation depends on **domain** abstractions;
`data` implements them. Never import `data` from `presentation`. Never call
`Supabase.instance` / HTTP outside a **datasource**. Widgets and providers talk to a
**repository interface**, resolved through DI (`core/di`).

## Result<T> — no raw try/catch in domain or data

Data/domain return `Result<T>`; failures are typed. Presentation maps them to
user-facing (localized) messages at the edge.

```dart
sealed class Result<T> { const Result(); }
final class Ok<T>  extends Result<T> { const Ok(this.value); final T value; }
final class Err<T> extends Result<T> { const Err(this.failure); final Failure failure; }

sealed class Failure { const Failure(this.message); final String message; }
final class ServerFailure extends Failure { const ServerFailure([super.m = 'Server error']); }
final class CacheFailure  extends Failure { const CacheFailure([super.m = 'Cache error']); }
final class AuthFailure   extends Failure { const AuthFailure([super.m = 'Auth error']); }
```

```dart
// repository impl — catch at the boundary, return a typed failure
Future<Result<List<Medication>>> todaysMeds(String circleId) async {
  try {
    final rows = await _ds.todaysMeds(circleId);          // datasource does the I/O
    return Ok(rows.map(Medication.fromRow).toList());     // .map, never .cast (L5)
  } on PostgrestException catch (e) {
    return Err(ServerFailure(e.message));
  }
}
```

Presentation `switch`es on the result — no exceptions leak into widgets.

## Entities carry computed logic (L11)

Derived values (`isLowStock`, `isMissed`, `isOwn`, `visualDescription`) live on the
entity, not in providers or widgets. Keeps them testable without Riverpod and reusable.

```dart
class Medication extends Equatable {
  bool get isLowStock => quantityOnHand != null && quantityOnHand! <= restockThreshold;
  @override List<Object?> get props => [id, name, quantityOnHand, ...];
}
```

## Dependencies — the ponytail ladder

New packages need justification **in the SPEC** before you add them: (1) SDK/Flutter
already? (2) already in `pubspec.yaml`? (3) small, maintained, pinned with `^`? The
reference stack: `supabase_flutter`, `flutter_riverpod`, `go_router`,
`flutter_secure_storage`, `equatable`, `table_calendar`, `local_auth`, `firebase_core`
+ `firebase_messaging`; dev: `flutter_test`, `mocktail`, `widgetbook`, `flutter_lints`.
Prefer these before reaching for anything new.

## Bootstrap

`main.dart` initializes Firebase + Supabase (`publishableKey`, not `anonKey` — L17,
via `String.fromEnvironment`) and wraps the app in `ProviderScope`. `app.dart` is a
`ConsumerWidget` building `MaterialApp.router` with `theme`, `highContrastTheme`, the
senior-mode flag, and the go_router config.

## Verification

```bash
flutter analyze     # 0 issues
flutter test        # unit + widget
dart format --set-exit-if-changed .
```
