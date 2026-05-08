import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/data/connectivity_service.dart';
import 'package:my_project/data/local_user_repo.dart';
import 'package:my_project/data/session_repo.dart';

class AuthState {
  const AuthState({
    this.usernameError,
    this.passwordError,
    this.networkError,
    this.currentUsername,
    this.isLoading = false,
  });

  final String? usernameError;
  final String? passwordError;
  final String? networkError;
  final String? currentUsername;
  final bool isLoading;

  AuthState copyWith({
    String? usernameError,
    String? passwordError,
    String? networkError,
    String? currentUsername,
    bool? isLoading,
    bool clearErrors = false,
    bool clearUsername = false,
  }) {
    return AuthState(
      usernameError: clearErrors ? null : usernameError ?? this.usernameError,
      passwordError: clearErrors ? null : passwordError ?? this.passwordError,
      networkError: clearErrors ? null : networkError ?? this.networkError,
      currentUsername: clearUsername
          ? null
          : currentUsername ?? this.currentUsername,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required LocalUserRepository userRepository,
    required SessionRepository sessionRepository,
    required ConnectivityService connectivityService,
  })  : _userRepository = userRepository,
        _sessionRepository = sessionRepository,
        _connectivityService = connectivityService,
        super(const AuthState());

  final LocalUserRepository _userRepository;
  final SessionRepository _sessionRepository;
  final ConnectivityService _connectivityService;

  void restoreSession(String? username) {
    emit(state.copyWith(currentUsername: username));
  }

  Future<bool> signIn(String username, String password) async {
    emit(const AuthState(isLoading: true));

    if (username.isEmpty || password.isEmpty) {
      emit(const AuthState());
      return false;
    }

    if (!await _connectivityService.isOnline()) {
      emit(
        const AuthState(
          networkError: 'No Internet connection. Sign in is unavailable.',
        ),
      );
      return false;
    }

    final user = await _userRepository.getUser(username);
    if (user == null) {
      emit(const AuthState(usernameError: 'User not found'));
      return false;
    }
    if (user.password != password) {
      emit(const AuthState(passwordError: 'Wrong password'));
      return false;
    }

    await _sessionRepository.saveSession(username);
    emit(AuthState(currentUsername: username));
    return true;
  }

  Future<void> logout() async {
    await _sessionRepository.clearSession();
    emit(const AuthState());
  }

  void updateCurrentUsername(String username) {
    emit(state.copyWith(currentUsername: username, clearErrors: true));
  }
}
