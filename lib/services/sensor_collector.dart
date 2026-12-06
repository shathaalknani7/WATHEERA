import 'dart:async';
import 'dart:math' as math;

import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../models/watheera_models.dart';

/// Reads GPS, accelerometer and gyroscope, reorients the axes and keeps a
/// short buffer of recent readings (FR-02, NFR-12, PB-02).
class SensorCollector {
  final int samplingRateHz;
  final int bufferSeconds;

  /// Called for every new reading, after it is added to the trip.
  void Function(SensorReading reading)? onReading;

  SensorCollector({this.samplingRateHz = 10, this.bufferSeconds = 5});

  final List<SensorReading> _buffer = [];
  StreamSubscription<AccelerometerEvent>? _accSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;
  StreamSubscription<Position>? _gpsSub;
  Timer? _timer;

  Vector3 _lastAcc = const Vector3(0, 0, 9.80665);
  Vector3 _lastGyro = const Vector3(0, 0, 0);
  Position? _lastPosition;
  DateTime? _lastFixAt;

  bool get isCollecting => _timer != null;

  Future<void> startCollecting(Trip trip) async {
    await stopCollecting();
    _buffer.clear();

    _accSub = accelerometerEventStream(
            samplingPeriod: SensorInterval.normalInterval)
        .listen((e) => _lastAcc = Vector3(e.x, e.y, e.z));
    _gyroSub = gyroscopeEventStream(
            samplingPeriod: SensorInterval.normalInterval)
        .listen((e) => _lastGyro = Vector3(e.x, e.y, e.z));
    _gpsSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 0,
      ),
    ).listen((p) {
      _lastPosition = p;
      _lastFixAt = DateTime.now();
    }, onError: (_) {});

    final period = Duration(milliseconds: (1000 / samplingRateHz).round());
    _timer = Timer.periodic(period, (_) => _sample(trip));
  }

  Future<void> stopCollecting() async {
    _timer?.cancel();
    _timer = null;
    await _accSub?.cancel();
    await _gyroSub?.cancel();
    await _gpsSub?.cancel();
    _accSub = null;
    _gyroSub = null;
    _gpsSub = null;
  }

  void _sample(Trip trip) {
    // GPS counts as lost when no fix arrived in the last 5 seconds (tunnels).
    final gpsAvailable = _lastPosition != null &&
        _lastFixAt != null &&
        DateTime.now().difference(_lastFixAt!).inSeconds < 5;
    final p = _lastPosition;
    final raw = SensorReading(
      timestamp: DateTime.now(),
      location: gpsAvailable ? GeoPoint(p!.latitude, p.longitude) : null,
      speedKmh: gpsAvailable ? math.max(0.0, p!.speed * 3.6) : 0.0,
      accelerometer: _lastAcc,
      gyroscope: _lastGyro,
      gpsAvailable: gpsAvailable,
    );
    final reading = reorientAxes(raw);

    final previous = trip.currentLocation;
    trip.addReading(reading);
    if (previous != null && reading.location != null) {
      trip.distanceKm += Geolocator.distanceBetween(
            previous.latitude,
            previous.longitude,
            reading.location!.latitude,
            reading.location!.longitude,
          ) /
          1000.0;
    }

    _buffer.add(reading);
    final maxSize = samplingRateHz * bufferSeconds;
    if (_buffer.length > maxSize) {
      _buffer.removeRange(0, _buffer.length - maxSize);
    }
    onReading?.call(reading);
  }

  /// Maps a reading from the phone frame to the vehicle frame, so the phone
  /// can be in a pocket, a bag or a holder (NFR-12). The vertical axis carries
  /// gravity and the x axis carries the size of the horizontal acceleration.
  SensorReading reorientAxes(SensorReading reading) {
    final ax = reading.accelerometer.x;
    final ay = reading.accelerometer.y;
    final az = reading.accelerometer.z;
    final norm = reading.accelerometer.magnitude;
    if (norm == 0) return reading;
    const gravity = 9.80665;
    final verticalZ = norm;
    final horizontalMag = math.sqrt(
      math.max(0.0, (ax * ax + ay * ay + az * az) - (gravity * gravity)),
    );
    return SensorReading(
      timestamp: reading.timestamp,
      location: reading.location,
      speedKmh: reading.speedKmh,
      accelerometer: Vector3(horizontalMag, 0.0, verticalZ),
      gyroscope: reading.gyroscope,
      gpsAvailable: reading.gpsAvailable,
    );
  }

  /// The most recent readings, oldest first.
  List<SensorReading> getWindow() => List.unmodifiable(_buffer);
}
