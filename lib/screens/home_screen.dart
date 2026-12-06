import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models/watheera_models.dart';
import '../widgets/common.dart';
import 'active_trip_screen.dart';
import 'login_screen.dart';

/// Home with Start Trip, automatic start and recent trips (UC-03, UC-05).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  StreamSubscription<Position>? _speedWatch;
  List<Map<String, dynamic>> _recent = [];
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    _loadTrips();
    _watchSpeed();
  }

  @override
  void dispose() {
    _speedWatch?.cancel();
    super.dispose();
  }

  Future<void> _loadTrips() async {
    final user = AppState.instance.currentUser;
    if (user == null) return;
    try {
      final trips = await AppState.instance.sync.localTrips(user.userId);
      if (mounted) setState(() => _recent = trips.take(5).toList());
    } catch (_) {}
  }

  /// Automatic start: a trip begins when the phone moves at driving speed.
  Future<void> _watchSpeed() async {
    final permission = await Geolocator.checkPermission();
    if (permission != LocationPermission.always &&
        permission != LocationPermission.whileInUse) {
      return;
    }
    _speedWatch = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high, distanceFilter: 5),
    ).listen((p) async {
      final app = AppState.instance;
      final user = app.currentUser;
      if (user == null || _opening) return;
      final trip = await app.trips.onSpeedSample(p.speed * 3.6, user);
      if (trip != null) _openTrip();
    }, onError: (_) {});
  }

  Future<void> _startManually() async {
    final app = AppState.instance;
    final user = app.currentUser;
    if (user == null) return;
    try {
      await app.trips.startTrip(user, StartMode.manual);
      _openTrip();
    } catch (e) {
      showMessage(context, '$e', error: true);
    }
  }

  Future<void> _openTrip() async {
    if (_opening || !mounted) return;
    _opening = true;
    await _speedWatch?.cancel();
    _speedWatch = null;
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ActiveTripScreen()));
    _opening = false;
    await _loadTrips();
    _watchSpeed();
    if (mounted) setState(() {});
  }

  Future<void> _logout() async {
    final app = AppState.instance;
    await app.auth.logOut();
    app.currentUser = null;
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  int? _overallScore() {
    final session = AppState.instance.trips.getOverallScore();
    if (session != null) return session;
    if (_recent.isEmpty) return null;
    final scores = _recent.map((t) => (t['score'] as num).toInt()).toList();
    return (scores.reduce((a, b) => a + b) / scores.length).round();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return LangBuilder(builder: (context) {
      final score = _overallScore();
      final name = app.currentUser?.fullName.split(' ').first ?? '';
      return Scaffold(
        appBar: AppBar(
          title: Text(app.t('appName'),
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: AppColors.primary)),
          actions: [
            const LanguageButton(),
            IconButton(
              tooltip: app.t('logout'),
              onPressed: _logout,
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('${app.t('hello')} $name 👋',
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.dark]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(app.t('overallScore'),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 15)),
                        const SizedBox(height: 6),
                        Text(score == null ? app.t('noScore') : '$score / 100',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  const Icon(Icons.speed, color: Colors.white, size: 48),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 64,
              child: ElevatedButton.icon(
                onPressed: _startManually,
                icon: const Icon(Icons.play_arrow_rounded, size: 30),
                label: Text(app.t('startTrip'),
                    style: const TextStyle(fontSize: 20)),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 6),
                Text(app.t('autoStartNote'),
                    style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
            const SizedBox(height: 28),
            Text(app.t('recentTrips'),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (_recent.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(app.t('noScore'),
                    style: TextStyle(color: Colors.grey.shade600)),
              ),
            for (final t in _recent)
              Card(
                color: AppColors.light,
                elevation: 0,
                child: ListTile(
                  leading: const Icon(Icons.route, color: AppColors.primary),
                  title: Text(
                      '${(t['distance_km'] as num).toStringAsFixed(1)} ${app.t('km')} · '
                      '${t['duration_min']} ${app.t('min')}'),
                  subtitle: Text(
                      (t['start_time'] as String).substring(0, 16).replaceAll('T', ' ')),
                  trailing: Text('${t['score']}',
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary)),
                ),
              ),
          ],
        ),
      );
    });
  }
}
