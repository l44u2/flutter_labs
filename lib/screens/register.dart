import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/data/user_validator.dart';
import 'package:my_project/state/register_controller.dart';
import 'package:my_project/widgets/app_logo_title.dart';
import 'package:my_project/widgets/primbut.dart';
import 'package:my_project/widgets/text.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late TextEditingController usernameController;
  late TextEditingController emailController;
  late TextEditingController passwordController;
  late TextEditingController confirmPasswordController;

  @override
  void initState() {
    super.initState();
    usernameController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    confirmPasswordController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.read<RegisterCubit>().reset();
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _updateFormValidity() {
    context.read<RegisterCubit>().updateValidity(
          username: usernameController.text,
          email: emailController.text,
          password: passwordController.text,
          confirmPassword: confirmPasswordController.text,
        );
  }

  Future<void> _handleSignUp() async {
    final cubit = context.read<RegisterCubit>();
    final success = await cubit.register(
      username: usernameController.text,
      email: emailController.text,
      password: passwordController.text,
    );
    if (!mounted) return;

    final message = cubit.state.message;
    if (!success && message != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      return;
    }
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return BlocBuilder<RegisterCubit, RegisterState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: Colors.lightBlue,
          title: const AppLogoTitle('Temp\nRegister'),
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
              child: Column(
                spacing: 12,
                children: [
                  AuthTextField(
                    hint: 'Username',
                    controller: usernameController,
                    validator: Validator.validateUsername,
                    onValidationChanged: _updateFormValidity,
                  ),
                  AuthTextField(
                    hint: 'Email',
                    controller: emailController,
                    validator: Validator.validateEmail,
                    onValidationChanged: _updateFormValidity,
                  ),
                  AuthTextField(
                    hint: 'Password',
                    obscure: true,
                    controller: passwordController,
                    validator: Validator.validatePassword,
                    onValidationChanged: _updateFormValidity,
                  ),
                  AuthTextField(
                    hint: 'Confirm Password',
                    obscure: true,
                    controller: confirmPasswordController,
                    validator: (confirmPwd) => Validator.validateConfirmPassword(
                      passwordController.text,
                      confirmPwd,
                    ),
                    onValidationChanged: _updateFormValidity,
                  ),
                ],
              ),
            ),
            PrimaryButton(
              label: 'Sign Up!',
              onPressed: _handleSignUp,
              enabled: state.isFormValid,
            ),
          ],
        ),
      ),
    );
  }
}
