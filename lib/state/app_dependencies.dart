import 'package:my_project/data/api_temperature_repo.dart';
import 'package:my_project/data/connectivity_service.dart';
import 'package:my_project/data/local_temperature_repo.dart';
import 'package:my_project/data/local_user_repo.dart';
import 'package:my_project/data/session_repo.dart';
import 'package:my_project/data/temperature_service.dart';
import 'package:my_project/state/auth_controller.dart';
import 'package:my_project/state/profile_controller.dart';
import 'package:my_project/state/register_controller.dart';
import 'package:my_project/state/temperature_controller.dart';

class AppDependencies {
  AppDependencies() {
    authCubit.restoreSession(savedUsername);
    temperatureCubit.start();
  }

  final userRepository = LocalUserRepository();
  final sessionRepository = SessionRepository();
  final connectivityService = ConnectivityService();
  final apiTemperatureRepository = ApiTemperatureRepository();
  final localTemperatureRepository = LocalTemperatureRepository();

  late final temperatureService = TemperatureService(
    apiRepository: apiTemperatureRepository,
    localRepository: localTemperatureRepository,
    connectivityService: connectivityService,
  );

  late final authCubit = AuthCubit(
    userRepository: userRepository,
    sessionRepository: sessionRepository,
    connectivityService: connectivityService,
  );

  late final registerCubit = RegisterCubit(
    userRepository: userRepository,
  );

  late final profileCubit = ProfileCubit(
    userRepository: userRepository,
    sessionRepository: sessionRepository,
    authCubit: authCubit,
  );

  late final temperatureCubit = TemperatureCubit(
    temperatureService: temperatureService,
  );

  String? get savedUsername => sessionRepository.getSavedUsername();
}
