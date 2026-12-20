class SensorReading {
  final double temperature;
  final int airHumidity, soilHumidity;
  final DateTime timestamp = DateTime.now();
  SensorReading(this.temperature, this.airHumidity, this.soilHumidity)
    : assert(
        airHumidity >= 0 &&
            airHumidity <= 100 &&
            soilHumidity >= 0 &&
            soilHumidity <= 100,
      );
  Map<String, dynamic> values() => {
    'temperature': temperature,
    'air_humidity': airHumidity,
    'soil_humidity': soilHumidity,
  };
  Map<String, dynamic> json() => {
    ...values(),
    'timestamp': timestamp.toIso8601String(),
  };
}

enum EventType { reading, dry, normal, on, off, threshold }

class GreenhouseEvent {
  final String description;
  final EventType type;
  final timestamp = DateTime.now();
  GreenhouseEvent(this.type, this.description);
  Map<String, String> json() => {
    'description': description,
    'timestamp': timestamp.toIso8601String(),
  };
}

class ChatMessage {
  final String content, role;
  final timestamp = DateTime.now();
  ChatMessage(this.role, this.content);
  Map<String, String> json() => {'role': role, 'content': content};
}
