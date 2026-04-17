import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:my_project/data/user.dart';
import 'package:my_project/screens/login.dart';
import 'package:my_project/screens/mainpage.dart';
import 'package:my_project/screens/register.dart';
import 'package:my_project/screens/user.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(UserAdapter());
  await Hive.openBox<User>('users');
  runApp(
    MaterialApp(
      title: 'Smart Thermometer App',
      debugShowCheckedModeBanner : false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/main') {
          final username = settings.arguments as String?;
          return MaterialPageRoute(
            builder: (context) => MainScreen(username: username ?? ''),
          );
        } else if (settings.name == '/userprofile') {
          final username = settings.arguments as String?;
          return MaterialPageRoute(
            builder: (context) => UserProfileScreen(username: username ?? ''),
          );
        }
        return null;
      },
    ),
  );
}
