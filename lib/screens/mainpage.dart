import 'dart:async';

import 'package:flutter/material.dart';
import 'package:my_project/data/session_repo.dart';
import 'package:my_project/data/temperature_report.dart';
import 'package:my_project/data/temperature_service.dart';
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
  final TemperatureService _temperatureService = TemperatureService();
  late Future<TemperatureReport> _reportFuture;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _reportFuture = _temperatureService.getLatestTemperature();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _refresh(),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _temperatureService.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final reportFuture = _temperatureService.getLatestTemperature();
    setState(() {
      _reportFuture = reportFuture;
    });
    try {
      await reportFuture;
    } on Object {
      return;
    }
  }

  Future<void> _handleLogout() async {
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
    if (!shouldLogout) return;

    await SessionRepository().clearSession();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  double _progressValue(TemperatureReport report) {
    return (report.temperature / 100).clamp(0, 1).toDouble();
  }

  String _updatedText(DateTime value) {
    final local = value.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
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
            onPressed: _refresh,
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(
              context,
              '/userprofile',
              arguments: widget.username,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: FutureBuilder<TemperatureReport>(
        future: _reportFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Could not load temperature data.\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }
          return TemperatureDashboard(
            maxWidth: width > 600 ? 480 : width * 0.9,
            report: snapshot.requireData,
            progress: _progressValue(snapshot.requireData),
            updatedText: _updatedText(snapshot.requireData.updatedAt),
          );
        },
      ),
    );
  }
}
