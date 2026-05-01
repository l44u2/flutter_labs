import 'package:flutter/material.dart';
import 'package:my_project/data/connectivity_service.dart';
import 'package:my_project/data/local_user_repo.dart';
import 'package:my_project/data/session_repo.dart';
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
  String? networkError;
  bool isLoading = false;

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
      networkError = null;
      isLoading = true;
    });

    final username = usernameController.text;
    final password = passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    final hasInternet = await ConnectivityService().isOnline();
    if (!mounted) return;

    if (!hasInternet) {
      setState(() {
        networkError = 'No Internet connection. Sign in is unavailable.';
        isLoading = false;
      });
      return;
    }

    final repo = LocalUserRepository();
    final user = await repo.getUser(username);

    if (!mounted) return;

    if (user == null) {
      setState(() {
        usernameError = 'User not found';
        isLoading = false;
      });
    } else if (user.password != password) {
      setState(() {
        passwordError = 'Wrong password';
        isLoading = false;
      });
    } else {
      await SessionRepository().saveSession(username);
      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/main',
        (route) => false,
        arguments: username,
      );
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
            label: isLoading ? 'Signing in...' : 'Sign In!',
            onPressed: _handleSignIn,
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
      ),
    );
  }
}
