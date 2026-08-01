# 04 — Supabase: Data, RLS & Realtime

**Version:** `supabase_flutter ^2.15`. Supabase is the backend: Postgres + RLS +
Realtime + Auth. Every table that holds circle data is protected by Row-Level
Security. The rules below are learned-in-production lessons — apply them before writing
code, not after.

## Access boundary

Only a **datasource** touches `Supabase.instance.client`. Repositories wrap datasources
and return `Result<T>`. Initialize with the **publishable** key (L17), never a
`service_role` key in the app:

```dart
await Supabase.initialize(
  url: const String.fromEnvironment('SUPABASE_URL'),
  publishableKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
);
```

## Mapping rows (L5)

PostgREST returns array columns as `List<dynamic>` of `num`. `.cast<int>()` throws at
runtime. Always `.map`:

```dart
final days = (row['days_of_week'] as List).map((e) => (e as num).toInt()).toList();
```

Store `days_of_week` as ISO weekday `1..7` (Mon=1, Sun=7) to match Postgres `ISODOW`
and Dart `DateTime.weekday` (L7).

## RLS — the security model

Every new table: **enable RLS** and add policies scoped to the user's circles via a
`SECURITY DEFINER` helper (L13) that avoids recursion:

```sql
CREATE OR REPLACE FUNCTION get_user_circles()
RETURNS SETOF uuid AS $$
  SELECT family_circle_id FROM family_circle_members WHERE user_id = auth.uid();
$$ LANGUAGE sql SECURITY DEFINER STABLE;

CREATE POLICY "t_select" ON public.t FOR SELECT TO authenticated
  USING (family_circle_id IN (SELECT get_user_circles()) OR created_by = auth.uid());
```

- **INSERT+SELECT chains** (`.insert().select().single()`) hit both policies. If SELECT
  depends on a row the INSERT is creating, add the `OR created_by = auth.uid()` fallback
  (L3) or you get a chicken-and-egg 403.
- **DELETE needs its own policy** (L14). RLS denies by default; a missing DELETE policy
  means deletes affect 0 rows with **no error** — a very confusing bug. If the app
  ever deletes (undo, logout cleanup), add it.
- **`profiles` JOINs** (member/sender names) need a circle-scoped SELECT policy (L20),
  else other users' rows resolve to null and you get silent failures / infinite
  spinners. Display names fall back to the email prefix, never the full email (L21).

Most RLS behavior can only be **verified against the real Supabase project**. In
EVIDENCE, mark policy checks you couldn't run locally as `blocked` with the exact
`SELECT` a human should run.

## Idempotent writes (L9 / L10)

- Use `upsert` with a unique constraint for anything a user might trigger twice
  (confirmation, refill, consent). Prevents duplicate rows; handles retake/undo cleanly.
  ```sql
  UNIQUE(medication_id, schedule_id, scheduled_for)
  ```
- For **undo**, prefer `DELETE` (returns to a pristine "never happened" state) over a
  `status = 'cancelled'` update, unless you need audit history of the reversal.

## Realtime

Adding a table via migration does **not** add it to the Realtime publication. Realtime
silently won't fire (L1/L18). Always include, per feature migration:

```sql
ALTER PUBLICATION supabase_realtime ADD TABLE public.<table>;
-- debug: SELECT tablename FROM pg_publication_tables WHERE pubname = 'supabase_realtime';
```

- **Never** `private: true` on Postgres-changes channels (L2) — table RLS already
  scopes events; private channels demand extra channel-auth that breaks silently.
- **Never** a `PostgresChangeFilter` on a UUID column (L19) — it silently drops all
  events. Scope by channel name; let RLS filter rows.
- Wire the subscription through a `StreamProvider` watched in `build()` that
  `ref.invalidate`s the data provider (see `02-riverpod-state.md`, L4).

## "It doesn't show" → check the DB first (L16)

Most missing-data bugs are infra, not logic: (1) is the row in the DB? (2) is RLS
blocking SELECT? (3) is the table in the publication? (4) is the FutureProvider cache
stale (invalidate)? Code is usually fine; the gap is data or policy.

## Migrations

Keep migrations in `supabase/migrations/`, ordered and committed. Run against the
project; never hand-edit applied migrations. Include RLS enable + policies + publication
changes **in the same feature migration** as the table.

## Verification

```bash
flutter analyze
flutter test                       # datasource/repo unit tests with a fake Supabase layer
# RLS/Realtime: verify against the real project; record queries in EVIDENCE (or mark blocked)
```
