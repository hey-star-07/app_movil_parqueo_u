import '../../../core/constants/storage_keys.dart';
import '../../../core/storage/secure_storage.dart';
import '../models/user.dart';
import 'auth_api.dart';

class AuthRepository {
  final AuthApi api;
  final SecureStorage _storage = SecureStorage.instance;

  AuthRepository(this.api);

  Future<(User, String)> login({
    required String correo,
    String? password,
    String? ci,
  }) async {
    final json = await api.login(correo: correo, password: password, ci: ci);
    final token = json['token'] as String;
    final user = User.fromJson(json['user'] as Map<String, dynamic>);
    await _storage.write(StorageKeys.token, token);
    await _storage.write(StorageKeys.user, user.toJson().toString());
    return (user, token);
  }

  Future<void> logout() async {
    try {
      await api.logout();
    } catch (_) {}
    await _storage.clear();
  }

  Future<User> refreshMe() async {
    final json = await api.me().timeout(const Duration(seconds: 8));
    return User.fromJson(json);
  }

  Future<(User, String)?> getStoredSession() async {
    final token = await _storage.read(StorageKeys.token);
    if (token == null || token.isEmpty) return null;
    try {
      final json = await api.me().timeout(const Duration(seconds: 8));
      return (User.fromJson(json), token);
    } catch (_) {
      await _storage.clear();
      return null;
    }
  }
}