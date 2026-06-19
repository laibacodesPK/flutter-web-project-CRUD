import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

/// Manages authentication state and persists "remember me" preference.
class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoggedIn = false;
  bool _rememberMe = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  bool get rememberMe => _rememberMe;

  // ── INIT ──────────────────────────────────────────────────────────────────

  /// Call once at startup to restore a remembered session.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _rememberMe = prefs.getBool('remember_me') ?? false;
    if (_rememberMe) {
      final name = prefs.getString('user_name') ?? '';
      final email = prefs.getString('user_email') ?? '';
      final gender = prefs.getString('user_gender') ?? 'Other';
      if (email.isNotEmpty) {
        _currentUser = UserModel(fullName: name, email: email, gender: gender);
        _isLoggedIn = true;
      }
    }
    notifyListeners();
  }

  // ── AUTH ACTIONS ───────────────────────────────────────────────────────────

  Future<bool> register(String fullName, String email, String gender) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = UserModel(fullName: fullName, email: email, gender: gender);
    return true;
  }

  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return email.isNotEmpty && password.isNotEmpty;
  }

  Future<void> setUserAfterLogin(UserModel user) async {
    _currentUser = user;
    _isLoggedIn = true;
    if (_rememberMe) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('remember_me', true);
      await prefs.setString('user_name', user.fullName);
      await prefs.setString('user_email', user.email);
      await prefs.setString('user_gender', user.gender);
    }
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    _isLoggedIn = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('user_gender');
    if (!_rememberMe) await prefs.remove('remember_me');
    notifyListeners();
  }

  void setRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }
}
