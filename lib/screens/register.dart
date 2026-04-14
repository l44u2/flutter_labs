import 'package:flutter/material.dart';
import 'package:my_project/widgets/primbut.dart';
import 'package:my_project/widgets/text.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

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
            const Text('Temp\nRegister'),
          ],
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 20,
        children: [
          const Text('Registration Form'),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: width > 600 ? 480 : width * 0.9,
            ),
            child: const Column(
              spacing: 12,
              children: [
                AuthTextField(hint: 'Username'),
                AuthTextField(hint: 'Password', obscure: true),
                AuthTextField(hint: 'Confirm Password', obscure: true),
              ],
            ),
          ),
          PrimaryButton(
            label: 'Sign Up!',
            onPressed: () => Navigator.pushNamed(context, '/login'),
          ),
        ],
      ),
    );
  }
}
