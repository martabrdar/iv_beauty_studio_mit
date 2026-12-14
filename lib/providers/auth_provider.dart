import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/api_client.dart';
import '../data/repositories/auth_repository.dart';
import '../models/app_user.dart';

/// Stanje prijavljenog korisnika
/// Sesija se čuva u SharedPreferences
class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthRepository? repository})
      : _repository = repository ?? AuthRepository();

  static const String _storageKey = 'iv_user';

  final AuthRepository _repository;

  AppUser? _user;
  bool _isLoading = false;

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isLoading => _isLoading;

  /// Učitava sačuvanu sesiju pri pokretanju aplikacije.
  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      try {
        _user = AppUser.fromJson(jsonDecode(raw));
        ApiClient.token = _user!.token;
      } catch (_) {
        await prefs.remove(_storageKey);
      }
    }
    notifyListeners();
  }

  Future<AppUser> login(String email, String password) {
    return _run(() => _repository.login(email, password));
  }

  Future<AppUser> register(String name, String email, String password) {
    return _run(() => _repository.register(name, email, password));
  }

  Future<AppUser> updateName(String name) {
    return _run(() => _repository.updateProfile(_user!, name: name));
  }

  Future<void> logout() async {
    _user = null;
    ApiClient.token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    notifyListeners();
  }

  Future<AppUser> _run(Future<AppUser> Function() action) async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = await action();
      await _saveSession(user);
      return user;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveSession(AppUser user) async {
    _user = user;
    ApiClient.token = user.token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(user.toJson()));
  }
}
