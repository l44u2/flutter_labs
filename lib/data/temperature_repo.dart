import 'package:my_project/data/temperature_report.dart';

abstract class TemperatureRepository {
  Future<TemperatureReport?> getLatest();
}
