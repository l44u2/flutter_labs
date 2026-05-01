import 'package:mqtt_client/mqtt_client.dart';

import 'package:my_project/data/mqtt_client_factory_io.dart'
    if (dart.library.html) 'mqtt_client_factory_web.dart';

MqttClient createMqttClient(String clientId) {
  return createPlatformMqttClient(clientId);
}
