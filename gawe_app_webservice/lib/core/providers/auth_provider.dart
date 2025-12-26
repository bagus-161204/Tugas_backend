import 'package:flutter/material.dart';
import 'package:coba_1/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _loading = false;
  bool get loading => _loading;

  String? _userName;
  String? get userName => _userName;

  bool get isLoggedIn => _userName != null;

  Future<bool> login(String email, String password) async {
    _loading = true;
    notifyListeners();
    final ok = await AuthService.login(email, password);
    if (ok) {
      _userName = await AuthService.getUserName();
    }
    _loading = false;
    notifyListeners();
    return ok;
  }

  Future<bool> register(String name, String email, String password) async {
    _loading = true;
    notifyListeners();
    final ok = await AuthService.register(name, email, password);
    if (ok) {
      _userName = await AuthService.getUserName();
    }
    _loading = false;
    notifyListeners();
    return ok;
  }

  Future<void> logout() async {
    _loading = true;
    notifyListeners();
    await AuthService.logout();
    _userName = null;
    _loading = false;
    notifyListeners();
  }

  Future<void> loadFromStorage() async {
    _userName = await AuthService.getUserName();
    notifyListeners();
  }
}
