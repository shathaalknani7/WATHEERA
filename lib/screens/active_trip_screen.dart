import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models/watheera_models.dart';
import '../services/rule_engine.dart';
import '../widgets/common.dart';
import 'trip_summary_screen.dart';

/// Driving mode: the car on the road, speed, time, alerts and the alert
/// banner (UC-03, UC-04, PB-02 to PB-04).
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
    final mmss = '${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
    return d.inHours > 0 ? '${d.inHours}:$mmss' : mmss;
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

  int _count(Trip? trip, EventType type) =>
      trip?.events.where((e) => e.type == type).length ?? 0;

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    final trip = _trip;
    const limit = RuleEngine.defaultSpeedingLimitKmh;
    return LangBuilder(builder: (context) {
      final speed = _last?.speedKmh ?? 0;
      final gps = _last?.gpsAvailable ?? true;
      final over = speed > limit;
      return PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: AppColors.ink,
          body: LayoutBuilder(
            builder: (context, box) {
              final roadH = box.maxHeight * 0.42;
              return Stack(
                fit: StackFit.expand,
                children: [
                  // The car on the road; lanes move faster as you drive.
                  // Every child is Positioned so the Stack fills the screen
                  // (a plain child would set its height and squash the panel).
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: roadH + 30,
                    child: RoadScene(
                      height: roadH + 30,
                      perspective: true,
                      speed: 0.6 + (speed / 60).clamp(0, 2).toDouble(),
                      headlights: false,
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                      child: Row(
                        children: [
                          const _BlinkDot(),
                          const SizedBox(width: 8),
                          Text(app.t('recording'),
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFCFE2DC))),
                          const Spacer(),
                          Text(trip == null ? '--:--' : _elapsed(trip),
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                          const SizedBox(width: 10),
                          const LanguageButton(onDark: true),
                        ],
                      ),
                    ),
                  ),
                  ),
                  Positioned(
                    top: roadH,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      decoration: const BoxDecoration(
                        color: AppColors.inkSoft,
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(32)),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Alert banner (FR-04): large, high contrast.
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (child, a) => SizeTransition(
                                sizeFactor: a,
                                child: FadeTransition(opacity: a, child: child),
                              ),
                              child: _alert == null
                                  ? const SizedBox(key: ValueKey('none'))
                                  : _AlertBanner(
                                      key: ValueKey(_alert!.alertId),
                                      icon: _alertIcon(_alertType),
                                      message: _alert!.message,
                                      note: app.t('offlineAlert'),
                                    ),
                            ),
                            if (!gps)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    const Icon(Icons.gps_off,
                                        color: AppColors.warning, size: 18),
                                    const SizedBox(width: 6),
                                    Text(app.t('gpsLost'),
                                        style: const TextStyle(
                                            color: AppColors.warning)),
                                  ],
                                ),
                              ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: TweenAnimationBuilder<double>(
                                    tween: Tween(end: speed),
                                    duration:
                                        const Duration(milliseconds: 500),
                                    builder: (context, v, _) => Text.rich(
                                      TextSpan(children: [
                                        TextSpan(
                                          text: v.toStringAsFixed(0),
                                          style: TextStyle(
                                              fontSize: 76,
                                              fontWeight: FontWeight.w700,
                                              height: 1,
                                              color: over
                                                  ? AppColors.dangerSoft
                                                  : Colors.white),
                                        ),
                                        TextSpan(
                                          text: ' ${app.t('kmh')}',
                                          style: const TextStyle(
                                              fontSize: 16,
                                              color: AppColors.mint),
                                        ),
                                      ]),
                                    ),
                                  ),
                                ),
                                _LimitSign(
                                    limit: limit.round(), warning: over),
                              ],
                            ),
                            const SizedBox(height: 16),
                            StatsStrip(items: [
                              (
                                '${(trip?.distanceKm ?? 0).toStringAsFixed(1)} ${app.t('km')}',
                                app.t('distance'),
                                null
                              ),
                              (
                                '${_count(trip, EventType.speeding)}',
                                app.t('speeding'),
                                _count(trip, EventType.speeding) > 0
                                    ? AppColors.dangerSoft
                                    : null
                              ),
                              (
                                '${_count(trip, EventType.harshBraking)} / ${_count(trip, EventType.aggressiveAcceleration)}',
                                app.t('brakeAccel'),
                                null
                              ),
                            ]),
                            const Spacer(),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.ink,
                              ),
                              onPressed: _ending ? null : _end,
                              icon: const Icon(Icons.stop_rounded,
                                  color: AppColors.alert),
                              label: Text(app.t('endTrip')),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );
    });
  }
}

class _AlertBanner extends StatefulWidget {
  final IconData icon;
  final String message;
  final String note;
  const _AlertBanner(
      {super.key,
      required this.icon,
      required this.message,
      required this.note});

  @override
  State<_AlertBanner> createState() => _AlertBannerState();
}

class _AlertBannerState extends State<_AlertBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.danger.withValues(alpha: 0.6 * (1 - _c.value)),
                spreadRadius: 10 * _c.value,
              ),
            ],
          ),
          child: child,
        ),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.alert,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0x2EFFFFFF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(widget.icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.message,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700)),
                    Text(widget.note,
                        style: const TextStyle(
                            color: Color(0xFFFFE1DE), fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LimitSign extends StatelessWidget {
  final int limit;
  final bool warning;
  const _LimitSign({required this.limit, required this.warning});

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: warning ? 1.12 : 1,
      duration: const Duration(milliseconds: 300),
      child: Container(
        width: 72,
        height: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.danger, width: 7),
        ),
        child: Text('$limit',
            style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.ink)),
      ),
    );
  }
}

class _BlinkDot extends StatefulWidget {
  const _BlinkDot();

  @override
  State<_BlinkDot> createState() => _BlinkDotState();
}

class _BlinkDotState extends State<_BlinkDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.3, end: 1).animate(_c),
      child: Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
            color: AppColors.successBright, shape: BoxShape.circle),
      ),
    );
  }
}
