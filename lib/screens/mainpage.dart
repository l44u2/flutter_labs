import 'dart:async';

import 'package:flutter/material.dart';
import 'package:my_project/data/connectivity_service.dart';
import 'package:my_project/data/mqtt_temperature_service.dart';
import 'package:my_project/data/session_repo.dart';
import 'package:my_project/widgets/stats.dart';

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
  final ConnectivityService _connectivityService = ConnectivityService();
  final MqttTemperatureService _mqttService = MqttTemperatureService();

  StreamSubscription<bool>? _connectivitySubscription;
  StreamSubscription<String>? _temperatureSubscription;
  bool _isOnline = true;
  bool _isMqttConnected = false;
  String _temperature = '--';
  String _status = 'Connecting';

  @override
  void initState() {
    super.initState();
    unawaited(_startConnectivityMonitoring());
    _temperatureSubscription = _mqttService.temperatureStream.listen(
      (temperature) {
        if (!mounted) return;

        setState(() {
          _temperature = temperature;
        });
      },
    );
  }

  @override
  void dispose() {
    unawaited(_connectivitySubscription?.cancel());
    unawaited(_temperatureSubscription?.cancel());
    unawaited(_mqttService.dispose());
    super.dispose();
  }

  Future<void> _startConnectivityMonitoring() async {
    final isOnline = await _connectivityService.isOnline();
    if (!mounted) return;

    setState(() {
      _isOnline = isOnline;
    });

    if (widget.startedFromSavedSession && !isOnline) {
      _showMessage(
        'Saved session restored without Internet. MQTT data is limited.',
      );
    }

    if (isOnline) {
      await _connectMqtt();
    } else {
      setState(() {
        _status = 'Offline';
      });
    }

    _connectivitySubscription = _connectivityService.isOnlineStream.listen(
      (isOnline) async {
        if (!mounted || isOnline == _isOnline) return;

        setState(() {
          _isOnline = isOnline;
        });

        if (isOnline) {
          _showMessage('Internet connection restored.');
          await _connectMqtt();
        } else {
          _mqttService.disconnect();
          setState(() {
            _isMqttConnected = false;
            _status = 'Offline';
          });
          _showMessage('Internet connection lost.');
        }
      },
    );
  }

  Future<void> _connectMqtt() async {
    setState(() {
      _status = 'Connecting';
    });

    try {
      await _mqttService.connect();
      if (!mounted) return;

      setState(() {
        _isMqttConnected = true;
        _status = 'Live';
      });
    } on Object {
      if (!mounted) return;

      setState(() {
        _isMqttConnected = false;
        _status = 'MQTT error';
      });
      _showMessage('Could not connect to the MQTT broker.');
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
    _mqttService.disconnect();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  double? _progressValue() {
    final value = double.tryParse(_temperature);
    if (value == null) return null;

    return (value / 100).clamp(0, 1).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final temperatureText = _temperature == '--' ? '--' : '$_temperature C';

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.lightBlue,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('lib/resources/icon.png', height: 32),
            const Text('Temp\nDashboard'),
          ],
        ),
        actions: [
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
      body: ExcludeSemantics(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 20,
            children: [
              const Text(
                'Living Room',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 160,
                    width: 160,
                    child: CircularProgressIndicator(
                      value: _progressValue(),
                      strokeWidth: 12,
                      backgroundColor: Colors.black12,
                      color: _isOnline ? Colors.lightBlue : Colors.grey,
                    ),
                  ),
                  Column(
                    spacing: 4,
                    children: [
                      Text(
                        temperatureText,
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: width > 600 ? 480 : width * 0.9,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    StatCard(
                      label: 'Internet',
                      value: _isOnline ? 'Online' : 'Offline',
                      icon: Icons.wifi,
                    ),
                    StatCard(
                      label: 'MQTT',
                      value: _isMqttConnected ? 'Connected' : 'Disconnected',
                      icon: Icons.sensors,
                    ),
                    StatCard(
                      label: 'Status',
                      value: _status,
                      icon: Icons.thermostat,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
