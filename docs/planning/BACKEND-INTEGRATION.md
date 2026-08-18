# Flutter ↔ Cuida Backend Integration Guide

**Status:** Planning phase
**Flutter repo:** `C:\Users\cokit\cuida+`
**Backend repo:** `C:\Users\cokit\cuida-`
**Integration:** REST API (`/v1/*` endpoints) + custom JWT auth

---

## Connection Architecture

```
[Flutter App]
    ↓ (REST + JWT bearer)
[Hono API Server] (cuida- repo)
    ↓ (Drizzle ORM)
[Turso/SQLite Database]
```

### Authentication Flow

1. User registers/signs in via `/v1/auth/register` or `/v1/auth/login`
2. Backend returns `{ accessToken, refreshToken }`
3. Flutter stores tokens in `flutter_secure_storage`
4. All requests include: `Authorization: Bearer {accessToken}`
5. Refresh token rotation on each API call

### Error Handling (RFC 7807)

Backend returns **Problem Details** format:
```json
{
  "type": "https://api.cuida.app/errors/permission-denied",
  "title": "Permission Denied",
  "status": 403,
  "detail": "You do not have access to this circle.",
  "instance": "/v1/circles/abc123"
}
```

Flutter datasources should catch and convert to `Result<T>` (sealed class).

---

## API Endpoints by Feature

### Auth (`/v1/auth`)
```
POST   /register          (email, password, name, role)
POST   /login             (email, password)
POST   /refresh-token     (refreshToken)
POST   /logout            (delete session)
GET    /me                (current user)
```

### Circles (`/v1/circles`)
```
GET    /                  list user's circles
POST   /                  create circle (name, seniorId, etc.)
GET    /{id}              fetch circle + members
PUT    /{id}              update circle
DELETE /{id}              delete circle
POST   /{id}/members      add member (userId, role)
DELETE /{id}/members/{mid} remove member
```

### Medications (`/v1/circles/{circleId}/medications`)
```
GET    /                  list medications for circle
GET    /?date=YYYY-MM-DD  get today's doses + status
POST   /                  create medication (name, dosage, scheduleTimes, etc.)
PUT    /{medId}           update medication
DELETE /{medId}           deactivate medication
```

### Doses (`/v1/doses`)
```
GET    /{doseId}          get dose details
POST   /{doseId}/taken    mark as taken (logs in doses table)
POST   /{doseId}/skip     mark as skipped (with reason)
```

### Schedules (`/v1/circles/{circleId}/schedules`)
```
GET    /                  list all schedules
GET    /?startDate=...&endDate=...  date range query
POST   /                  create schedule (title, startTime, type, etc.)
PUT    /{id}              update schedule
DELETE /{id}              delete schedule
```

### Status & SOS (`/v1/circles/{circleId}/statuses`)
```
GET    /                  get feed (chronological)
POST   /                  post status update (mood, message, etc.)
POST   /sos               trigger SOS alert (location)
PUT    /{id}/acknowledge  mark status/SOS as acknowledged
GET    /?type=sos         get unacknowledged SOS alerts
```

### Users (`/v1/users`)
```
GET    /me                current user profile
PUT    /me                update own profile (name, phone, etc.)
POST   /me/picture        upload profile picture (multipart)
GET    /{id}              view user (if member of shared circle)
```

---

## Implementation Pattern (Flutter Datasource)

### Step 1: Define Contract (Zod from backend)

Backend publishes shared Zod schema at `/packages/contracts/src/`. Flutter mirrors these as Dart models:

```dart
// lib/features/circles/data/models/circle_model.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'circle_model.freezed.dart';
part 'circle_model.g.dart';

@freezed
class CircleModel with _$CircleModel {
  const factory CircleModel({
    required String id,
    required String name,
    required String description,
    required String primaryCaretakerId,
    required String seniorId,
    required CircleStatus status,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _CircleModel;

  factory CircleModel.fromJson(Map<String, dynamic> json) =>
      _$CircleModelFromJson(json);
}

enum CircleStatus { active, deleted }
```

### Step 2: Create Datasource

```dart
// lib/features/circles/data/datasources/circles_api_datasource.dart
import 'package:http/http.dart' as http;

abstract class CirclesApiDatasource {
  Future<List<CircleModel>> getCircles();
  Future<CircleModel> createCircle(CreateCircleRequest req);
  // ...
}

class CirclesApiDatasourceImpl implements CirclesApiDatasource {
  final http.Client _httpClient;
  final String _baseUrl; // e.g., 'https://api.cuida.app/v1'
  final String Function() _getToken; // from auth provider
  
  CirclesApiDatasourceImpl({
    required http.Client httpClient,
    required String baseUrl,
    required String Function() getToken,
  }) : _httpClient = httpClient, _baseUrl = baseUrl, _getToken = getToken;
  
  @override
  Future<List<CircleModel>> getCircles() async {
    final response = await _httpClient.get(
      Uri.parse('$_baseUrl/circles'),
      headers: {
        'Authorization': 'Bearer ${_getToken()}',
        'Accept': 'application/json',
      },
    );
    
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return (json as List).map((e) => CircleModel.fromJson(e)).toList();
    } else if (response.statusCode == 401) {
      throw UnauthorizedException('Session expired');
    } else {
      // Parse RFC 7807 problem details
      throw ServerException(
        message: _parseProblemDetails(response).detail,
        statusCode: response.statusCode,
      );
    }
  }
  
  @override
  Future<CircleModel> createCircle(CreateCircleRequest req) async {
    final response = await _httpClient.post(
      Uri.parse('$_baseUrl/circles'),
      headers: {
        'Authorization': 'Bearer ${_getToken()}',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(req.toJson()),
    );
    
    if (response.statusCode == 201) {
      return CircleModel.fromJson(jsonDecode(response.body));
    } else {
      throw ServerException(
        message: _parseProblemDetails(response).detail,
        statusCode: response.statusCode,
      );
    }
  }
  
  ProblemDetails _parseProblemDetails(http.Response response) {
    try {
      return ProblemDetails.fromJson(jsonDecode(response.body));
    } catch (_) {
      return ProblemDetails(
        type: 'unknown-error',
        title: 'Unknown Error',
        status: response.statusCode,
        detail: response.body.isNotEmpty ? response.body : 'No details provided',
      );
    }
  }
}
```

### Step 3: Repository Layer

```dart
// lib/features/circles/data/repositories/circles_repository_impl.dart
class CirclesRepositoryImpl implements CirclesRepository {
  final CirclesApiDatasource _datasource;
  
  @override
  Future<Result<List<Circle>>> getCircles() async {
    try {
      final models = await _datasource.getCircles();
      return Result.success(models.map((m) => m.toDomain()).toList());
    } on ServerException catch (e) {
      return Result.failure(
        ServerFailure(message: e.message, statusCode: e.statusCode),
      );
    } on Exception catch (e) {
      return Result.failure(NetworkFailure(message: e.toString()));
    }
  }
}
```

### Step 4: Riverpod Provider

```dart
// lib/features/circles/presentation/providers/circles_providers.dart
final circlesRepositoryProvider = Provider<CirclesRepository>((ref) {
  return CirclesRepositoryImpl(
    datasource: ref.watch(circlesApiDatasourceProvider),
  );
});

final circlesProvider = FutureProvider<List<Circle>>((ref) async {
  final result = await ref.watch(circlesRepositoryProvider).getCircles();
  return result.fold(
    (failure) => throw failure,
    (circles) => circles,
  );
});

final circlesApiDatasourceProvider = Provider<CirclesApiDatasource>((ref) {
  final authNotifier = ref.watch(authProvider);
  return CirclesApiDatasourceImpl(
    httpClient: http.Client(),
    baseUrl: 'https://api.cuida.app/v1', // or localhost:3000 for dev
    getToken: () => authNotifier.accessToken ?? '',
  );
});
```

### Step 5: UI Widget

```dart
// lib/features/circles/presentation/pages/circles_page.dart
class CirclesPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final circlesAsync = ref.watch(circlesProvider);
    
    return circlesAsync.when(
      loading: () => const CirclesLoading(),
      error: (err, st) => CirclesError(error: err),
      data: (circles) => CirclesList(circles: circles),
    );
  }
}
```

---

## Local Development Setup

### Backend (cuida-)
```bash
cd C:\Users\cokit\cuida-
cp .env.example .env
# Fill in TURSO_CONNECTION_URL, JWT_SECRET, etc.
pnpm install
pnpm --filter @care/db db:migrate
pnpm --filter api dev
# API running on http://localhost:3000
```

### Flutter (cuida+)
```bash
cd C:\Users\cokit\cuida+
flutter pub get
# Update pubspec.yaml with API base URL (dev vs prod)
flutter run -d chrome
# Test login → see API calls in browser network tab
```

### Testing Integration

**Unit test (mocks HTTP):**
```dart
test('CirclesRepository.getCircles returns Result.success', () async {
  when(() => mockDatasource.getCircles()).thenAnswer(
    (_) async => [mockCircleModel],
  );
  
  final result = await repository.getCircles();
  
  expect(result, isA<Success>());
  expect((result as Success).value, [mockCircle]);
});
```

**Integration test (live API):**
```dart
testWidgets('CirclesPage loads circles from API', (WidgetTester tester) async {
  // Start backend: pnpm --filter api dev
  // Seed test data: pnpm --filter @care/db seed
  
  await tester.pumpWidget(
    ProviderScope(
      child: CuidaApp(
        apiBaseUrl: 'http://localhost:3000/v1',
      ),
    ),
  );
  
  // Login
  await tester.tap(find.byType(SignInButton));
  await tester.pumpAndSettle();
  
  // Verify circles loaded
  expect(find.text('Familia García'), findsOneWidget);
});
```

---

## Error Handling Cheat Sheet

| Scenario | Backend Returns | Flutter Handles |
|----------|-----------------|-----------------|
| Unauthorized | 401 + problem details | `UnauthorizedException` → redirect to login |
| Permission denied | 403 + problem details | `PermissionException` → show "You don't have access" |
| Not found | 404 + problem details | `NotFoundException` → show "Circle not found" |
| Conflict (duplicate name) | 409 + problem details | `ConflictException` → show validation error |
| Server error | 500 + problem details | `ServerException` → show "Something went wrong" |
| Network error | (no response) | `NetworkException` → show "No connection" + retry |

---

## Next Steps

1. ✅ Verify backend API is running (`http://localhost:3000/health`)
2. Define shared contracts (Zod schemas → Dart models)
3. Implement datasources for each feature (Circles, Medications, etc.)
4. Implement repository layer (data → domain conversion)
5. Wire Riverpod providers
6. Build acceptance tests + integration tests
7. Deploy to staging/production

