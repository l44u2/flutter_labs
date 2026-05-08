import 'package:flutter/material.dart';
import 'package:my_project/data/temperature_report.dart';
import 'package:my_project/widgets/stats.dart';

class TemperatureDashboard extends StatelessWidget {
  const TemperatureDashboard({
    required this.report,
    required this.progress,
    required this.updatedText,
    required this.maxWidth,
    super.key,
  });

  final TemperatureReport report;
  final double progress;
  final String updatedText;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final source = report.fromCache ? 'Cached' : 'API';
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 20,
        children: [
          Text(
            report.location,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 160,
                width: 160,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 12,
                  backgroundColor: Colors.black12,
                  color: report.fromCache ? Colors.grey : Colors.lightBlue,
                ),
              ),
              Text(
                '${report.temperature.toStringAsFixed(1)} ${report.unit}',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                StatCard(label: 'Source', value: source, icon: Icons.cloud),
                StatCard(
                  label: 'Wind',
                  value: '${report.windSpeed.toStringAsFixed(1)} km/h',
                  icon: Icons.air,
                ),
                StatCard(
                  label: 'Updated',
                  value: updatedText,
                  icon: Icons.schedule,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
