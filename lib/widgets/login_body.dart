import 'package:flutter/material.dart';
import 'package:my_project/widgets/primbut.dart';
import 'package:my_project/widgets/text.dart';

class LoginBody extends StatelessWidget {
  const LoginBody({
    required this.usernameController,
    required this.passwordController,
    required this.isLoading,
    required this.onSignIn,
    super.key,
    this.usernameError,
    this.passwordError,
    this.networkError,
  });

  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final String? usernameError;
  final String? passwordError;
  final String? networkError;
  final bool isLoading;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 20,
      children: [
        const Text('Sign in into your Smart Thermometer'),
        if (networkError != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              networkError ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width > 600 ? 480 : width * 0.9),
          child: Column(
            spacing: 12,
            children: [
              AuthTextField(
                hint: 'Username',
                controller: usernameController,
                validator: (username) {
                  if (username.isEmpty) return 'Username cannot be empty';
                  return null;
                },
                externalErrorMessage: usernameError,
              ),
              AuthTextField(
                hint: 'Password',
                obscure: true,
                controller: passwordController,
                validator: (password) {
                  if (password.isEmpty) return 'Password cannot be empty';
                  return null;
                },
                externalErrorMessage: passwordError,
              ),
            ],
          ),
        ),
        PrimaryButton(
          label: isLoading ? 'Signing in...' : 'Sign In!',
          onPressed: onSignIn,
          enabled: !isLoading,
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
    );
  }
}
