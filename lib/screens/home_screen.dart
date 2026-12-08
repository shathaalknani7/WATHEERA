import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models/watheera_models.dart';
import '../widgets/common.dart';
import 'active_trip_screen.dart';
import 'login_screen.dart';
import 'tabs/dashboard_tab.dart';
import 'tabs/profile_tab.dart';
import 'tabs/report_tab.dart';

/// The signed-in app: Home, Reports and Profile tabs, Start Trip and the
/// automatic start (UC-03, UC-05).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  StreamSubscription<Position>? _speedWatch;
  List<Map<String, dynamic>> _trips = [];
  bool _opening = false;
  int _tab = 0;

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
      if (mounted) setState(() => _trips = trips);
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
      if (user == null || _opening || !app.autoStartOn) return;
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
    _goToLogin();
  }

  void _goToLogin() {
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  int? _overallScore() {
    final session = AppState.instance.trips.getOverallScore();
    if (session != null) return session;
    if (_trips.isEmpty) return null;
    final scores =
        _trips.take(10).map((t) => (t['score'] as num).toInt()).toList();
    return (scores.reduce((a, b) => a + b) / scores.length).round();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return LangBuilder(builder: (context) {
      final score = _overallScore();
      final tabs = [
        DashboardTab(
          trips: _trips,
          score: score,
          onReport: () => setState(() => _tab = 1),
          onRefresh: _loadTrips,
        ),
        ReportTab(trips: _trips),
        ProfileTab(
          score: score,
          trips: _trips,
          onLogout: _logout,
          onDeleted: _goToLogin,
          onSynced: _loadTrips,
        ),
      ];
      return Scaffold(
        extendBody: true,
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: KeyedSubtree(key: ValueKey(_tab), child: tabs[_tab]),
        ),
        floatingActionButton: _tab == 0
            ? Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: _StartTripButton(
                    label: app.t('startTrip'), onPressed: _startManually),
              )
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
        bottomNavigationBar: _BottomNav(
          index: _tab,
          onTap: (i) => setState(() => _tab = i),
          labels: [app.t('navHome'), app.t('navReports'), app.t('navProfile')],
        ),
      );
    });
  }
}

/// Gold "Start trip" button with a soft pulse around it.
class _StartTripButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  const _StartTripButton({required this.label, required this.onPressed});

  @override
  State<_StartTripButton> createState() => _StartTripButtonState();
}

class _StartTripButtonState extends State<_StartTripButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1800))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: 0.5 * (1 - _c.value)),
              spreadRadius: 16 * _c.value,
            ),
          ],
        ),
        child: child,
      ),
      child: Material(
        color: AppColors.gold,
        borderRadius: BorderRadius.circular(32),
        child: InkWell(
          borderRadius: BorderRadius.circular(32),
          onTap: widget.onPressed,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 22, 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                      color: AppColors.ink, shape: BoxShape.circle),
                  child: const Icon(Icons.play_arrow_rounded,
                      color: Colors.white, size: 26),
                ),
                const SizedBox(width: 10),
                Text(widget.label,
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final List<String> labels;
  const _BottomNav(
      {required this.index, required this.onTap, required this.labels});

  static const _icons = [
    Icons.grid_view_rounded,
    Icons.bar_chart_rounded,
    Icons.person_outline_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
              color: Color(0x0F0B1412), blurRadius: 24, offset: Offset(0, -8)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 70,
          child: Row(
            children: [
              for (int i = 0; i < 3; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    borderRadius: BorderRadius.circular(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: i == index ? 36 : 0,
                          height: 3,
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: AppColors.ink,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        Icon(_icons[i],
                            color: i == index ? AppColors.ink : AppColors.muted),
                        const SizedBox(height: 2),
                        Text(labels[i],
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: i == index
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: i == index
                                    ? AppColors.ink
                                    : AppColors.muted)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
