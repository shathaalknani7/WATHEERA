import '../models/watheera_models.dart';

/// Checks each sensor window for speeding, harsh braking and aggressive
/// acceleration (FR-03, PB-03). It is the rule-based baseline that the LSTM
/// model of later sprints is compared against.
class RuleEngine {
  static const double defaultSpeedingLimitKmh = 120.0;
  static const double defaultSpeedingMarginKmh = 10.0;
  static const double defaultHarshBrakingG = -0.45;
  static const double defaultHarshAccelerationG = 0.40;
  static const double _gravity = 9.80665;

  final double speedingLimitKmh;
  final double harshBrakingG;
  final double harshAccelerationG;

  const RuleEngine({
    this.speedingLimitKmh = defaultSpeedingLimitKmh,
    this.harshBrakingG = defaultHarshBrakingG,
    this.harshAccelerationG = defaultHarshAccelerationG,
  });

  /// Longitudinal G of a reading in the vehicle frame. After
  /// [SensorCollector.reorientAxes] the x axis holds the size of the
  /// horizontal acceleration, so its sign is taken from the speed trend:
  /// negative while the car slows down, positive while it speeds up.
  static double longitudinalG(SensorReading reading, SensorReading? previous) {
    final magnitudeG = reading.accelerometer.x.abs() / _gravity;
    if (previous == null) return 0.0;
    final speedChange = reading.speedKmh - previous.speedKmh;
    if (speedChange < 0) return -magnitudeG;
    if (speedChange > 0) return magnitudeG;
    return 0.0;
  }

  List<DrivingEvent> evaluate(List<SensorReading> window) {
    final List<DrivingEvent> detectedEvents = [];
    for (int i = 0; i < window.length; i++) {
      final reading = window[i];
      final previous = i > 0 ? window[i - 1] : null;

      if (reading.gpsAvailable &&
          reading.speedKmh > (speedingLimitKmh + defaultSpeedingMarginKmh)) {
        detectedEvents.add(_event(EventType.speeding, Severity.high, reading));
      }

      final g = longitudinalG(reading, previous);
      if (g <= harshBrakingG) {
        detectedEvents.add(_event(EventType.harshBraking,
            g <= harshBrakingG - 0.15 ? Severity.high : Severity.medium,
            reading));
      } else if (g >= harshAccelerationG) {
        detectedEvents.add(_event(EventType.aggressiveAcceleration,
            g >= harshAccelerationG + 0.15 ? Severity.high : Severity.medium,
            reading));
      }
    }
    return detectedEvents;
  }

  DrivingEvent _event(EventType type, Severity severity, SensorReading r) {
    return DrivingEvent(
      eventId: 'evt_${type.name}_${r.timestamp.microsecondsSinceEpoch}',
      type: type,
      severity: severity,
      timestamp: r.timestamp,
      location: r.location,
      speedKmh: r.speedKmh,
    );
  }
}
