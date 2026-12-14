import '../../models/app_user.dart';
import '../api_client.dart';
import '../api_config.dart';
import '../mock_database.dart';

/// Prijava, registracija i izmena profila korisnika.
class AuthRepository {
  AuthRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;
  final MockDatabase _db = MockDatabase.instance;

  Future<AppUser> login(String email, String password) async {
    if (!ApiConfig.useMockData) {
      final data = await _client.post(ApiConfig.login, {'email': email, 'password': password});
      return AppUser.fromJson(data);
    }

    await _db.delay();
    final normalized = email.trim().toLowerCase();
    final user = _db.users.where((u) => u.email == normalized).firstOrNull;
    if (user == null || _db.passwords[normalized] != password) {
      throw const ApiException('Pogrešan email ili lozinka.', statusCode: 401);
    }
    return user.copyWith(token: 'mock-token-${user.id}');
  }

  Future<AppUser> register(String name, String email, String password) async {
    if (!ApiConfig.useMockData) {
      final data = await _client.post(
        ApiConfig.register,
        {'name': name, 'email': email, 'password': password},
      );
      return AppUser.fromJson(data);
    }

    await _db.delay();
    final normalized = email.trim().toLowerCase();
    if (_db.users.any((u) => u.email == normalized)) {
      throw const ApiException('Korisnik sa ovom email adresom već postoji.', statusCode: 400);
    }
    final user = AppUser(id: _db.newId(), name: name.trim(), email: normalized);
    _db.users.add(user);
    _db.passwords[normalized] = password;
    return user.copyWith(token: 'mock-token-${user.id}');
  }

  Future<AppUser> updateProfile(AppUser current, {required String name}) async {
    if (!ApiConfig.useMockData) {
      final data = await _client.put(ApiConfig.profile, {'name': name});
      return AppUser.fromJson(data).copyWith(token: current.token);
    }

    await _db.delay();
    final index = _db.users.indexWhere((u) => u.id == current.id);
    final updated = current.copyWith(name: name.trim());
    if (index != -1) _db.users[index] = updated.copyWith();
    return updated;
  }
}
