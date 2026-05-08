import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/state/auth_controller.dart';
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
    final success = await context.read<AuthCubit>().signIn(
      usernameController.text,
      passwordController.text,
    );
    if (success && mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/main',
        (route) => false,
        arguments: usernameController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: Colors.lightBlue,
          title: const AppLogoTitle('Temp\nLog In'),
        ),
        body: LoginBody(
          usernameController: usernameController,
          passwordController: passwordController,
          usernameError: state.usernameError,
          passwordError: state.passwordError,
          networkError: state.networkError,
          isLoading: state.isLoading,
          onSignIn: _handleSignIn,
        ),
      ),
    );
  }
}
