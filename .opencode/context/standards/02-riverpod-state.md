# 02 — State Management (Riverpod)

**Version:** `flutter_riverpod ^3.3`. State is Riverpod end to end. The app is wrapped
in a `ProviderScope`; widgets are `ConsumerWidget`/`ConsumerStatefulWidget`.

## Provider choice

- **`FutureProvider.family`** — async reads keyed by an id (e.g. today's meds for a
  circle). Caches aggressively — see invalidation below.
- **`StreamProvider.family`** — Realtime subscriptions (see below).
- **`Notifier`/`AsyncNotifier`** — actions/mutations and mutable UI state. The notifier
  calls the repository and invalidates the affected read providers.
- Keep providers thin: they orchestrate repositories and expose state. **Business
  logic derived from entity fields lives on the entity** (L11), not the provider.

## Invalidate after every mutation (L6)

`FutureProvider.family` caches. After any write, invalidate the affected providers in
the action notifier — **`ref.invalidate`, never `ref.refresh`**:

```dart
Future<void> confirmDose(Dose d) async {
  final res = await _repo.confirm(d);          // upsert — idempotent (L9)
  if (res is Err) { state = AsyncError(res.failure, StackTrace.current); return; }
  _ref.invalidate(todaysMedsProvider(d.circleId));
  _ref.invalidate(medicationsProvider(d.circleId));
}
```

`invalidate` forces a re-fetch so client state stays consistent with the DB. Local
`setState`-style optimistic values go stale — avoid them for shared data.

## Realtime pattern (proven <2s sync — L4)

The complete recipe for multi-device state sync (Senior ↔ Coordinator):

1. Migration: `ALTER PUBLICATION supabase_realtime ADD TABLE public.<table>;` (L1/L18).
2. A `StreamProvider.family<void, String>` that calls `ref.invalidate(dataProvider(key))`
   on each change.
3. `ref.watch(realtimeProvider(circleId))` inside the page's **`build()`** — not
   `initState`. Watching in `build` ties the subscription lifecycle to the widget, so
   unmount auto-unsubscribes. No manual `dispose()` needed. If you subscribe manually,
   register cleanup with `ref.onDispose`.
4. Write with `upsert` — idempotent, fires the broadcast automatically.

```dart
final medsRealtimeProvider = StreamProvider.family<void, String>((ref, circleId) {
  final channel = Supabase.instance.client
      .channel('meds:$circleId')                    // channel-name scoping is enough
      .onPostgresChanges(                            // NO private:true (L2), NO uuid filter (L19)
        event: PostgresChangeEvent.all,
        schema: 'public', table: 'medication_confirmations',
        callback: (_) => ref.invalidate(todaysMedsProvider(circleId)),
      )..subscribe();
  ref.onDispose(() => Supabase.instance.client.removeChannel(channel));
  return const Stream.empty();
});
```

Do **not** set `private: true` on Postgres-changes channels (L2) and do **not** add a
`PostgresChangeFilter` on a UUID column (L19) — both silently break. Table RLS already
scopes which rows each subscriber receives.

## Senior Mode is a per-circle flag (L12)

`is_senior` lives on the circle membership, not a global setting. The same user can be
coordinator in one circle and senior in another. Read it in the current circle context:

```dart
final isSenior = membersAsync.whenOrNull(
  data: (m) => m.any((x) => x.userId == currentUserId && x.isSenior),
) ?? false;
```

`app.dart` exposes a `seniorModeProvider` that feeds theme sizing; derive it from the
active circle's membership, not a hard-coded toggle.

## async + BuildContext (L8)

After any `await`, guard `context` before using it:

```dart
await notifier.confirm(dose);
if (!context.mounted) return;
context.go('/done');
```

## Verification

```bash
flutter test        # provider unit tests + widget tests with ProviderScope overrides
flutter analyze
```

Test providers by overriding the repository with a fake/mocktail in a
`ProviderScope(overrides: [...])`; assert loading→data→error transitions.
