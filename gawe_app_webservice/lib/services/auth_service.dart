import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:coba_1/services/api_service.dart';

class AuthService {
  static Future<bool> register(
    String name,
    String email,
    String password,
  ) async {
    final res = await ApiService.post('/register', {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': password,
    });

    if (res.statusCode == 200 || res.statusCode == 201) {
      final data = jsonDecode(res.body);
      final token = data['token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      await prefs.setString('user_name', data['user']['name'] ?? '');
      return true;
    }
    return false;
  }

  static Future<bool> login(String email, String password) async {
    final res = await ApiService.post('/login', {
      'email': email,
      'password': password,
    });

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final token = data['token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      await prefs.setString('user_name', data['user']['name'] ?? '');
      return true;
    }
    return false;
  }

  static Future<void> logout() async {
    // Optionally call backend /logout
    try {
      await ApiService.post('/logout', {});
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_name');
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_name');
  }
}
