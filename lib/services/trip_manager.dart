import 'dart:io' show Platform;

import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/watheera_models.dart';
import 'sensor_collector.dart';
import 'sync_service.dart';

/// Starts a trip at driving speed or on Start Trip, checks GPS and
/// permissions, ends the trip after a stationary period, and returns the trip
/// history and overall score (UC-03, UC-05, PB-02).
class TripManager {
  final double autoStartSpeedKmh;
  final int stopTimeoutSec;

  final SensorCollector _sensorCollector;
  final SyncService _syncService;
  final Future<bool> Function() _permissionCheck;
  final List<Trip> _localTrips = [];

  DateTime? _stoppedSince;

  TripManager({
    this.autoStartSpeedKmh = 15.0,
    this.stopTimeoutSec = 180,
    SensorCollector? sensorCollector,
    SyncService? syncService,
    Future<bool> Function()? permissionCheck,
  })  : _sensorCollector = sensorCollector ?? SensorCollector(),
        _syncService = syncService ?? SyncService(),
        _permissionCheck = permissionCheck ?? _devicePermissions;

  SensorCollector get sensorCollector => _sensorCollector;

  Trip? get activeTrip {
    for (final t in _localTrips) {
      if (t.status == TripStatus.active) return t;
    }
    return null;
  }

  /// True when the car is moving at driving speed.
  bool detectDrivingSpeed(double speedKmh) => speedKmh >= autoStartSpeedKmh;

  /// Called with each GPS speed while no trip is running (automatic start),
  /// and while a trip is running (automatic end after [stopTimeoutSec]).
  /// Returns the trip that was started, if any.
  Future<Trip?> onSpeedSample(double speedKmh, User user) async {
    final current = activeTrip;
    if (current == null) {
      if (detectDrivingSpeed(speedKmh)) {
        return startTrip(user, StartMode.automatic);
      }
      return null;
    }
    if (speedKmh < 3.0) {
      _stoppedSince ??= DateTime.now();
      if (DateTime.now().difference(_stoppedSince!).inSeconds >=
          stopTimeoutSec) {
        await endTrip(current);
      }
    } else {
      _stoppedSince = null;
    }
    return null;
  }

  /// GPS must be on and location and motion permissions granted.
  Future<bool> checkPermissions() => _permissionCheck();

  static Future<bool> _devicePermissions() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    final location = await Permission.locationWhenInUse.request();
    if (!location.isGranted) return false;
    // Motion permission exists on iOS only; Android gives the accelerometer
    // and gyroscope without asking.
    if (Platform.isIOS) {
      final sensors = await Permission.sensors.request();
      return sensors.isGranted || sensors.isLimited;
    }
    return true;
  }

  Future<Trip> startTrip(User user, StartMode mode) async {
    if (user.privacyConsentAt == null) {
      throw StateError(
          'Privacy consent must be granted before trip recording (NFR-05).');
    }
    final active = activeTrip;
    if (active != null) return active;

    final permitted = await checkPermissions();
    if (!permitted) {
      throw StateError('Location and motion sensor permissions are required.');
    }
    final trip = Trip(
      tripId: 'trip_${DateTime.now().millisecondsSinceEpoch}',
      userId: user.userId,
      startMode: mode,
    );
    trip.start();
    _stoppedSince = null;
    _localTrips.add(trip);
    await _sensorCollector.startCollecting(trip);
    return trip;
  }

  Future<void> endTrip(Trip trip) async {
    await _sensorCollector.stopCollecting();
    trip.end();
    _stoppedSince = null;
    await _syncService.enqueue(trip);
    try {
      final uploaded = await _syncService.syncPending();
      if (uploaded > 0) trip.syncStatus = SyncStatus.synced;
    } catch (_) {
      // Offline or Firebase not ready: the trip stays pending (NFR-10).
    }
  }

  /// Trips recorded in this session, newest first.
  List<Trip> getTripHistory() => _localTrips.reversed.toList();

  /// Average score of the ended trips, or null when there are none.
  int? getOverallScore() {
    final ended =
        _localTrips.where((t) => t.status == TripStatus.ended).toList();
    if (ended.isEmpty) return null;
    final total = ended.fold<int>(
        0, (sum, t) => sum + t.calculateScore(BehaviorClass.normal).score);
    return (total / ended.length).round();
  }
}
