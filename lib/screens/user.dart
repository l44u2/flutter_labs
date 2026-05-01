import 'package:flutter/material.dart';
import 'package:my_project/data/local_user_repo.dart';
import 'package:my_project/data/session_repo.dart';
import 'package:my_project/data/user.dart';
import 'package:my_project/data/user_validator.dart';
import 'package:my_project/widgets/primbut.dart';
import 'package:my_project/widgets/text.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({required this.username, super.key});

  final String username;

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  late TextEditingController usernameController;
  late TextEditingController emailController;
  late TextEditingController passwordController;
  late LocalUserRepository repo;
  late User currentUser;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    usernameController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    repo = LocalUserRepository();
    _loadUser();
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final user = await repo.getUser(widget.username);
    if (user != null && mounted) {
      setState(() {
        currentUser = user;
        usernameController.text = user.username;
        emailController.text = user.email;
        passwordController.text = user.password;
        isLoading = false;
      });
    }
  }

  Future<void> _handleSaveChanges() async {
    final usernameError = Validator.validateUsername(usernameController.text);
    final emailError = Validator.validateEmail(emailController.text);
    final passwordError = Validator.validatePassword(passwordController.text);

    if (usernameError != null || emailError != null || passwordError != null) {
      return;
    }

    final updatedUser = User(
      username: usernameController.text,
      email: emailController.text,
      password: passwordController.text,
    );

    if (currentUser.username != updatedUser.username) {
      await repo.deleteUser(currentUser.username);
    }
    await repo.updateUser(updatedUser);
    await SessionRepository().saveSession(updatedUser.username);

    if (!mounted) return;

    setState(() {
      currentUser = updatedUser;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated')),
    );
  }

  Future<void> _handleDeleteUser() async {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to delete your account? '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await repo.deleteUser(currentUser.username);
              await SessionRepository().clearSession();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: Colors.lightBlue,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('lib/resources/icon.png', height: 32),
              const Text('Temp\nProfile'),
            ],
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.lightBlue,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('lib/resources/icon.png', height: 32),
            const Text('Temp\nProfile'),
          ],
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 20,
        children: [
          const CircleAvatar(
            radius: 48,
            child: Icon(Icons.person, size: 48),
          ),
          Text(usernameController.text),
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
          PrimaryButton(
            label: 'Save Changes',
            onPressed: _handleSaveChanges,
          ),
          ElevatedButton.icon(
            onPressed: _handleDeleteUser,
            icon: const Icon(Icons.delete),
            label: const Text('Delete Account'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
