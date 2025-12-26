import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:coba_1/services/api_service.dart';

class JobProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _jobs = [];
  bool _loading = false;
  String? _error;

  List<Map<String, dynamic>> get jobs => _jobs;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchJobs() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.get('/jobs');
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        if (body is Map && body['data'] != null) {
          _jobs = List<Map<String, dynamic>>.from(body['data']);
        } else if (body is List) {
          _jobs = List<Map<String, dynamic>>.from(body);
        }
      } else {
        _error = 'Server error: ${res.statusCode}';
      }
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>?> fetchJobDetail(int id) async {
    try {
      final res = await ApiService.get('/jobs/$id');
      if (res.statusCode == 200) {
        return Map<String, dynamic>.from(jsonDecode(res.body));
      }
    } catch (_) {}
    return null;
  }
}
