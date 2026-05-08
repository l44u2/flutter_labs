import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:my_project/data/local_temperature_repo.dart';
import 'package:my_project/data/session_repo.dart';
import 'package:my_project/data/user.dart';
import 'package:my_project/screens/login.dart';
import 'package:my_project/screens/mainpage.dart';
import 'package:my_project/screens/register.dart';
import 'package:my_project/screens/user.dart';
import 'package:my_project/state/app_dependencies.dart';
import 'package:my_project/state/auth_controller.dart';
import 'package:my_project/state/profile_controller.dart';
import 'package:my_project/state/register_controller.dart';
import 'package:my_project/state/temperature_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(UserAdapter());
  await Hive.openBox<User>('users');
  await Hive.openBox<String>(LocalTemperatureRepository.boxName);
  await SessionRepository.openBox();
  final dependencies = AppDependencies();
  final savedUsername = dependencies.savedUsername;

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) => dependencies.authCubit,
        ),
        BlocProvider<RegisterCubit>(
          create: (_) => dependencies.registerCubit,
        ),
        BlocProvider<ProfileCubit>(
          create: (_) => dependencies.profileCubit,
        ),
        BlocProvider<TemperatureCubit>(
          create: (_) => dependencies.temperatureCubit,
        ),
      ],
      child: MaterialApp(
        title: 'Smart Thermometer App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        ),
        initialRoute: savedUsername == null ? '/login' : '/main',
        onGenerateInitialRoutes: (initialRoute) {
          if (initialRoute == '/main') {
            return [
              MaterialPageRoute<void>(
                builder: (context) => MainScreen(
                  username: savedUsername ?? '',
                  startedFromSavedSession: true,
                ),
              ),
            ];
          }
          return [
            MaterialPageRoute<void>(
              builder: (context) => const LoginScreen(),
            ),
          ];
        },
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/main') {
            final arguments = settings.arguments;
            final username = switch (arguments) {
              final String value => value,
              final Map<String, Object?> value => value['username'] as String?,
              _ => null,
            };
            final startedFromSavedSession = arguments is Map<String, Object?> &&
                arguments['startedFromSavedSession'] == true;

            return MaterialPageRoute<void>(
              builder: (context) => MainScreen(
                username: username ?? '',
                startedFromSavedSession: startedFromSavedSession,
              ),
            );
          } else if (settings.name == '/userprofile') {
            final username = settings.arguments as String?;
            return MaterialPageRoute<void>(
              builder: (context) => UserProfileScreen(username: username ?? ''),
            );
          }
          return null;
        },
      ),
    ),
  );
}
