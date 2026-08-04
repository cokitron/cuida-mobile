import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../core/utils/result.dart';
import '../../domain/entities/session.dart';

/// Transport-level outcomes the repository maps to typed `Failure`s.
sealed class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
}

class NetworkApiException extends ApiException {
  const NetworkApiException() : super('No connection');
}

/// 401 from `/auth/login` — pair rejected (uniform, both factors).
class InvalidCredentialsApiException extends ApiException {
  const InvalidCredentialsApiException() : super('Invalid email or password');
}

/// 409 from `/auth/register` — the email already has an account.
class DuplicateEmailApiException extends ApiException {
  const DuplicateEmailApiException() : super('Email already registered');
}

/// 401 from `/auth/refresh` — token dead (revoked/expired), re-login needed.
class SessionExpiredApiException extends ApiException {
  const SessionExpiredApiException() : super('Session expired');
}

class ServerApiException extends ApiException {
  const ServerApiException(super.message);
}

/// A rotated token pair from `/auth/refresh` (profile lives on the stored
/// session; only the tokens rotate).
class RefreshedTokens {
  const RefreshedTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.sessionId,
    required this.expiresAt,
  });

  final String accessToken;
  final String refreshToken;
  final String sessionId;
  final DateTime expiresAt;
}

/// The only place HTTP happens (standard 01). Talks to the `cuida-` REST
/// API — human decision 2026-08-01: this app does not use Supabase.
class AuthApiDataSource {
  AuthApiDataSource({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl =
          baseUrl ??
          const String.fromEnvironment(
            'API_BASE_URL',
            defaultValue: 'http://localhost:3000',
          );

  final http.Client _client;
  final String baseUrl;

  static const _jsonHeaders = {'Content-Type': 'application/json'};

  static const _timeout = Duration(seconds: 10);

  /// POST /v1/auth/login → full session payload.
  Future<Session> login(String email, String password) async {
    final http.Response res;
    try {
      res = await _client
          .post(
            Uri.parse('$baseUrl/v1/auth/login'),
            headers: _jsonHeaders,
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(_timeout);
    } on SocketException {
      throw const NetworkApiException();
    } on TimeoutException {
      throw const NetworkApiException();
    } on http.ClientException {
      throw const NetworkApiException();
    }
    if (res.statusCode == 401) throw const InvalidCredentialsApiException();
    if (res.statusCode >= 500) {
      throw ServerApiException('Server error (${res.statusCode})');
    }
    if (res.statusCode != 200) {
      throw ServerApiException('Unexpected status (${res.statusCode})');
    }
    return _parseSession(jsonDecode(res.body) as Map<String, dynamic>);
  }

  /// POST /v1/auth/register → same session payload as login. 409 = the
  /// email already has an account (safe message, no other detail).
  ///
  /// Verified against the cuida- API (apps/api/rest/routes/auth.ts):
  /// `display_name`, `role_type`, `caretaker_type` (caretaker) are required;
  /// `timezone`/`language` default on the server (America/Mexico_City,
  /// es-MX — matches the app). Registration is caretaker-only this phase
  /// (senior path is the later invitation-code flow); plan selection is not
  /// wired yet, so `caretaker_type` is `family` (non-professional).
  ///
  /// ponytail: `legal_waivers` are always literal-true here — the register
  /// form gates submission on all three consent boxes (T&C, privacy,
  /// location/emergency; human decision 2026-08-03), so reaching this call
  /// implies consent was explicit. If a future call site skips the form,
  /// collect the waivers there instead of reusing this shortcut.
  Future<Session> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final http.Response res;
    try {
      res = await _client
          .post(
            Uri.parse('$baseUrl/v1/auth/register'),
            headers: _jsonHeaders,
            body: jsonEncode({
              'display_name': name,
              'email': email,
              'password': password,
              'role_type': 'caretaker',
              'caretaker_type': 'family',
              'legal_waivers': {
                'emergency_escalation_accepted': true,
                'data_processing_accepted': true,
                'location_tracking_accepted': true,
              },
              if (phone != null && phone.isNotEmpty) 'phone': phone,
            }),
          )
          .timeout(_timeout);
    } on SocketException {
      throw const NetworkApiException();
    } on TimeoutException {
      throw const NetworkApiException();
    } on http.ClientException {
      throw const NetworkApiException();
    }
    if (res.statusCode == 409) throw const DuplicateEmailApiException();
    if (res.statusCode >= 500) {
      throw ServerApiException('Server error (${res.statusCode})');
    }
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw ServerApiException('Unexpected status (${res.statusCode})');
    }
    return _parseSession(jsonDecode(res.body) as Map<String, dynamic>);
  }

  /// POST /v1/auth/refresh — rotates the pair; 401 = dead session.
  Future<RefreshedTokens> refresh(String refreshToken) async {
    final http.Response res;
    try {
      res = await _client
          .post(
            Uri.parse('$baseUrl/v1/auth/refresh'),
            headers: _jsonHeaders,
            body: jsonEncode({'refresh_token': refreshToken}),
          )
          .timeout(_timeout);
    } on SocketException {
      throw const NetworkApiException();
    } on TimeoutException {
      throw const NetworkApiException();
    } on http.ClientException {
      throw const NetworkApiException();
    }
    if (res.statusCode == 401) throw const SessionExpiredApiException();
    if (res.statusCode != 200) {
      throw ServerApiException('Unexpected status (${res.statusCode})');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return RefreshedTokens(
      accessToken: body['access_token'] as String,
      refreshToken: body['refresh_token'] as String,
      sessionId: body['session_id'] as String,
      expiresAt: DateTime.now().add(
        Duration(seconds: (body['expires_in'] as num).toInt()),
      ),
    );
  }

  /// POST /v1/auth/logout (Bearer access token) — best effort.
  Future<void> logout(String accessToken) async {
    try {
      await _client.post(
        Uri.parse('$baseUrl/v1/auth/logout'),
        headers: {..._jsonHeaders, 'Authorization': 'Bearer $accessToken'},
      );
    } on Exception {
      // Local sign-out must succeed even offline — swallow network noise.
    }
  }

  Session _parseSession(Map<String, dynamic> body) {
    final user = body['user'] as Map<String, dynamic>;
    return Session(
      userId: user['id'] as String,
      email: user['email'] as String,
      displayName: user['display_name'] as String,
      role: CareRole.fromApi(user['role_type'] as String),
      accessToken: body['access_token'] as String,
      refreshToken: body['refresh_token'] as String,
      sessionId: body['session_id'] as String,
      expiresAt: DateTime.now().add(
        Duration(seconds: (body['expires_in'] as num).toInt()),
      ),
    );
  }
}

/// Maps datasource outcomes to typed `Failure`s (repo boundary).
Failure toFailure(Object error) => switch (error) {
  NetworkApiException() => const NetworkFailure(),
  InvalidCredentialsApiException() => const InvalidCredentialsFailure(),
  DuplicateEmailApiException() => const DuplicateEmailFailure(),
  SessionExpiredApiException() => const SessionExpiredFailure(),
  ServerApiException e => ServerFailure(e.message),
  _ => ServerFailure(error.toString()),
};
