import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/trip_format.dart';
import '../trip_summary_screen.dart';

/// Home tab: overall score and the recent trips.
class DashboardTab extends StatelessWidget {
  final List<Map<String, dynamic>> trips;
  final int? score;
  final VoidCallback onReport;
  final Future<void> Function() onRefresh;

  const DashboardTab({
    super.key,
    required this.trips,
    required this.score,
    required this.onReport,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    final user = app.currentUser;
    final name = user?.fullName.split(' ').first ?? '';
    final recent = trips.take(6).toList();
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColors.primary,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 170),
        children: [
          _Header(name: name, score: score),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(app.t('myTrips'),
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w700)),
                ),
                TextButton(onPressed: onReport, child: Text(app.t('report'))),
              ],
            ),
          ),
          if (recent.isEmpty) const _EmptyTrips(),
          for (int i = 0; i < recent.length; i++)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
              child: FadeSlideIn(
                delay: Duration(milliseconds: 120 * i),
                child: TripCard(
                  trip: TripView(recent[i]),
                  previous: i + 1 < trips.length ? TripView(trips[i + 1]) : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String name;
  final int? score;
  const _Header({required this.name, required this.score});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    final hour = DateTime.now().hour;
    final greeting =
        hour < 12 ? app.t('goodMorning') : app.t('goodEvening');
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(greeting,
                        style: const TextStyle(
                            fontSize: 14, color: AppColors.mint)),
                    Text(name.isEmpty ? app.t('appName') : name,
                        style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(app.t('scoreHint'),
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.mint)),
                    if (score != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.forScore(score!)
                              .withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(scoreLabel(score!),
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color.lerp(AppColors.forScore(score!),
                                    Colors.white, 0.35))),
                      ),
                    ],
                  ],
                ),
              ),
              ScoreRing(
                score: score,
                size: 108,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(score == null ? '--' : '$score',
                        style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            height: 1,
                            color: Colors.white)),
                    Text(app.t('score'),
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.mint)),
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

/// One trip: name, time, score ring, black stats strip and alerts line.
class TripCard extends StatelessWidget {
  final TripView trip;
  final TripView? previous;
  const TripCard({super.key, required this.trip, this.previous});

  String _comparison() {
    final app = AppState.instance;
    final p = previous;
    if (p == null) return '';
    final diff = trip.score - p.score;
    if (diff == 0) return ' · ${app.t('sameAsLast')}';
    return diff > 0
        ? ' · ${app.t('betterThanLast')} ${diff.abs()}'
        : ' · ${app.t('worseThanLast')} ${diff.abs()}';
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    final color = AppColors.forScore(trip.score);
    return AppCard(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) =>
              TripDetailScreen(trip: trip, previous: previous))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trip.title,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    Text(trip.when,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.muted)),
                  ],
                ),
              ),
              ScoreRing(
                score: trip.score,
                size: 48,
                stroke: 5,
                trackColor: color.withValues(alpha: 0.15),
                center: Text('${trip.score}',
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          StatsStrip(items: [
            ('${trip.distanceKm.toStringAsFixed(1)} ${app.t('km')}',
                app.t('distance'), null),
            ('${trip.durationMin} ${app.t('min')}', app.t('duration'), null),
            (
              '${trip.maxSpeed}',
              app.t('maxSpeed'),
              trip.maxSpeed > 120 ? AppColors.dangerSoft : null
            ),
          ]),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: trip.alerts == 0 ? AppColors.success : AppColors.danger,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  trip.alerts == 0
                      ? app.t('noAlerts')
                      : '${trip.alerts} ${app.t('alertsCount')}${_comparison()}',
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyTrips extends StatelessWidget {
  const _EmptyTrips();

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        child: Column(
          children: [
            Transform.rotate(
              angle: -0.3,
              child: CustomPaint(
                  size: const Size(42, 77), painter: CarPainter()),
            ),
            const SizedBox(height: 14),
            Text(app.t('noScore'),
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(app.t('noTripsHint'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}
