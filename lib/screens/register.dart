import 'package:flutter/material.dart';
import 'package:my_project/data/local_user_repo.dart';
import 'package:my_project/data/user.dart';
import 'package:my_project/data/user_validator.dart';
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

  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();
    usernameController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  bool _validateAllFields() {
    return Validator.validateUsername(usernameController.text) == null &&
        Validator.validateEmail(emailController.text) == null &&
        Validator.validatePassword(passwordController.text) == null &&
        Validator.validateConfirmPassword(
          passwordController.text,
          confirmPasswordController.text,
        ) ==
            null;
  }

  void _updateFormValidity() {
    setState(() {
      _isFormValid = _validateAllFields();
    });
  }

  Future<void> _handleSignUp() async {
    if (!_isFormValid) return;

    final user = User(
      username: usernameController.text,
      email: emailController.text,
      password: passwordController.text,
    );

    final repo = LocalUserRepository();
    final existingUser = await repo.getUser(user.username);
    if (!mounted) return;

    if (existingUser != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username already exists')),
      );
      return;
    }

    await repo.saveUser(user);

    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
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
            enabled: _isFormValid,
          ),
        ],
      ),
    );
  }
}
