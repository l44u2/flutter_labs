import 'package:my_project/data/user.dart';

abstract class UserRepository {
  Future<void> saveUser(User user);
  Future<User?> getUser(String username);
  Future<void> updateUser(User user);
  Future<void> deleteUser(String username);
}
