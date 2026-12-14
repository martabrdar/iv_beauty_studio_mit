import '../../models/app_user.dart';
import '../api_client.dart';
import '../api_config.dart';
import '../mock_database.dart';

/// Upravljanje korisničkim nalozima – samo za administratora.
class UserRepository {
  UserRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;
  final MockDatabase _db = MockDatabase.instance;

  Future<List<AppUser>> getUsers() async {
    if (!ApiConfig.useMockData) {
      final data = await _client.get(ApiConfig.adminUsers) as List;
      return data.map((e) => AppUser.fromJson(e)).toList();
    }
    await _db.delay();
    return _db.users.where((u) => !u.isAdmin).toList();
  }

  Future<void> deleteUser(String id) async {
    if (!ApiConfig.useMockData) {
      await _client.delete(ApiConfig.adminUser(id));
      return;
    }
    await _db.delay();
    final user = _db.users.firstWhere((u) => u.id == id);
    _db.users.removeWhere((u) => u.id == id);
    _db.passwords.remove(user.email);
  }
}
