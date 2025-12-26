import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Mengatur Base URL secara dinamis
  static String get baseUrl {
    if (kIsWeb) {
      final uri = Uri.base;
      final host = uri.host;
      final scheme = uri.scheme;
      if (host == 'localhost' || host == '127.0.0.1' || host.isEmpty) {
        return 'http://127.0.0.1:8000/api';
      }
      return '$scheme://$host:8000/api';
    }

    // Gunakan 10.0.2.2 untuk Android Emulator
    // Ganti dengan IP Laptop Anda jika menggunakan HP Fisik (contoh: 'http://192.168.1.5:8000/api')
    return 'http://10.0.2.2:8000/api';
  }

  // Header default termasuk Token Authorization jika ada
  static Future<Map<String, String>> _defaultHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json', // Memberitahu Laravel untuk merespon dalam JSON
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // Method POST dengan penanganan error lengkap
  static Future<http.Response> post(String path, Map body) async {
    try {
      final headers = await _defaultHeaders();
      debugPrint('POST Request ke: $baseUrl$path'); // Membantu debugging di console
      
      final response = await http.post(
        Uri.parse('$baseUrl$path'),
        headers: headers,
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10)); // Batasi waktu tunggu 10 detik

      return response;
    } on SocketException catch (e) {
      debugPrint('Koneksi Gagal: $e');
      return http.Response(jsonEncode({'message': 'Server tidak terjangkau. Pastikan Laravel sudah jalan.'}), 503);
    } on HttpException catch (e) {
      debugPrint('HTTP Error: $e');
      return http.Response(jsonEncode({'message': 'Terjadi kesalahan HTTP'}), 500);
    } catch (e) {
      debugPrint('Error tidak terduga: $e');
      return http.Response(jsonEncode({'message': 'Terjadi kesalahan sistem'}), 500);
    }
  }

  // Method GET
  static Future<http.Response> get(String path) async {
    try {
      final headers = await _defaultHeaders();
      return await http.get(
        Uri.parse('$baseUrl$path'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));
    } catch (e) {
      return http.Response(jsonEncode({'message': 'Gagal mengambil data: $e'}), 500);
    }
  }

  // Method PUT
  static Future<http.Response> put(String path, Map body) async {
    try {
      final headers = await _defaultHeaders();
      return await http.put(
        Uri.parse('$baseUrl$path'),
        headers: headers,
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));
    } catch (e) {
      return http.Response(jsonEncode({'message': 'Gagal update data: $e'}), 500);
    }
  }

  // Method DELETE
  static Future<http.Response> delete(String path) async {
    try {
      final headers = await _defaultHeaders();
      return await http.delete(
        Uri.parse('$baseUrl$path'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));
    } catch (e) {
      return http.Response(jsonEncode({'message': 'Gagal menghapus data: $e'}), 500);
    }
  }
}