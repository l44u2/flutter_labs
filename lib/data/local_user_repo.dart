import 'package:hive/hive.dart';
import 'package:my_project/data/user.dart';
import 'package:my_project/data/user_repo.dart';

class LocalUserRepository implements UserRepository {
  final Box<User> _box = Hive.box<User>('users');

  @override
  Future<void> saveUser(User user) async {
    await _box.put(user.username, user);
  }

  @override
  Future<User?> getUser(String username) async {
    return _box.get(username);
  }

  @override
  Future<void> updateUser(User user) async {
    await _box.put(user.username, user);
  }

  @override
  Future<void> deleteUser(String username) async {
    await _box.delete(username);
  }
}
