import 'dart:convert';
import 'dart:io';

import 'package:my_project/data/temperature_report.dart';
import 'package:my_project/data/temperature_repo.dart';

class ApiTemperatureRepository implements TemperatureRepository {
  ApiTemperatureRepository({HttpClient? client})
      : _client = client ?? HttpClient();

  static const String _host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'localhost',
  );
  static const int _port = int.fromEnvironment('API_PORT', defaultValue: 8080);
  static final Uri _uri = Uri.http('$_host:$_port', '/temperature/latest');

  final HttpClient _client;

  @override
  Future<TemperatureReport> getLatest() async {
    final request = await _client.getUrl(_uri).timeout(
      const Duration(seconds: 8),
    );
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();

    if (response.statusCode != HttpStatus.ok) {
      throw Exception('API returned ${response.statusCode}.');
    }

    final data = jsonDecode(body) as Map<String, Object?>;
    return TemperatureReport.fromApi(data);
  }

  void dispose() {
    _client.close(force: true);
  }
}
