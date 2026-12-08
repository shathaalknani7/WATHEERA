import '../app_state.dart';

/// Reads the saved trip summaries (SyncService.tripToMap) for the screens.
class TripView {
  final Map<String, dynamic> data;
  const TripView(this.data);

  DateTime get start => DateTime.parse(data['start_time'] as String).toLocal();
  DateTime? get end {
    final e = data['end_time'];
    return e == null ? null : DateTime.parse(e as String).toLocal();
  }

  int get score => (data['score'] as num?)?.toInt() ?? 0;
  double get distanceKm => (data['distance_km'] as num?)?.toDouble() ?? 0;
  int get durationMin => (data['duration_min'] as num?)?.toInt() ?? 0;
  int get maxSpeed => (data['max_speed_kmh'] as num?)?.toInt() ?? 0;
  int get avgSpeed => (data['avg_speed_kmh'] as num?)?.toInt() ?? 0;
  int get speeding => (data['speeding_count'] as num?)?.toInt() ?? 0;
  int get braking => (data['harsh_braking_count'] as num?)?.toInt() ?? 0;
  int get accel => (data['aggressive_accel_count'] as num?)?.toInt() ?? 0;
  int get alerts => speeding + braking + accel;
  bool get synced => data['sync_status'] == 'synced';

  List<double> get speedSamples => [
        for (final v in (data['speed_samples'] as List? ?? const []))
          (v as num).toDouble(),
      ];

  /// Route points as (latitude, longitude).
  List<(double, double)> get route => [
        for (final p in (data['route'] as List? ?? const []))
          (
            ((p as Map)['latitude'] as num).toDouble(),
            (p['longitude'] as num).toDouble()
          ),
      ];

  /// Event dots as (type, latitude, longitude).
  List<(String, double, double)> get eventPoints => [
        for (final p in (data['event_points'] as List? ?? const []))
          (
            (p as Map)['type'] as String,
            (p['latitude'] as num).toDouble(),
            (p['longitude'] as num).toDouble()
          ),
      ];

  /// "Morning trip", "Evening trip"...
  String get title {
    final app = AppState.instance;
    final h = start.hour;
    if (h >= 5 && h < 12) return app.t('morningTrip');
    if (h >= 12 && h < 17) return app.t('afternoonTrip');
    if (h >= 17 && h < 22) return app.t('eveningTrip');
    return app.t('nightTrip');
  }

  /// "Today · 8:15 → 8:39".
  String get when {
    final app = AppState.instance;
    final now = DateTime.now();
    final d = DateTime(start.year, start.month, start.day);
    final today = DateTime(now.year, now.month, now.day);
    final String day;
    if (d == today) {
      day = app.t('today');
    } else if (d == today.subtract(const Duration(days: 1))) {
      day = app.t('yesterday');
    } else {
      day = '${start.day}/${start.month}';
    }
    final e = end;
    return e == null
        ? '$day · ${clock(start)}'
        : '$day · ${clock(start)} ${app.isArabic ? '←' : '→'} ${clock(e)}';
  }
}

/// 8:05 ص / 8:05 PM
String clock(DateTime t) {
  final app = AppState.instance;
  final h12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final mm = t.minute.toString().padLeft(2, '0');
  final pm = t.hour >= 12;
  final suffix = app.isArabic ? (pm ? 'م' : 'ص') : (pm ? 'PM' : 'AM');
  return '$h12:$mm $suffix';
}

/// Score label: excellent, good or needs attention.
String scoreLabel(int score) {
  final app = AppState.instance;
  if (score >= 80) return app.t('excellent');
  if (score >= 50) return app.t('good');
  return app.t('needsCare');
}
