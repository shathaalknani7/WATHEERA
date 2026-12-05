import 'dart:math' as math;

// Enumerations matching Section 5.1 (Table 5.1)
enum StartMode { automatic, manual }

enum TripStatus { active, ended }

enum SyncStatus { pending, synced }

enum EventType { speeding, harshBraking, aggressiveAcceleration }

enum Severity { low, medium, high }

enum BehaviorClass { normal, moderate, highRisk }

enum AlertMode { soundAndScreen, vibrateAndScreen }

enum Language { arabic, english }

class GeoPoint {
  final double latitude;
  final double longitude;

  const GeoPoint(this.latitude, this.longitude);

  Map<String, dynamic> toMap() => {
        'latitude': latitude,
        'longitude': longitude,
      };
}

class Vector3 {
  final double x;
  final double y;
  final double z;

  const Vector3(this.x, this.y, this.z);

  double get magnitude => math.sqrt(x * x + y * y + z * z);
}

class User {
  final String userId;
  final String fullName;
  final String mobileNumber;
  Language language;
  int confirmationPeriodSec;
  bool soundAlertsOn;
  DateTime? privacyConsentAt;
  final DateTime createdAt;

  User({
    required this.userId,
    required this.fullName,
    required this.mobileNumber,
    this.language = Language.arabic,
    this.confirmationPeriodSec = 60,
    this.soundAlertsOn = true,
    this.privacyConsentAt,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  void setLanguage(Language lang) {
    language = lang;
  }

  void setConfirmationPeriod(int seconds) {
    confirmationPeriodSec = seconds;
  }

  void setSoundAlerts(bool on) {
    soundAlertsOn = on;
  }
}

class SensorReading {
  final DateTime timestamp;
  final GeoPoint? location;
  final double speedKmh;
  final Vector3 accelerometer;
  final Vector3 gyroscope;
  final bool gpsAvailable;

  const SensorReading({
    required this.timestamp,
    this.location,
    required this.speedKmh,
    required this.accelerometer,
    required this.gyroscope,
    this.gpsAvailable = true,
  });

  double gForce() => accelerometer.magnitude / 9.80665;
}

class DrivingEvent {
  final String eventId;
  final EventType type;
  final Severity severity;
  final DateTime timestamp;
  final GeoPoint? location;
  final double speedKmh;

  const DrivingEvent({
    required this.eventId,
    required this.type,
    required this.severity,
    required this.timestamp,
    this.location,
    required this.speedKmh,
  });

  /// Prevents alert fatigue when the same risky event recurs within 10 seconds (UC-04 A1).
  bool isRepeatOf(DrivingEvent e) {
    return type == e.type &&
        timestamp.difference(e.timestamp).abs().inSeconds < 10;
  }
}

class Alert {
  final String alertId;
  final DateTime issuedAt;
  final String message;
  final AlertMode mode;

  const Alert({
    required this.alertId,
    required this.issuedAt,
    required this.message,
    required this.mode,
  });
}

class TripScore {
  final int score;
  final BehaviorClass behaviorClass;
  final int speedingCount;
  final int harshBrakingCount;
  final int aggressiveAccelCount;

  const TripScore({
    required this.score,
    required this.behaviorClass,
    required this.speedingCount,
    required this.harshBrakingCount,
    required this.aggressiveAccelCount,
  });

  static TripScore calculate(Trip trip, BehaviorClass b) {
    int speeding = 0;
    int braking = 0;
    int accel = 0;

    for (final event in trip.events) {
      if (event.type == EventType.speeding) speeding++;
      if (event.type == EventType.harshBraking) braking++;
      if (event.type == EventType.aggressiveAcceleration) accel++;
    }

    final int penalty = (speeding * 5) + (braking * 7) + (accel * 6);
    final int computedScore = (100 - penalty).clamp(0, 100);

    return TripScore(
      score: computedScore,
      behaviorClass: b,
      speedingCount: speeding,
      harshBrakingCount: braking,
      aggressiveAccelCount: accel,
    );
  }
}

class Trip {
  final String tripId;
  final String userId;
  final StartMode startMode;
  TripStatus status;
  DateTime startTime;
  DateTime? endTime;
  double distanceKm;
  int durationMin;
  final List<GeoPoint> route;
  GeoPoint? currentLocation;
  bool hasGpsGap;
  SyncStatus syncStatus;
  final List<SensorReading> readings;
  final List<DrivingEvent> events;

  Trip({
    required this.tripId,
    required this.userId,
    required this.startMode,
    this.status = TripStatus.active,
    DateTime? startTime,
    this.endTime,
    this.distanceKm = 0.0,
    this.durationMin = 0,
    List<GeoPoint>? route,
    this.currentLocation,
    this.hasGpsGap = false,
    this.syncStatus = SyncStatus.pending,
    List<SensorReading>? readings,
    List<DrivingEvent>? events,
  })  : startTime = startTime ?? DateTime.now(),
        route = route ?? [],
        readings = readings ?? [],
        events = events ?? [];

  void start() {
    status = TripStatus.active;
    startTime = DateTime.now();
  }

  void addReading(SensorReading r) {
    readings.add(r);
    if (!r.gpsAvailable) {
      hasGpsGap = true;
    } else if (r.location != null) {
      updateLocation(r.location!);
    }
  }

  void addEvent(DrivingEvent e) {
    events.add(e);
  }

  void updateLocation(GeoPoint p) {
    currentLocation = p;
    route.add(p);
  }

  void end() {
    status = TripStatus.ended;
    endTime = DateTime.now();
    durationMin = endTime!.difference(startTime).inMinutes;
  }

  TripScore calculateScore(BehaviorClass b) {
    return TripScore.calculate(this, b);
  }
}