import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/watheera_models.dart';

/// Keeps trips on the phone and uploads them when the connection returns
/// (NFR-10, PB-02).
class SyncService {
  Database? _db;

  Future<Database> _open() async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), 'watheera.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, _) => db.execute(
        'CREATE TABLE trips (trip_id TEXT PRIMARY KEY, user_id TEXT, '
        'data TEXT, sync_status TEXT, start_time TEXT)',
      ),
    );
    return _db!;
  }

  /// Saves the trip locally and marks it as waiting to be uploaded.
  Future<void> enqueue(Trip trip) async {
    trip.syncStatus = SyncStatus.pending;
    final db = await _open();
    await db.insert(
      'trips',
      {
        'trip_id': trip.tripId,
        'user_id': trip.userId,
        'data': jsonEncode(tripToMap(trip)),
        'sync_status': SyncStatus.pending.name,
        'start_time': trip.startTime.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Uploads every pending trip when the phone is online.
  /// Returns the number of trips uploaded.
  Future<int> syncPending() async {
    if (!await isOnline()) return 0;
    final db = await _open();
    final rows = await db.query('trips',
        where: 'sync_status = ?', whereArgs: [SyncStatus.pending.name]);
    int uploaded = 0;
    for (final row in rows) {
      try {
        final data = jsonDecode(row['data'] as String) as Map<String, dynamic>;
        await FirebaseFirestore.instance
            .collection('users')
            .doc(row['user_id'] as String)
            .collection('trips')
            .doc(row['trip_id'] as String)
            .set(data);
        await db.update('trips', {'sync_status': SyncStatus.synced.name},
            where: 'trip_id = ?', whereArgs: [row['trip_id']]);
        uploaded++;
      } catch (_) {
        // Stays pending and is retried on the next sync.
      }
    }
    return uploaded;
  }

  Future<bool> isOnline() async {
    final results = await Connectivity().checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  /// Trip summaries saved on this phone for [userId], newest first.
  Future<List<Map<String, dynamic>>> localTrips(String userId) async {
    final db = await _open();
    final rows = await db.query('trips',
        where: 'user_id = ?', whereArgs: [userId], orderBy: 'start_time DESC');
    return rows
        .map((r) => {
              ...jsonDecode(r['data'] as String) as Map<String, dynamic>,
              'sync_status': r['sync_status'],
            })
        .toList();
  }

  static int _routeStep(Trip trip) {
    final step = (trip.route.length / 500).ceil();
    return step < 1 ? 1 : step;
  }

  /// The summary that is stored and uploaded. Raw sensor readings stay on
  /// the phone (NFR-05).
  static Map<String, dynamic> tripToMap(Trip trip) {
    final score = trip.calculateScore(BehaviorClass.normal);
    // Speed figures for the trip details screen (chart, top and average).
    final speeds = [
      for (final r in trip.readings)
        if (r.gpsAvailable) r.speedKmh,
    ];
    double maxSpeed = 0;
    double movingSum = 0;
    int moving = 0;
    for (final v in speeds) {
      if (v > maxSpeed) maxSpeed = v;
      if (v > 3) {
        movingSum += v;
        moving++;
      }
    }
    final sampleStep = (speeds.length / 60).ceil();
    return {
      'trip_id': trip.tripId,
      'user_id': trip.userId,
      'start_mode': trip.startMode.name,
      'status': trip.status.name,
      'start_time': trip.startTime.toIso8601String(),
      'end_time': trip.endTime?.toIso8601String(),
      'distance_km': double.parse(trip.distanceKm.toStringAsFixed(2)),
      'duration_min': trip.durationMin,
      'has_gps_gap': trip.hasGpsGap,
      'score': score.score,
      'speeding_count': score.speedingCount,
      'harsh_braking_count': score.harshBrakingCount,
      'aggressive_accel_count': score.aggressiveAccelCount,
      'max_speed_kmh': maxSpeed.round(),
      'avg_speed_kmh': moving == 0 ? 0 : (movingSum / moving).round(),
      // About 60 points for the speed chart.
      'speed_samples': [
        for (int i = 0;
            i < speeds.length;
            i += sampleStep < 1 ? 1 : sampleStep)
          speeds[i].round(),
      ],
      // Where each risky event happened, for the dots on the route.
      'event_points': [
        for (final e in trip.events)
          if (e.location != null)
            {
              'type': e.type.name,
              'latitude': e.location!.latitude,
              'longitude': e.location!.longitude,
            },
      ],
      // At most ~500 points, to stay well under the Firestore document limit.
      'route': [
        for (int i = 0; i < trip.route.length; i += _routeStep(trip))
          trip.route[i].toMap(),
      ],
    };
  }
}
