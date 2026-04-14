import 'package:flutter/material.dart';
import 'package:my_project/widgets/primbut.dart';
import 'package:my_project/widgets/text.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.lightBlue,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('lib/resources/icon.png', height: 32),
            const Text('Temp\nLog In'),
          ],
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 20,
        children: [
          const Text('Sign in into your Smart Thermometer'),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: width > 600 ? 480 : width * 0.9,
            ),
            child: const Column(
              spacing: 12,
              children: [
                AuthTextField(hint: 'Username'),
                AuthTextField(hint: 'Password', obscure: true),
              ],
            ),
          ),
          PrimaryButton(
            label: 'Sign In!',
            onPressed: () => Navigator.pushNamed(context, '/main'),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 20,
            children: [
              const Text("Don't have an account?"),
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/register'),
                child: const Text('Sign Up!'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
