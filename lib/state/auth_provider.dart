import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../services/api_service.dart';
import '../services/config_service.dart';

class AuthProvider extends ChangeNotifier {
  static const _kToken = 'borrowbox.token';
  static const _kUser = 'borrowbox.user';

  late final ApiClient _client;
  late final BorrowBoxApi api;

  AuthProvider() {
    
    _client = ApiClient(baseUrl: ConfigService.apiBaseUrl);
    api = BorrowBoxApi(_client);
    
    
    if (kDebugMode) {
      print('=== BorrowBox API Configuration ===');
      print(ConfigService.debugInfo);
      print('===================================');
    }
  }

  User? _user;
  bool _restoring = true;
  String? _error;

  User? get user => _user;
  bool get isRestoringSession => _restoring;
  bool get isAuthenticated => _user != null;
  String? get lastError => _error;

  
  Future<void> restoreSession() async {
    _restoring = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_kToken);
      if (token == null) return;
      _client.token = token;
      _user = await api.me();
    } on ApiException catch (e) {
      
      if (kDebugMode) print('Session restore failed: ${e.message}');
      _client.token = null;
      await _clearPersisted();
      _user = null;
    } finally {
      _restoring = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _error = null;
    try {
      final (u, t) = await api.login(email, password);
      _user = u;
      _client.token = t;
      await _persist(t, u);
    } on ApiException catch (e) {
      _error = e.message;
      rethrow;
    } finally {
      notifyListeners();
    }
  }

  Future<void> register(String fullName, String email, String password) async {
    _error = null;
    try {
      final (u, t) = await api.register(fullName, email, password);
      _user = u;
      _client.token = t;
      await _persist(t, u);
    } on ApiException catch (e) {
      _error = e.message;
      rethrow;
    } finally {
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _user = null;
    _client.token = null;
    await _clearPersisted();
    notifyListeners();
  }

  
  void markExpired(String message) {
    _error = message;
    _user = null;
    _client.token = null;
    _clearPersisted();
    notifyListeners();
  }

  Future<void> _persist(String token, User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, token);
    await prefs.setString(_kUser, jsonEncode(user.toJson()));
  }

  Future<void> _clearPersisted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kUser);
  }
}
