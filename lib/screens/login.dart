import 'package:flutter/material.dart';
import 'package:my_project/data/connectivity_service.dart';
import 'package:my_project/data/local_user_repo.dart';
import 'package:my_project/data/session_repo.dart';
import 'package:my_project/widgets/app_logo_title.dart';
import 'package:my_project/widgets/login_body.dart';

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
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.lightBlue,
        title: const AppLogoTitle('Temp\nLog In'),
      ),
      body: LoginBody(
        usernameController: usernameController,
        passwordController: passwordController,
        usernameError: usernameError,
        passwordError: passwordError,
        networkError: networkError,
        isLoading: isLoading,
        onSignIn: _handleSignIn,
      ),
    );
  }
}
