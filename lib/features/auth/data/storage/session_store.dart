import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/entities/session.dart';
import '../../../../core/utils/result.dart';

/// Persists the session on-device. Tokens are sensitive — this is the only
/// touchpoint of `flutter_secure_storage` (standard 08: never plain prefs).
/// All outcomes are typed (`StorageFailure` wraps platform errors).
abstract interface class SessionStore {
  Future<Result<void>> write(Session session);
  Future<Result<Session?>> read();
  Future<Result<void>> clear();
}

class SecureSessionStore implements SessionStore {
  SecureSessionStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _kAccess = 'auth.access_token';
  static const _kRefresh = 'auth.refresh_token';
  static const _kSessionId = 'auth.session_id';
  static const _kExpiresAt = 'auth.expires_at_iso';
  static const _kUser = 'auth.user_json';

  @override
  Future<Result<void>> write(Session s) async {
    try {
      await _storage.write(key: _kAccess, value: s.accessToken);
      await _storage.write(key: _kRefresh, value: s.refreshToken);
      await _storage.write(key: _kSessionId, value: s.sessionId);
      await _storage.write(
        key: _kExpiresAt,
        value: s.expiresAt.toIso8601String(),
      );
      await _storage.write(
        key: _kUser,
        value: jsonEncode({
          'id': s.userId,
          'email': s.email,
          'display_name': s.displayName,
          'role_type': s.role == CareRole.senior ? 'senior' : 'caretaker',
        }),
      );
      return const Ok(null);
    } on Exception {
      return const Err(StorageFailure());
    }
  }

  @override
  Future<Result<Session?>> read() async {
    try {
      final access = await _storage.read(key: _kAccess);
      final refresh = await _storage.read(key: _kRefresh);
      final sessionId = await _storage.read(key: _kSessionId);
      final expiresAt = await _storage.read(key: _kExpiresAt);
      final userJson = await _storage.read(key: _kUser);
      if (access == null ||
          refresh == null ||
          sessionId == null ||
          expiresAt == null ||
          userJson == null) {
        return const Ok(null);
      }
      final user = jsonDecode(userJson) as Map<String, dynamic>;
      return Ok(
        Session(
          userId: user['id'] as String,
          email: user['email'] as String,
          displayName: user['display_name'] as String,
          role: CareRole.fromApi(user['role_type'] as String),
          accessToken: access,
          refreshToken: refresh,
          sessionId: sessionId,
          expiresAt: DateTime.parse(expiresAt),
        ),
      );
    } on Exception {
      return const Err(StorageFailure());
    }
  }

  @override
  Future<Result<void>> clear() async {
    try {
      await _storage.delete(key: _kAccess);
      await _storage.delete(key: _kRefresh);
      await _storage.delete(key: _kSessionId);
      await _storage.delete(key: _kExpiresAt);
      await _storage.delete(key: _kUser);
      return const Ok(null);
    } on Exception {
      return const Err(StorageFailure());
    }
  }
}
