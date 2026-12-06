import 'package:saring_sms/local_auth_service.dart';

class FakeAuthApi implements AuthApiClient {
  String? activeToken;
  String? nextToken = 'test-token';
  String validId = 'admin';
  String validPassword = 'test-password';

  @override
  Future<String?> login(String id, String password) async {
    if (id.trim().toLowerCase() != validId || password != validPassword) {
      return null;
    }
    activeToken = nextToken;
    return activeToken;
  }

  @override
  Future<String?> currentUser(String token) async =>
      token == activeToken ? validId : null;

  @override
  Future<void> logout(String token) async {
    if (token == activeToken) activeToken = null;
  }

  @override
  Future<String?> changePassword(
    String token,
    String currentPassword,
    String newPassword,
  ) async {
    if (token != activeToken) return 'Sesi tidak valid.';
    if (currentPassword != validPassword) return 'Kata sandi saat ini salah.';
    validPassword = newPassword;
    activeToken = null;
    return null;
  }
}
