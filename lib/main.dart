import 'package:flutter/material.dart';

import 'package:my_project/screens/login.dart';
import 'package:my_project/screens/mainpage.dart';
import 'package:my_project/screens/register.dart';
import 'package:my_project/screens/user.dart';



void main() {
  runApp(
    MaterialApp(
      title: 'Smart Thermometer App',
      debugShowCheckedModeBanner : false,
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.blue),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/userprofile': (context) => const UserProfileScreen(),
        '/main': (context) => const MainScreen(),
        
      },
    ),
  );
}
