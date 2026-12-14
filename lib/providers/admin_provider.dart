import 'package:flutter/foundation.dart';

import '../data/repositories/user_repository.dart';
import '../models/app_user.dart';

/// Pregled i brisanje korisničkih naloga (administrator).
class AdminProvider extends ChangeNotifier {
  AdminProvider({UserRepository? repository})
      : _repository = repository ?? UserRepository();

  final UserRepository _repository;

  List<AppUser> _users = [];
  bool _isLoading = false;
  String? _error;

  List<AppUser> get users => _users;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _users = await _repository.getUsers();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteUser(String id) async {
    await _repository.deleteUser(id);
    _users = _users.where((u) => u.id != id).toList();
    notifyListeners();
  }
}
