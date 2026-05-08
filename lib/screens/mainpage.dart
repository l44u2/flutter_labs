import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/state/auth_controller.dart';
import 'package:my_project/state/temperature_controller.dart';
import 'package:my_project/widgets/app_logo_title.dart';
import 'package:my_project/widgets/temperature_dashboard.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({
    required this.username,
    super.key,
    this.startedFromSavedSession = false,
  });

  final String username;
  final bool startedFromSavedSession;

  Future<void> _handleLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Log out'),
            content: const Text('Are you sure you want to log out?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Log out'),
              ),
            ],
          ),
        ) ??
        false;
    if (!context.mounted || !shouldLogout) return;

    await context.read<AuthCubit>().logout();
    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.lightBlue,
        title: const AppLogoTitle('Temp\nDashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: context.read<TemperatureCubit>().refresh,
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(
              context,
              '/userprofile',
              arguments: context.read<AuthCubit>().state.currentUsername ??
                  username,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _handleLogout(context),
          ),
        ],
      ),
      body: BlocBuilder<TemperatureCubit, TemperatureState>(
        builder: (context, state) {
          final report = state.report;
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.error != null || report == null) {
            return Center(
              child: Text(
                'Could not load temperature data.\n${state.error}',
                textAlign: TextAlign.center,
              ),
            );
          }
          return TemperatureDashboard(
            maxWidth: width > 600 ? 480 : width * 0.9,
            report: report,
            progress: state.progress,
            updatedText: state.updatedText,
          );
        },
      ),
    );
  }
}
