// Sprint 1 unit tests (Table 6.2, UT-01 to UT-08).
// Run with:  flutter test test/sprint1_unit_test.dart
import 'package:flutter_test/flutter_test.dart';

import 'package:watheera/models/watheera_models.dart';
import 'package:watheera/services/auth_service.dart';
import 'package:watheera/services/rule_engine.dart';
import 'package:watheera/services/sensor_collector.dart';
import 'package:watheera/services/sync_service.dart';
import 'package:watheera/services/trip_manager.dart';

const double g = 9.80665;

/// Does not touch the phone sensors.
class FakeSensorCollector extends SensorCollector {
  bool started = false;
  @override
  Future<void> startCollecting(Trip trip) async => started = true;
  @override
  Future<void> stopCollecting() async => started = false;
}

/// Does not touch the local database or Firebase.
class FakeSyncService extends SyncService {
  final List<Trip> queued = [];
  @override
  Future<void> enqueue(Trip trip) async => queued.add(trip);
  @override
  Future<int> syncPending() async => 0;
}

SensorReading reading({
  required double speedKmh,
  double ax = 0,
  double ay = 0,
  double az = g,
  int ms = 0,
  bool gps = true,
}) {
  return SensorReading(
    timestamp: DateTime(2026, 12, 1, 10).add(Duration(milliseconds: ms)),
    location: const GeoPoint(21.4858, 39.1925),
    speedKmh: speedKmh,
    accelerometer: Vector3(ax, ay, az),
    gyroscope: const Vector3(0, 0, 0),
    gpsAvailable: gps,
  );
}

/// A reading already in the vehicle frame with [longG] of horizontal force.
SensorReading vehicleReading(double speedKmh, double longG, int ms) =>
    SensorCollector().reorientAxes(
        reading(speedKmh: speedKmh, ax: longG * g, az: g, ms: ms));

void main() {
  final user = User(
    userId: 'test-user',
    fullName: 'Test Driver',
    mobileNumber: '+966500000000',
    privacyConsentAt: DateTime(2026, 12, 1),
  );

  group('PB-01 Registration input validation', () {
    test('UT-01 empty mobile number is rejected and no OTP is requested',
        () async {
      expect(
        AuthService.validateRegistration(
            fullName: 'Test Driver', mobile: '', password: 'Passw0rd!'),
        'Mobile number is required.',
      );
      // register() stops before Firebase is touched: Firebase is not set up in
      // unit tests, so reaching verifyPhoneNumber would throw a different error.
      await expectLater(
        AuthService().register(
          fullName: 'Test Driver',
          mobile: '',
          password: 'Passw0rd!',
          privacyAccepted: true,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('UT-02 mobile number in the wrong format is rejected', () {
      for (final bad in ['12345', '0412345678', '+96650123', '05ABCDEFGH']) {
        expect(
          AuthService.validateRegistration(
              fullName: 'Test Driver', mobile: bad, password: 'Passw0rd!'),
          isNotNull,
          reason: bad,
        );
      }
      expect(
        AuthService.validateRegistration(
            fullName: 'Test Driver',
            mobile: '0501234567',
            password: 'Passw0rd!'),
        isNull,
      );
      expect(AuthService.normalizeMobile('0501234567'), '+966501234567');
    });
  });

  group('PB-02 Trip recording', () {
    test('UT-03 speed rising above driving speed starts a new trip', () async {
      final collector = FakeSensorCollector();
      final manager = TripManager(
        sensorCollector: collector,
        syncService: FakeSyncService(),
        permissionCheck: () async => true,
      );

      expect(await manager.onSpeedSample(8.0, user), isNull,
          reason: 'below 15 km/h no trip starts');
      final trip = await manager.onSpeedSample(18.0, user);

      expect(trip, isNotNull);
      expect(trip!.startMode, StartMode.automatic);
      expect(trip.status, TripStatus.active);
      expect(collector.started, isTrue);
    });

    test('UT-04 a rotated phone gives the same vehicle-frame values', () {
      final collector = SensorCollector();
      // Same 3 m/s2 forward push, phone flat vs. phone on its side.
      final flat = collector.reorientAxes(reading(speedKmh: 50, ax: 3, az: g));
      final rotated =
          collector.reorientAxes(reading(speedKmh: 50, ax: g, az: 3));

      expect(flat.accelerometer.x, closeTo(3.0, 0.01));
      expect(rotated.accelerometer.x, closeTo(flat.accelerometer.x, 0.001));
      expect(rotated.accelerometer.z, closeTo(flat.accelerometer.z, 0.001));
      expect(flat.accelerometer.y, 0.0);
    });
  });

  group('PB-03 Rule-based detection', () {
    const engine = RuleEngine();

    test('UT-05 speed above the limit plus margin gives one speeding event',
        () {
      final events = engine.evaluate([reading(speedKmh: 135)]);
      expect(events.length, 1);
      expect(events.single.type, EventType.speeding);
    });

    test('UT-06 deceleration just above the threshold is harsh braking', () {
      final events = engine.evaluate([
        vehicleReading(60, 0.0, 0),
        vehicleReading(52, 0.47, 500), // slowing down at 0.47 G
      ]);
      expect(events.length, 1);
      expect(events.single.type, EventType.harshBraking);
    });

    test('UT-07 acceleration just above the threshold is aggressive', () {
      final events = engine.evaluate([
        vehicleReading(30, 0.0, 0),
        vehicleReading(38, 0.42, 500), // speeding up at 0.42 G
      ]);
      expect(events.length, 1);
      expect(events.single.type, EventType.aggressiveAcceleration);
    });

    test('UT-08 normal driving values give no event and no alert', () {
      final events = engine.evaluate([
        vehicleReading(60, 0.0, 0),
        vehicleReading(61, 0.10, 500),
        vehicleReading(59, 0.15, 1000),
        vehicleReading(118, 0.05, 1500), // under 120 + 10 km/h
      ]);
      expect(events, isEmpty);
    });
  });
}
