import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/data/local_user_repo.dart';
import 'package:my_project/data/session_repo.dart';
import 'package:my_project/data/user.dart';
import 'package:my_project/data/user_validator.dart';
import 'package:my_project/state/auth_controller.dart';

class ProfileState {
  const ProfileState({this.currentUser, this.isLoading = false});

  final User? currentUser;
  final bool isLoading;
}

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required LocalUserRepository userRepository,
    required SessionRepository sessionRepository,
    required AuthCubit authCubit,
  })  : _userRepository = userRepository,
        _sessionRepository = sessionRepository,
        _authCubit = authCubit,
        super(const ProfileState());

  final LocalUserRepository _userRepository;
  final SessionRepository _sessionRepository;
  final AuthCubit _authCubit;

  Future<void> loadUser(String username) async {
    emit(const ProfileState(isLoading: true));
    final currentUser = await _userRepository.getUser(username);
    emit(ProfileState(currentUser: currentUser));
  }

  Future<bool> saveChanges({
    required String username,
    required String email,
    required String password,
  }) async {
    final user = state.currentUser;
    if (user == null || !_isValid(username, email, password)) return false;

    final updatedUser = User(
      username: username,
      email: email,
      password: password,
    );
    if (user.username != updatedUser.username) {
      await _userRepository.deleteUser(user.username);
    }
    await _userRepository.updateUser(updatedUser);
    await _sessionRepository.saveSession(updatedUser.username);
    _authCubit.updateCurrentUsername(updatedUser.username);
    emit(ProfileState(currentUser: updatedUser));
    return true;
  }

  Future<void> deleteCurrentUser() async {
    final user = state.currentUser;
    if (user == null) return;

    await _userRepository.deleteUser(user.username);
    await _authCubit.logout();
    emit(const ProfileState());
  }

  bool _isValid(String username, String email, String password) {
    return Validator.validateUsername(username) == null &&
        Validator.validateEmail(email) == null &&
        Validator.validatePassword(password) == null;
  }
}
