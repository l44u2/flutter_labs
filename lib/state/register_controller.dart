import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/data/local_user_repo.dart';
import 'package:my_project/data/user.dart';
import 'package:my_project/data/user_validator.dart';

class RegisterState {
  const RegisterState({this.isFormValid = false, this.message});

  final bool isFormValid;
  final String? message;
}

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit({required LocalUserRepository userRepository})
      : _userRepository = userRepository,
        super(const RegisterState());

  final LocalUserRepository _userRepository;

  void reset() {
    emit(const RegisterState());
  }

  void updateValidity({
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
  }) {
    final isFormValid = Validator.validateUsername(username) == null &&
        Validator.validateEmail(email) == null &&
        Validator.validatePassword(password) == null &&
        Validator.validateConfirmPassword(password, confirmPassword) == null;
    emit(RegisterState(isFormValid: isFormValid));
  }

  Future<bool> register({
    required String username,
    required String email,
    required String password,
  }) async {
    if (!state.isFormValid) return false;

    final existingUser = await _userRepository.getUser(username);
    if (existingUser != null) {
      emit(const RegisterState(message: 'Username already exists'));
      return false;
    }

    await _userRepository.saveUser(
      User(username: username, email: email, password: password),
    );
    emit(const RegisterState());
    return true;
  }
}
