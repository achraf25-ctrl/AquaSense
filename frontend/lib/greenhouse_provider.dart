import 'package:flutter/foundation.dart';

import 'models.dart';

class GreenhouseProvider extends ChangeNotifier {
  static const samples = [
    (24.0, 48, 42),
    (28.0, 39, 25),
    (22.0, 55, 50),
    (30.0, 35, 20),
  ];
  int _index = 0, _threshold = 35;
  bool _pump = false;
  DateTime? pumpChanged, adjusted;
  final _events = <GreenhouseEvent>[];
  final _recent = <SensorReading>[];
  GreenhouseProvider({bool available = true}) {
    if (available) {
      _read();
    }
  }
  int get currentIndex => _index;
  int get soilThreshold => _threshold;
  bool get pumpOn => _pump;
  String get pumpLabel => pumpOn ? 'Pompe activée' : 'Pompe désactivée';
  String get id => 'M${_index + 1}';
  List<GreenhouseEvent> get events => List.unmodifiable(_events);
  List<SensorReading> get recentReadings => List.unmodifiable(_recent);
  SensorReading? get currentReading => _recent.lastOrNull;
  bool get isSoilDry =>
      currentReading != null && currentReading!.soilHumidity < _threshold;
  String get greenhouseStatus => currentReading == null
      ? 'Aucune donnée'
      : isSoilDry
      ? 'Sol sec'
      : 'État normal';
  void _read() {
    final (t, a, s) = samples[_index];
    _recent.add(SensorReading(t, a, s));
    if (_recent.length > 5) {
      _recent.removeAt(0);
    }
  }

  // Seules les transitions produisent une entrée d’alerte.
  void _finish(bool wasDry) {
    if (wasDry != isSoilDry) {
      addEvent(
        isSoilDry ? EventType.dry : EventType.normal,
        isSoilDry ? 'Alerte sol sec' : 'Retour à la normale',
      );
    }
    notifyListeners();
  }

  void addEvent(EventType type, String description) =>
      _events.insert(0, GreenhouseEvent(type, description));
  void simulateNextReading() {
    final before = isSoilDry;
    if (currentReading != null) {
      _index = (_index + 1) % samples.length;
    }
    _read();
    addEvent(
      EventType.reading,
      'Nouvelle mesure $id · Sol ${currentReading!.soilHumidity} %',
    );
    _finish(before);
  }

  void updateThreshold(int value) {
    final before = isSoilDry;
    final next = value.clamp(0, 100);
    if (next == _threshold) {
      return;
    }
    addEvent(EventType.threshold, 'Seuil modifié · $_threshold → $next %');
    _threshold = next;
    adjusted = DateTime.now();
    _finish(before);
  }

  void togglePump() {
    _pump = !_pump;
    pumpChanged = DateTime.now();
    addEvent(_pump ? EventType.on : EventType.off, pumpLabel);
    notifyListeners();
  }

  void clearHistory() {
    _events.clear();
    notifyListeners();
  }

  Map<String, dynamic> getGreenhouseContext() => {
    ...?currentReading?.values(),
    'measurement_id': currentReading == null ? null : id,
    'soil_threshold': _threshold,
    'pump_on': _pump,
    'is_soil_dry': isSoilDry,
    'data_source': 'simulation',
    'recent_readings': _recent.map((r) => r.json()).toList(),
    'recent_events': _events.take(10).map((e) => e.json()).toList(),
  };
}
