# Post-Login Dashboard — Comprehensive Planning

**Status:** Planning phase — Spec-first ATDD workflow
**Last updated:** 2026-08-10
**Risk tier:** T3 (sensitive health data, RLS-gated, Realtime subscriptions, offline sync)

---

## Overview

The post-login dashboard is the central hub for **caretakers and seniors**. After successful sign-in, users land on a home screen showing their most relevant health & care information, with navigation to detailed views. The design supports **two user types** with different workflows:

1. **Coordinators/Caretakers** — manage circles, medications, schedules, and receive status updates
2. **Seniors** — see their assigned circle, today's meds, schedule, and send status (mood + SOS)

---

## Figma Design Reference

From `Cuida+` file (`mzSAeCCR6XutqzQbYNuXGw`):

| Screen | Node ID | Purpose | States |
|--------|---------|---------|--------|
| Home (Coordinator) | `5:7` | Dashboard shell for coordinators | default, loading, error, offline |
| Dashboard → Circles | `5:436–5:673` | Circle list (home carousel snippet) | list, empty, loading, error, create-flow |
| Medications | `10:564–10:682` | Meds list (doses + reminders) | list, empty, loading, error |
| Schedule/Agenda | `10:746–10:886` | Day/week agenda view | list, empty, loading, error |
| Status/SOS Feed | `5:1564–5:1738` | Status updates + emergency alert | feed, empty, loading, error, emergency |
| Profile | `14:152` | User profile (coordinator + senior) | coordinator view, senior view |

---

## Backend Context

**Stack:** Hono REST API (Node.js) + Drizzle ORM on Turso/libSQL (not Supabase)

**Repo:** `cuida-` (API in separate monorepo)
- Location: `C:\Users\cokit\cuida-`
- Database: `packages/db/schema.ts` (Drizzle)
- REST endpoints: `apps/api/rest/routes/` (circles, medications, schedules, status, auth)
- Tests: Vitest + integration tests for every endpoint
- Auth: Custom HS256 JWT (access + rotating refresh tokens)

**Existing tables in schema:**
- `users`, `sessions`, `circles`, `circleMembers`, `invites`
- `medications`, `doses`
- `schedules`
- `statuses` (health status updates)
- All with relations already defined

**Flutter client connects via:** REST `/v1/*` endpoints (header-based versioning, RFC 7807 errors)

---

## Feature Breakdown

### 1. Circles (Dashboard Hub)

**Purpose:** Caretakers manage circles of seniors; seniors see their assigned circle & circle members.

**Figma:** Screens `5:436–5:673` (list, empty, loading, error, create-flow)

**Key States:**
- **List (default):** carousel or grid of circle cards showing circle name, member count, status
- **Empty:** no circles yet, CTA to create first circle
- **Loading:** skeleton cards while fetching
- **Error:** network/permission error with retry
- **Create circle flow:** 3–4 step modal (name, add members, confirm)

**Backend Table (already exists):**
```typescript
// from packages/db/schema.ts
export const circles = sqliteTable("circles", {
  id: text("id").primaryKey(),
  name: text("name").notNull(),
  description: text("description"),
  primaryCaretakerId: text("primary_caretaker_id").notNull(),
  seniorId: text("senior_id").notNull(),
  settings: text("settings", { mode: "json" }),
  status: text("status", { enum: ["active", "deleted"] }).default("active"),
  emergencyChain: text("emergency_chain", { mode: "json" }),
  createdAt: text("created_at").notNull(),
  updatedAt: text("updated_at").notNull(),
});

// Circle members table
export const circleMembers = sqliteTable("circle_members", {
  id: text("id").primaryKey(),
  circleId: text("circle_id").notNull(),
  userId: text("user_id").notNull(),
  role: text("role", { enum: ["primary_caretaker", "caretaker", "viewer"] }).notNull(),
  status: text("status", { enum: ["active", "pending", "removed"] }).default("active"),
  joinedAt: text("joined_at").notNull(),
});
```

**REST Endpoints (already implemented):**
- `GET /v1/circles` — list circles for current user
- `POST /v1/circles` — create new circle
- `GET /v1/circles/{id}` — fetch circle details
- `PUT /v1/circles/{id}` — update circle
- `DELETE /v1/circles/{id}` — delete circle
- `POST /v1/circles/{id}/members` — add member to circle
- `DELETE /v1/circles/{id}/members/{memberId}` — remove member

**Datasource pattern (Flutter REST client):**
```dart
// lib/features/circles/data/datasources/circles_api_datasource.dart
abstract class CirclesApiDatasource {
  // Connect to: https://api.cuida.app/v1 (or local dev server)
  // Auth: Bearer JWT token from auth flow
  
  Future<List<CircleModel>> getCircles(); // GET /v1/circles
  Future<CircleModel> createCircle(CreateCircleRequest req); // POST /v1/circles
  Future<void> updateCircle(String circleId, UpdateCircleRequest req); // PUT /v1/circles/{id}
  Future<void> deleteCircle(String circleId); // DELETE /v1/circles/{id}
  
  // Polling or WebSocket for live updates (if backend supports)
  Stream<List<CircleModel>> watchCircles(); // for Riverpod StreamProvider
}

// Implementation uses http package or dio
class CirclesApiDatasourceImpl implements CirclesApiDatasource {
  final HttpClient _client;
  final String _baseUrl = 'https://api.cuida.app/v1';
  
  Future<List<CircleModel>> getCircles() async {
    final response = await _client.get('$_baseUrl/circles');
    // Parse + error handling per RFC 7807
    return ...
  }
}
```

---

### 2. Medications

**Purpose:** Seniors see today's medications; caretakers manage prescription schedules.

**Figma:** Screens `10:564–10:682` (list, empty, loading, error)

**Key States:**
- **List (default):** card-based list of doses, each showing drug name, dosage, time, taken/pending/missed status
- **Empty:** no medications scheduled
- **Loading:** skeleton dose cards
- **Error:** permission/network error with retry

**Backend Tables (already exist):**
```typescript
export const medications = sqliteTable("medications", {
  id: text("id").primaryKey(),
  circleId: text("circle_id").notNull(),
  name: text("name").notNull(),
  dosage: text("dosage").notNull(),
  form: text("form"),
  instructions: text("instructions"),
  scheduleTimes: text("schedule_times", { mode: "json" }), // array of times
  scheduleStartDate: text("schedule_start_date"),
  scheduleEndDate: text("schedule_end_date"),
  isActive: integer("is_active", { mode: "boolean" }).default(true),
  createdAt: text("created_at").notNull(),
  updatedAt: text("updated_at").notNull(),
});

export const doses = sqliteTable("doses", {
  id: text("id").primaryKey(),
  medicationId: text("medication_id").notNull(),
  circleId: text("circle_id").notNull(),
  scheduledTime: text("scheduled_time").notNull(),
  status: text("status", { enum: ["pending", "taken", "skipped", "missed"] }).default("pending"),
  takenAt: text("taken_at"),
  takenBy: text("taken_by"),
  skipReason: text("skip_reason"),
  reminderSent: integer("reminder_sent", { mode: "boolean" }).default(false),
  createdAt: text("created_at").notNull(),
});
```

**REST Endpoints (already implemented):**
- `GET /v1/circles/{circleId}/medications` — list medications for circle
- `GET /v1/circles/{circleId}/medications?date=YYYY-MM-DD` — today's meds
- `POST /v1/circles/{circleId}/medications` — create medication
- `PUT /v1/medications/{medId}` — update medication
- `DELETE /v1/medications/{medId}` — delete medication
- `POST /v1/doses/{doseId}/taken` — mark dose as taken
- `POST /v1/doses/{doseId}/skip` — mark dose as skipped
- `GET /v1/circles/{circleId}/doses?date=YYYY-MM-DD` — today's doses

**Datasource:**
```dart
abstract class MedicationsApiDatasource {
  Future<List<MedicationModel>> getMedicationsForToday(String seniorId);
  Future<List<MedicationModel>> getMedicationsForSenior(String seniorId);
  Future<MedicationLogModel> logMedicationTaken(String doseId); // POST /v1/doses/{id}/taken
  Future<MedicationLogModel> logMedicationMissed(String doseId); // POST /v1/doses/{id}/skip
  Stream<List<MedicationModel>> watchTodaysMeds(String seniorId); // polling or WebSocket
}
```

---

### 3. Schedule/Agenda

**Purpose:** View upcoming appointments & care events (coordinator schedules, seniors see their calendar).

**Figma:** Screens `10:746–10:886` (list, empty, loading, error)

**Key States:**
- **List (default):** day or week view with event cards (time, title, location, attendees)
- **Empty:** no events for this period
- **Loading:** skeleton event cards
- **Error:** network error with retry

**Backend Table (already exists):**
```typescript
export const schedules = sqliteTable("schedules", {
  id: text("id").primaryKey(),
  circleId: text("circle_id").notNull(),
  title: text("title").notNull(),
  description: text("description"),
  scheduleType: text("schedule_type", {
    enum: ["medication", "appointment", "check_in", "activity", "other"],
  }).notNull(),
  startTime: text("start_time").notNull(),
  endTime: text("end_time"),
  timezone: text("timezone").default("America/Mexico_City"),
  // ... more fields
  createdAt: text("created_at").notNull(),
  updatedAt: text("updated_at").notNull(),
});
```

**REST Endpoints (already implemented):**
- `GET /v1/circles/{circleId}/schedules` — list all schedules
- `GET /v1/circles/{circleId}/schedules?startDate=YYYY-MM-DD&endDate=YYYY-MM-DD` — date range
- `POST /v1/circles/{circleId}/schedules` — create event
- `PUT /v1/schedules/{id}` — update event
- `DELETE /v1/schedules/{id}` — delete event

**Datasource:**
```dart
abstract class ScheduleApiDatasource {
  Future<List<ScheduleEventModel>> getEventsForDay(String circleId, DateTime day);
  Future<List<ScheduleEventModel>> getEventsForWeek(String circleId, DateTime weekStart);
  Future<ScheduleEventModel> createEvent(CreateScheduleRequest req);
  Stream<List<ScheduleEventModel>> watchEvents(String circleId, DateTime start, DateTime end);
}
```

---

### 4. Status/SOS (Heartbeat & Emergency)

**Purpose:** Seniors send daily mood/status; caretakers receive updates; emergency SOS triggers alerts.

**Figma:** Screens `5:1564–5:1738` (feed, empty, loading, error, emergency-alert)

**Key States:**
- **Feed (default):** chronological list of status updates from circle members (timestamp, mood, message)
- **Empty:** no updates yet
- **Loading:** skeleton status cards
- **Error:** permission/network error with retry
- **Emergency alert:** full-screen modal or overlay when SOS triggered (show senior's photo, location, circle members)

**Backend Table (already exists):**
```typescript
export const statuses = sqliteTable("statuses", {
  id: text("id").primaryKey(),
  circleId: text("circle_id").notNull(),
  userId: text("user_id").notNull(),
  statusType: text("status_type", {
    enum: ["checkin", "sos", "alert", "update"],
  }).notNull(),
  mood: text("mood"), // e.g., "good", "okay", "worried", "emergency"
  message: text("message"),
  location: text("location", { mode: "json" }), // { lat, lng, address }
  attachmentUrl: text("attachment_url"),
  acknowledged: integer("acknowledged", { mode: "boolean" }).default(false),
  acknowledgedBy: text("acknowledged_by"),
  acknowledgedAt: text("acknowledged_at"),
  createdAt: text("created_at").notNull(),
});
```

**REST Endpoints (already implemented):**
- `GET /v1/circles/{circleId}/statuses` — feed for circle
- `POST /v1/circles/{circleId}/statuses` — post status update
- `POST /v1/circles/{circleId}/statuses/sos` — trigger SOS
- `PUT /v1/statuses/{id}/acknowledge` — acknowledge status/SOS
- `GET /v1/circles/{circleId}/statuses?type=sos` — unacknowledged SOS alerts

**Datasource:**
```dart
abstract class StatusApiDatasource {
  Future<List<StatusUpdateModel>> getFeed(String circleId); // GET /v1/circles/{id}/statuses
  Future<StatusUpdateModel> postStatus(PostStatusRequest req); // POST /v1/circles/{id}/statuses
  Future<StatusUpdateModel> triggerSOS(String circleId); // POST /v1/circles/{id}/statuses/sos
  Future<StatusUpdateModel> acknowledgeSOS(String statusId); // PUT /v1/statuses/{id}/acknowledge
  Stream<List<StatusUpdateModel>> watchFeed(String circleId); // polling or WebSocket
  Stream<SOSAlertModel> watchSOSAlerts(String circleId); // priority stream
}
```

---

### 5. Profile

**Purpose:** View/edit user profile, preferences, emergency contacts.

**Figma:** Screen `14:152` (coordinator view, senior view)

**Key States:**
- **Coordinator profile:** name, email, phone, preferences, circle(s) managed
- **Senior profile:** name, emergency contacts, medications, circle, preferences

**Backend Table (already exists):**
```typescript
export const users = sqliteTable("users", {
  id: text("id").primaryKey(),
  email: text("email").unique().notNull(),
  phone: text("phone"),
  displayName: text("display_name").notNull(),
  roleType: text("role_type", { enum: ["caretaker", "senior"] }).notNull(),
  profilePictureUrl: text("profile_picture_url"),
  timezone: text("timezone").default("America/Mexico_City"),
  language: text("language").default("es-MX"),
  createdAt: text("created_at").notNull(),
  updatedAt: text("updated_at").notNull(),
});
```

**REST Endpoints (already implemented):**
- `GET /v1/users/me` — current user profile
- `PUT /v1/users/me` — update own profile
- `GET /v1/users/{id}` — view another user (if permission)
- `POST /v1/users/me/picture` — upload profile picture

---

## Shared UI Patterns

### Shell Architecture

```
CuidaApp (root, ProviderScope)
 ├─ auth_state_provider (watches session)
 ├─ if authenticated → DashboardShell
 │  ├─ header (back action, title, menu)
 │  ├─ body (current screen)
 │  ├─ bottom navigation (Circles, Meds, Schedule, Status, Profile)
 │  └─ offline banner (if no connectivity)
 └─ if not authenticated → AuthFlow
```

### Navigation

**go_router config:**
```dart
GoRoute(
  path: '/dashboard',
  name: 'dashboard',
  builder: (context, state) => DashboardShell(...),
  routes: [
    GoRoute(
      path: 'circles',
      builder: (context, state) => CirclesPage(...),
    ),
    GoRoute(
      path: 'medications',
      builder: (context, state) => MedicationsPage(...),
    ),
    GoRoute(
      path: 'schedule',
      builder: (context, state) => SchedulePage(...),
    ),
    GoRoute(
      path: 'status',
      builder: (context, state) => StatusPage(...),
    ),
    GoRoute(
      path: 'profile',
      builder: (context, state) => ProfilePage(...),
    ),
  ],
)
```

### Error Handling

- **Network error:** "No connection. Tap to retry" + retry button
- **Permission error:** "You don't have access to this circle"
- **Server error:** "Something went wrong. Try again later"
- **Empty state:** "No X yet. [Create] or [Learn more]"

### Loading States

- **Skeleton cards:** shimmer animation (Material 3 `PlaceholderDefaultColor`)
- **List loading:** 3–5 skeleton items
- **Full-screen loading:** centered spinner + "Cargando..." text

### Offline Support & Live Updates

**Polling (simpler, for MVP):**
- Status feed: refresh every 10s when app is in foreground
- Medications: refresh on app launch, periodic background refresh
- Circles: refresh on tab focus

**WebSocket (future enhancement):**
- Backend can add WebSocket support at `/v1/ws`
- Flutter client upgrades to live subscriptions via `web_socket_channel`
- Automatic reconnect with exponential backoff

**Offline sync queue:**
- Use local Hive/SQLite cache for mutations
- Queue: `POST /v1/circles`, `POST /v1/statuses`, etc.
- Sync worker retries when online
- Conflict resolution: server wins (reload after sync)

---

## Feature Tiers

### T3 Features (Security review mandatory)

- **Medications:** PHI (health data) — requires RLS review, no med details in logs/notifications
- **Status/SOS:** Emergency escalation — requires acknowledgment chain, audit trail
- **Realtime subscriptions:** active streams must be garbage-collected on unmount

### T2 Features

- **Circles:** permission-scoped queries (users see only their circles)
- **Schedule:** calendar logic, date-range queries
- **Profile:** user data view/edit

### T1 Features

- **Navigation:** route transitions, shell state management

---

## Test Streams (Per Screen)

### Acceptance Tests

Run **per feature screen**, assertions on user-observable behavior:

```dart
// Example: CirclesPage acceptance test
testWidgets('Circles list shows circle cards and empty state', (WidgetTester tester) async {
  await tester.pumpWidget(CuidaApp());
  
  // Verify loading skeleton
  expect(find.byType(ShimmerLoading), findsWidgets);
  
  // Mock API returns 2 circles
  await tester.pumpAndSettle();
  
  // Verify circle cards rendered with correct semantics
  expect(find.bySemanticsLabel('Circle: Familia García'), findsOneWidget);
  expect(find.bySemanticsLabel('Circle: Neighbors'), findsOneWidget);
  
  // Verify tap to view circle details
  await tester.tap(find.bySemanticsLabel('Circle: Familia García'));
  await tester.pumpAndSettle();
  expect(find.byType(CircleDetailPage), findsOneWidget);
});
```

### Unit Tests

Repository/datasource tests with mocktail:

```dart
test('CirclesRepository.getCircles returns list from API', () async {
  when(() => mockDatasource.getCircles()).thenAnswer(
    (_) async => [mockCircle1, mockCircle2],
  );
  
  final result = await repository.getCircles();
  
  expect(result, equals([mockCircle1, mockCircle2]));
  verify(() => mockDatasource.getCircles()).called(1);
});
```

---

## Implementation Roadmap

**Phase 1: Foundations**
1. Design Supabase schema (tables, RLS policies, Realtime publication)
2. Create datasources (API layer for each feature)
3. Port design tokens + theme (senior mode accessibility)
4. Build shared UI widgets (shell, bottom nav, error cards, loading)

**Phase 2: Core Features (Circles → Meds → Schedule)**
- Circles list + empty + loading + error states (SPEC + RED→GREEN)
- Medications list + log mutations (SPEC + RED→GREEN)
- Schedule/Agenda list (SPEC + RED→GREEN)
- **Human QA per screen before proceeding to next feature**

**Phase 3: Advanced Features (Status/SOS → Profile)**
- Status feed + post status (SPEC + RED→GREEN)
- SOS emergency alert flow (SPEC + RED→GREEN)
- Profile view/edit (SPEC + RED→GREEN)
- **Human QA per screen**

**Phase 4: Integration + Polish**
- Offline sync / queuing
- Push notifications for SOS/new messages
- Analytics instrumentation
- Accessibility audit (WCAG 2.2 AA+)

---

## Git/Code Structure

```
lib/features/
  circles/
    data/{datasources,models,repositories}
    domain/{entities,repositories,usecases}
    presentation/{pages,providers,widgets}
  medications/
    ...
  schedule/
    ...
  status/
    ...
  profile/
    ...
  shared/  ← dashboard shell, navigation, common widgets
    ...
```

---

## Approval Gate

**Next step:** Extract Figma screenshots for each screen state (list, empty, loading, error).
Then: Write SPEC for Circles using Gherkin, request human approval.
