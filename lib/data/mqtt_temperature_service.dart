import 'dart:async';
import 'dart:convert';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:my_project/data/mqtt_client_factory.dart';

class MqttTemperatureService {
  MqttTemperatureService()
      : _client = createMqttClient(
          'flutter_lab4_${DateTime.now().millisecondsSinceEpoch}',
        );

  static const String topic = 'iot_flutter_lab4/ignat/temperature';

  final MqttClient _client;
  final StreamController<String> _temperatureController =
      StreamController<String>.broadcast();

  Stream<String> get temperatureStream => _temperatureController.stream;

  bool get isConnected {
    return _client.connectionStatus?.state == MqttConnectionState.connected;
  }

  Future<void> connect() async {
    if (isConnected) return;

    _client.logging(on: false);
    _client.keepAlivePeriod = 20;
    _client.autoReconnect = true;
    _client.onDisconnected = _handleDisconnected;

    _client.connectionMessage = MqttConnectMessage()
        .withClientIdentifier(_client.clientIdentifier)
        .startClean()
        .withWillQos(MqttQos.atMostOnce);

    try {
      await _client.connect();
    } on Exception {
      _client.disconnect();
      rethrow;
    }

    if (!isConnected) {
      throw Exception('MQTT connection failed');
    }

    _client.subscribe(topic, MqttQos.atMostOnce);
    _client.updates?.listen(_handleMessages);
  }

  void disconnect() {
    if (isConnected) {
      _client.disconnect();
    }
  }

  Future<void> dispose() async {
    disconnect();
    await _temperatureController.close();
  }

  void _handleMessages(List<MqttReceivedMessage<MqttMessage>> messages) {
    if (messages.isEmpty) return;

    final message = messages.first.payload;
    if (message is! MqttPublishMessage) return;

    final payload = MqttPublishPayload.bytesToStringAsString(
      message.payload.message,
    );
    _temperatureController.add(_parseTemperature(payload));
  }

  String _parseTemperature(String payload) {
    final trimmedPayload = payload.trim();
    final directValue = num.tryParse(trimmedPayload);
    if (directValue != null) {
      return directValue.toString();
    }

    try {
      final decodedPayload = jsonDecode(trimmedPayload);
      if (decodedPayload is Map<String, Object?>) {
        final temperature = decodedPayload['temperature'];
        if (temperature is num) {
          return temperature.toString();
        }
        if (temperature is String) {
          return num.tryParse(temperature)?.toString() ?? temperature;
        }
      }
    } on FormatException {
      return trimmedPayload;
    }

    return trimmedPayload;
  }

  void _handleDisconnected() {}
}
