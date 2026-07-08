import '../core/api_client.dart';
import '../core/result.dart';
import '../core/session_state.dart';

class AuthResult {
  final String name;
  final String phone;
  final AppUserRole role;
  const AuthResult({required this.name, required this.phone, required this.role});
}

abstract class AuthService {
  Future<Result<AuthResult>> register({
    required String name,
    required String phone,
    required String password,
    required AppUserRole role,
  });
  Future<Result<AuthResult>> login({required String phone, required String password});
}

class MockAuthService implements AuthService {
  final ApiClient _client;
  MockAuthService(this._client);

  @override
  Future<Result<AuthResult>> register({
    required String name,
    required String phone,
    required String password,
    required AppUserRole role,
  }) async {
    if (name.trim().isEmpty) return const Result.error('Please enter your name.');
    if (phone.trim().length < 9) return const Result.error('Please enter a valid phone number.');
    if (password.length < 4) return const Result.error('Password must be at least 4 characters.');

    final res = await _client.post('/auth/register', body: {
      'name': name,
      'phone': phone,
      'role': role.name,
    });
    return res.when(
      ok: (_) => Result.ok(AuthResult(name: name, phone: phone, role: role)),
      error: (m) => Result.error(m),
    );
  }

  @override
  Future<Result<AuthResult>> login({required String phone, required String password}) async {
    if (phone.trim().length < 9) return const Result.error('Please enter a valid phone number.');
    if (password.isEmpty) return const Result.error('Please enter your password.');

    final res = await _client.post('/auth/login', body: {'phone': phone});
    return res.when(
      ok: (_) => Result.ok(AuthResult(name: 'James Mwangi', phone: phone, role: AppUserRole.farmer)),
      error: (m) => Result.error(m),
    );
  }
}
