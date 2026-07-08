import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

enum AppUserRole { landLeaser, farmer, buyer, seller }

class AppUser {
  final String name;
  final String phone;
  final AppUserRole role;

  const AppUser({required this.name, required this.phone, required this.role});
}

/// Session state shared across the app: who's logged in, which role they
/// registered under. Backed by [ChangeNotifier] so widgets can
/// `context.watch<SessionState>()` and rebuild on change.
///
/// Delegates the actual network call to [AuthService] (injected so tests
/// or a real backend can swap it in) rather than stubbing the delay
/// itself — this is the one piece of "auth" logic in the app and it
/// should go through the same service-layer pattern as everything else.
class SessionState extends ChangeNotifier {
  final AuthService _authService;

  SessionState(this._authService);

  AppUser? _user;
  bool _isLoading = false;
  String? _lastError;

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;

  Future<bool> register({
    required String name,
    required String phone,
    required String password,
    required AppUserRole role,
  }) async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();

    final result = await _authService.register(name: name, phone: phone, password: password, role: role);
    bool success = false;
    result.when(
      ok: (data) {
        _user = AppUser(name: data.name, phone: data.phone, role: data.role);
        success = true;
      },
      error: (message) => _lastError = message,
    );

    _isLoading = false;
    notifyListeners();
    return success;
  }

  Future<bool> login({required String phone, required String password}) async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();

    final result = await _authService.login(phone: phone, password: password);
    bool success = false;
    result.when(
      ok: (data) {
        _user = AppUser(name: data.name, phone: data.phone, role: data.role);
        success = true;
      },
      error: (message) => _lastError = message,
    );

    _isLoading = false;
    notifyListeners();
    return success;
  }

  void logOut() {
    _user = null;
    notifyListeners();
  }
}
