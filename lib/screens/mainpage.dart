import 'package:flashlight_plugin/flashlight_plugin.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/state/auth_controller.dart';
import 'package:my_project/state/temperature_controller.dart';
import 'package:my_project/widgets/app_logo_title.dart';
import 'package:my_project/widgets/temperature_dashboard.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({
    required this.username,
    super.key,
    this.startedFromSavedSession = false,
  });

  final String username;
  final bool startedFromSavedSession;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  bool _flashlightEnabled = false;
  bool _isChangingFlashlight = false;

  Future<void> _handleLogout(BuildContext context) async {
    final shouldLogout =
        await showDialog<bool>(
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

  Future<void> _showSecretFlashlightControl() async {
    if (!FlashlightPlugin.isSupportedPlatform) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Unsupported platform'),
          content: const Text(
            'Flashlight control is available only on Android devices.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Device control'),
          content: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Flashlight'),
            value: _flashlightEnabled,
            onChanged: _isChangingFlashlight
                ? null
                : (enabled) async {
                    setDialogState(() => _isChangingFlashlight = true);
                    await _setFlashlight(
                      enabled: enabled,
                      setDialogState: setDialogState,
                    );
                  },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setFlashlight({
    required bool enabled,
    required StateSetter setDialogState,
  }) async {
    try {
      if (enabled) {
        await FlashlightPlugin.onLight();
      } else {
        await FlashlightPlugin.offLight();
      }

      if (!mounted) return;
      setState(() => _flashlightEnabled = enabled);
      setDialogState(() => _isChangingFlashlight = false);
    } on PlatformException catch (error) {
      if (!mounted) return;
      setDialogState(() => _isChangingFlashlight = false);
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Flashlight unavailable'),
          content: Text(error.message ?? 'Could not control flashlight.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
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
        title: GestureDetector(
          onLongPress: _showSecretFlashlightControl,
          child: const AppLogoTitle('Temp\nDashboard'),
        ),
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
              arguments:
                  context.read<AuthCubit>().state.currentUsername ??
                  widget.username,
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
