import 'package:flutter/material.dart';
import 'package:my_project/data/user_validator.dart';
import 'package:my_project/widgets/primbut.dart';
import 'package:my_project/widgets/text.dart';

class UserProfileBody extends StatelessWidget {
  const UserProfileBody({
    required this.username,
    required this.usernameController,
    required this.emailController,
    required this.passwordController,
    required this.onSave,
    required this.onDelete,
    super.key,
  });

  final String username;
  final TextEditingController usernameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback onSave;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 20,
      children: [
        const CircleAvatar(
          radius: 48,
          child: Icon(Icons.person, size: 48),
        ),
        Text(username),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width > 600 ? 480 : width * 0.9),
          child: Column(
            spacing: 12,
            children: [
              AuthTextField(
                hint: 'Username',
                controller: usernameController,
                validator: Validator.validateUsername,
              ),
              AuthTextField(
                hint: 'Email',
                controller: emailController,
                validator: Validator.validateEmail,
              ),
              AuthTextField(
                hint: 'Password',
                obscure: true,
                controller: passwordController,
                validator: Validator.validatePassword,
              ),
            ],
          ),
        ),
        PrimaryButton(label: 'Save Changes', onPressed: onSave),
        ElevatedButton.icon(
          onPressed: onDelete,
          icon: const Icon(Icons.delete),
          label: const Text('Delete Account'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}
