import '../database/database_helper.dart';
import '../models/user_model.dart';

class AuthService {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<User?> login(String username, String password) async {
    return await _db.getUser(username, password);
  }

  Future<bool> register(String username, String password) async {
    final exists = await _db.userExists(username);
    if (exists) return false;

    await _db.insertUser(User(
      username: username,
      password: password,
    ));
    return true;
  }
}