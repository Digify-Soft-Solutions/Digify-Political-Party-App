import 'package:flutter/foundation.dart';

enum AppAuthStatus {
  unauthenticated,
  authenticatedMember,
  authenticatedOfficeBearer,
  sessionExpired,
}

class AuthSessionState {
  const AuthSessionState({
    required this.status,
    this.userId,
    this.role,
    this.expiresAt,
  });

  final AppAuthStatus status;
  final String? userId;
  final String? role;
  final DateTime? expiresAt;

  bool get isExpired =>
      expiresAt != null && DateTime.now().isAfter(expiresAt!);

  bool get isAuthorizedOfficeBearer =>
      !kReleaseMode
          ? status == AppAuthStatus.authenticatedOfficeBearer
          : status == AppAuthStatus.authenticatedOfficeBearer && !isExpired;
}

/// Abstract interface for Step 7 secure token storage (e.g., flutter_secure_storage).
/// Never store auth tokens or PII in plain SharedPreferences or logs.
abstract class SecureSessionStore {
  Future<void> saveAccessToken(String token);
  Future<String?> readAccessToken();
  Future<void> clearSession();
}

