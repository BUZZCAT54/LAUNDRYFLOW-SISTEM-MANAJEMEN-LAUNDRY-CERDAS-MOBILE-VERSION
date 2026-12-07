import 'package:flutter/foundation.dart';
import 'package:laundryflow_mobile/data/repositories/laundry_repository.dart';
import 'package:laundryflow_mobile/domain/models/app_user.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mengelola autentikasi, pemilihan peran (Owner/Kasir), dan opsi "Ingat saya".
class LoginViewModel extends ChangeNotifier {
  LoginViewModel({
    required this._repository,
    this._enablePrefs = true,
  });

  static const _prefUsernameKey = 'remembered_username';
  static const _prefRoleKey = 'remembered_role';

  final LaundryRepository _repository;
  final bool _enablePrefs;

  UserRole _selectedRole = UserRole.owner;
  UserRole get selectedRole => _selectedRole;

  bool _rememberMe = true;
  bool get rememberMe => _rememberMe;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;

  String _initialUsername = 'owner.desi';
  String get initialUsername => _initialUsername;

  Future<void> loadSavedPreferences() async {
    if (!_enablePrefs) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUsername = prefs.getString(_prefUsernameKey);
      final savedRole = prefs.getString(_prefRoleKey);
      if (savedRole != null) {
        _selectedRole = UserRole.fromWire(savedRole);
      }
      if (savedUsername != null && savedUsername.isNotEmpty) {
        _initialUsername = savedUsername;
      }
      notifyListeners();
    } catch (_) {
      // Abaikan jika SharedPreferences belum tersedia di lingkungan uji.
    }
  }

  void selectRole(UserRole role) {
    if (_selectedRole == role) return;
    _selectedRole = role;
    _errorMessage = null;
    notifyListeners();
  }

  void setRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  String defaultDemoUsernameFor(UserRole role) {
    return role == UserRole.owner ? 'owner.desi' : 'kasir.outlet1';
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    final trimmed = username.trim();
    if (trimmed.isEmpty || password.isEmpty) {
      _errorMessage = 'Username dan password wajib diisi.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _repository.login(
        username: trimmed,
        password: password,
      );
      if (user == null) {
        _errorMessage = 'Username atau password salah.';
        return false;
      }

      _currentUser = user;
      _selectedRole = user.role;
      await _persistRememberedUser(user);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal masuk: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _persistRememberedUser(AppUser user) async {
    if (!_enablePrefs) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_rememberMe) {
        await prefs.setString(_prefUsernameKey, user.username);
        await prefs.setString(_prefRoleKey, user.role.wireValue);
        _initialUsername = user.username;
      } else {
        await prefs.remove(_prefUsernameKey);
        await prefs.remove(_prefRoleKey);
      }
    } catch (_) {}
  }

  void logout() {
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }
}
