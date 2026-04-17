import 'package:flutter/material.dart';
import 'package:my_project/data/local_user_repo.dart';
import 'package:my_project/widgets/primbut.dart';
import 'package:my_project/widgets/text.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController usernameController;
  late TextEditingController passwordController;
  String? usernameError;
  String? passwordError;

  @override
  void initState() {
    super.initState();
    usernameController = TextEditingController();
    passwordController = TextEditingController();
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    setState(() {
      usernameError = null;
      passwordError = null;
    });

    final username = usernameController.text;
    final password = passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      return;
    }

    final repo = LocalUserRepository();
    final user = await repo.getUser(username);

    if (!mounted) return;

    if (user == null) {
      setState(() {
        usernameError = 'User not found';
      });
    } else if (user.password != password) {
      setState(() {
        passwordError = 'Wrong password';
      });
    } else {
      Navigator.pushNamed(context, '/main', arguments: username);
    }
  }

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
            label: 'Sign In!',
            onPressed: _handleSignIn,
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
