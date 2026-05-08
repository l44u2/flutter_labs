import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:my_project/data/temperature_report.dart';
import 'package:my_project/data/temperature_repo.dart';

class LocalTemperatureRepository implements TemperatureRepository {
  static const String boxName = 'temperature_cache';
  static const String _latestKey = 'latest_report';

  Box<String> get _box => Hive.box<String>(boxName);

  @override
  Future<TemperatureReport?> getLatest() async {
    final cachedJson = _box.get(_latestKey);
    if (cachedJson == null) return null;
    final data = jsonDecode(cachedJson) as Map<String, Object?>;
    return TemperatureReport.fromJson(data).asCached();
  }

  Future<void> saveLatest(TemperatureReport report) async {
    await _box.put(_latestKey, jsonEncode(report.toJson()));
  }
}
