import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthController extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoggedIn = false;
  bool _rememberMe = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  bool get rememberMe => _rememberMe;

  void setRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  Future<bool> register(String fullName, String email, String gender) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = UserModel(
      fullName: fullName,
      email: email,
      gender: gender,
    );
    return true;
  }

  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (email.isNotEmpty && password.isNotEmpty) {
      return true;
    }
    return false;
  }

  void logout() {
    _currentUser = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  void setUserAfterLogin(UserModel user) {
    _currentUser = user;
    _isLoggedIn = true;
    notifyListeners();
  }
}
