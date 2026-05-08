import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/data/temperature_report.dart';
import 'package:my_project/data/temperature_service.dart';

class TemperatureState {
  const TemperatureState({
    this.report,
    this.error,
    this.isLoading = true,
  });

  final TemperatureReport? report;
  final Object? error;
  final bool isLoading;

  double get progress {
    final value = report?.temperature ?? 0;
    return (value / 100).clamp(0, 1).toDouble();
  }

  String get updatedText {
    final updatedAt = report?.updatedAt;
    if (updatedAt == null) return '--:--';

    final local = updatedAt.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class TemperatureCubit extends Cubit<TemperatureState> {
  TemperatureCubit({required TemperatureService temperatureService})
      : _temperatureService = temperatureService,
        super(const TemperatureState());

  final TemperatureService _temperatureService;

  Timer? _refreshTimer;

  void start() {
    _refreshTimer ??= Timer.periodic(
      const Duration(seconds: 2),
      (_) => refresh(),
    );
    refresh();
  }

  Future<void> refresh() async {
    emit(
      TemperatureState(
        report: state.report,
        isLoading: state.report == null,
      ),
    );

    try {
      final report = await _temperatureService.getLatestTemperature();
      emit(TemperatureState(report: report, isLoading: false));
    } on Object catch (exception) {
      emit(
        TemperatureState(
          report: state.report,
          error: exception,
          isLoading: false,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _refreshTimer?.cancel();
    _temperatureService.dispose();
    return super.close();
  }
}
