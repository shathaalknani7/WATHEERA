import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models/watheera_models.dart';
import '../widgets/common.dart';
import 'trip_summary_screen.dart';

/// The trip in progress: speed, time, alerts and the alert overlay
/// (UC-03, UC-04, PB-02 to PB-04).
class ActiveTripScreen extends StatefulWidget {
  const ActiveTripScreen({super.key});

  @override
  State<ActiveTripScreen> createState() => _ActiveTripScreenState();
}

class _ActiveTripScreenState extends State<ActiveTripScreen> {
  Timer? _clock;
  Timer? _hideAlert;
  Alert? _alert;
  EventType? _alertType;
  SensorReading? _last;
  bool _ending = false;

  Trip? get _trip => AppState.instance.trips.activeTrip;

  @override
  void initState() {
    super.initState();
    AppState.instance.trips.sensorCollector.onReading = _onReading;
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    AppState.instance.trips.sensorCollector.onReading = null;
    _clock?.cancel();
    _hideAlert?.cancel();
    super.dispose();
  }

  Future<void> _onReading(SensorReading reading) async {
    final app = AppState.instance;
    final trip = _trip;
    final user = app.currentUser;
    if (trip == null || user == null) return;
    _last = reading;

    // Rules on the newest reading and the one before it (FR-03).
    final window = app.trips.sensorCollector.getWindow();
    final recent =
        window.length > 2 ? window.sublist(window.length - 2) : window;
    final events = app.ruleEngine
        .evaluate(recent)
        .where((e) => e.timestamp == reading.timestamp);

    for (final e in events) {
      final repeated = trip.events.any((old) => e.isRepeatOf(old));
      if (repeated) continue;
      trip.addEvent(e);
      final alert = await app.alerts.issueAlert(e, user);
      if (alert != null && mounted) {
        setState(() {
          _alert = alert;
          _alertType = e.type;
        });
        _hideAlert?.cancel();
        _hideAlert = Timer(const Duration(seconds: 4), () {
          if (mounted) setState(() => _alert = null);
        });
      }
    }

    // Automatic end after the car has stopped for a while.
    await app.trips.onSpeedSample(reading.speedKmh, user);
    if (trip.status == TripStatus.ended) _openSummary(trip);
  }

  Future<void> _end() async {
    final trip = _trip;
    if (trip == null || _ending) return;
    setState(() => _ending = true);
    await AppState.instance.trips.endTrip(trip);
    _openSummary(trip);
  }

  void _openSummary(Trip trip) {
    if (!mounted) return;
    AppState.instance.alerts.reset();
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => TripSummaryScreen(trip: trip)));
  }

  String _elapsed(Trip trip) {
    final d = DateTime.now().difference(trip.startTime);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  IconData _alertIcon(EventType? t) {
    switch (t) {
      case EventType.speeding:
        return Icons.speed;
      case EventType.harshBraking:
        return Icons.warning_amber_rounded;
      default:
        return Icons.trending_up;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    final trip = _trip;
    return LangBuilder(builder: (context) {
      final speed = _last?.speedKmh ?? 0;
      final gps = _last?.gpsAvailable ?? true;
      return PopScope(
        canPop: false,
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Row(children: [
              const Icon(Icons.fiber_manual_record,
                  color: AppColors.alert, size: 14),
              const SizedBox(width: 8),
              Text(app.t('activeTrip')),
            ]),
            actions: const [LanguageButton()],
          ),
          body: Stack(
            children: [
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 10),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(speed.toStringAsFixed(0),
                              style: const TextStyle(
                                  fontSize: 64,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.dark)),
                          Text(app.t('kmh'),
                              style: TextStyle(
                                  fontSize: 18, color: Colors.grey.shade700)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!gps)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.gps_off, color: AppColors.warning),
                        const SizedBox(width: 6),
                        Text(app.t('gpsLost'),
                            style: const TextStyle(color: AppColors.warning)),
                      ],
                    ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      StatTile(
                          icon: Icons.timer_outlined,
                          value: trip == null ? '--' : _elapsed(trip),
                          label: app.t('elapsed')),
                      const SizedBox(width: 12),
                      StatTile(
                          icon: Icons.route,
                          value: (trip?.distanceKm ?? 0).toStringAsFixed(1),
                          label: app.t('km')),
                      const SizedBox(width: 12),
                      StatTile(
                          icon: Icons.notifications_active_outlined,
                          value: '${trip?.events.length ?? 0}',
                          label: app.t('events'),
                          color: AppColors.alert),
                    ],
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.alert),
                    onPressed: _ending ? null : _end,
                    icon: const Icon(Icons.stop_rounded),
                    label: Text(app.t('endTrip')),
                  ),
                ],
              ),
              // Alert overlay (FR-04): large, high contrast, readable at a glance.
              if (_alert != null)
                Positioned(
                  top: 12,
                  left: 16,
                  right: 16,
                  child: Material(
                    elevation: 8,
                    color: AppColors.alert,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Icon(_alertIcon(_alertType),
                              color: Colors.white, size: 44),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(_alert!.message,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }
}
