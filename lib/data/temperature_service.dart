import 'package:my_project/data/api_temperature_repo.dart';
import 'package:my_project/data/connectivity_service.dart';
import 'package:my_project/data/local_temperature_repo.dart';
import 'package:my_project/data/temperature_report.dart';

class TemperatureService {
  TemperatureService({
    ApiTemperatureRepository? apiRepository,
    LocalTemperatureRepository? localRepository,
    ConnectivityService? connectivityService,
  })  : _apiRepository = apiRepository ?? ApiTemperatureRepository(),
        _localRepository = localRepository ?? LocalTemperatureRepository(),
        _connectivityService = connectivityService ?? ConnectivityService();

  final ApiTemperatureRepository _apiRepository;
  final LocalTemperatureRepository _localRepository;
  final ConnectivityService _connectivityService;

  Future<TemperatureReport> getLatestTemperature() async {
    final cached = await _localRepository.getLatest();

    if (!await _connectivityService.isOnline()) {
      if (cached != null) return cached;
      throw Exception('No Internet connection and no cached data.');
    }

    try {
      final report = await _apiRepository.getLatest();
      await _localRepository.saveLatest(report);
      return report;
    } on Object {
      if (cached != null) return cached;
      rethrow;
    }
  }

  void dispose() {
    _apiRepository.dispose();
  }
}
