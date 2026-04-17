import 'package:flutter/material.dart';
import 'package:my_project/widgets/stats.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({required this.username, super.key});

  final String username;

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
            const Text('Temp\nDashboard'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(context, '/userprofile', arguments: username),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 20,
          children: [
            const Text(
              'Living Room',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 160,
                  width: 160,
                  child: CircularProgressIndicator(
                    value: 0.65,
                    strokeWidth: 12,
                    backgroundColor: Colors.black12,
                    color: Colors.lightBlue,
                  ),
                ),
                Column(
                  spacing: 4,
                  children: [
                    Text(
                      '49°C',
                      style: TextStyle(fontSize: 36,
                       fontWeight: FontWeight.bold),
                    ),
                    Text('Target: 7°C'),
                  ],
                ),
              ],
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: width > 600 ? 480 : width * 0.9,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  StatCard(label: 'Humidity',
                   value: '45%', icon: Icons.water_drop),
                  StatCard(label: 'Feels Like',
                   value: '22.1°C', icon: Icons.thermostat),
                  StatCard(label: 'Status',
                   value: 'Heating', icon: Icons.local_fire_department),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
