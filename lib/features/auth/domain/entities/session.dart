/// Who the person is in Cuida+ (API `role_type`).
enum CareRole {
  caretaker,
  senior;

  static CareRole fromApi(String value) =>
      value == 'senior' ? CareRole.senior : CareRole.caretaker;
}

/// A signed-in session: user profile + token pair from the cuida- API.
///
/// The access token is short-lived (15 min); the refresh token rotates on
/// every `/auth/refresh`. Tokens live in secure storage and are never shown.
class Session {
  const Session({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.role,
    required this.accessToken,
    required this.refreshToken,
    required this.sessionId,
    required this.expiresAt,
  });

  final String userId;
  final String email;
  final String displayName;
  final CareRole role;
  final String accessToken;
  final String refreshToken;
  final String sessionId;
  final DateTime expiresAt;

  bool get isAccessExpired => DateTime.now().isAfter(expiresAt);
}
