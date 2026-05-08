import 'package:hive/hive.dart';

class SessionRepository {
  static const String _boxName = 'session';
  static const String _usernameKey = 'username';

  final Box<String> _box = Hive.box<String>(_boxName);

  static Future<void> openBox() async {
    await Hive.openBox<String>(_boxName);
  }

  Future<void> saveSession(String username) async {
    await _box.put(_usernameKey, username);
  }

  String? getSavedUsername() {
    return _box.get(_usernameKey);
  }

  Future<void> clearSession() async {
    await _box.delete(_usernameKey);
  }
}
