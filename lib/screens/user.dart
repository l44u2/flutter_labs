import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/state/profile_controller.dart';
import 'package:my_project/widgets/app_logo_title.dart';
import 'package:my_project/widgets/user_profile_body.dart';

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
  bool _controllersFilled = false;
  bool _loadRequested = false;

  @override
  void initState() {
    super.initState();
    usernameController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadRequested) return;

    _loadRequested = true;
    context.read<ProfileCubit>().loadUser(widget.username);
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveChanges() async {
    final success = await context.read<ProfileCubit>().saveChanges(
      username: usernameController.text,
      email: emailController.text,
      password: passwordController.text,
    );
    if (!mounted) return;
    if (!success) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated')),
    );
  }

  Future<void> _handleDeleteUser() async {
    final profileCubit = context.read<ProfileCubit>();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to delete your account? '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await profileCubit.deleteCurrentUser();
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
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final user = state.currentUser;
        if (state.isLoading || user == null) {
          return Scaffold(
            appBar: AppBar(
              centerTitle: true,
              backgroundColor: Colors.lightBlue,
              title: const AppLogoTitle('Temp\nProfile'),
            ),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        if (!_controllersFilled) {
          usernameController.text = user.username;
          emailController.text = user.email;
          passwordController.text = user.password;
          _controllersFilled = true;
        }

        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            backgroundColor: Colors.lightBlue,
            title: const AppLogoTitle('Temp\nProfile'),
          ),
          body: UserProfileBody(
            username: user.username,
            usernameController: usernameController,
            emailController: emailController,
            passwordController: passwordController,
            onSave: _handleSaveChanges,
            onDelete: _handleDeleteUser,
          ),
        );
      },
    );
  }
}
