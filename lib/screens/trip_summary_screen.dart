import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models/watheera_models.dart';
import '../services/sync_service.dart';
import '../widgets/common.dart';
import '../widgets/trip_format.dart';

/// UC-05 trip summary, shown right after a trip ends (PB-02).
class TripSummaryScreen extends StatelessWidget {
  final Trip trip;
  const TripSummaryScreen({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final data = {
      ...SyncService.tripToMap(trip),
      'sync_status': trip.syncStatus.name,
    };
    return TripDetailScreen(trip: TripView(data), justEnded: true);
  }
}

/// Trip details: route with event dots, figures, alerts by type and the
/// speed over the trip.
class TripDetailScreen extends StatelessWidget {
  final TripView trip;
  final TripView? previous;
  final bool justEnded;
  const TripDetailScreen(
      {super.key, required this.trip, this.previous, this.justEnded = false});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return LangBuilder(builder: (context) {
      final color = AppColors.forScore(trip.score);
      return Scaffold(
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              decoration: const BoxDecoration(
                color: AppColors.ink,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          if (!justEnded) ...[
                            SquareIconButton(
                              icon: Icons.arrow_back,
                              onDark: true,
                              tooltip: MaterialLocalizations.of(context)
                                  .backButtonTooltip,
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    justEnded
                                        ? app.t('tripSummary')
                                        : trip.title,
                                    style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white)),
                                Text(trip.when,
                                    style: const TextStyle(
                                        fontSize: 13, color: AppColors.mint)),
                              ],
                            ),
                          ),
                          ScoreRing(
                            score: trip.score,
                            size: 58,
                            stroke: 6,
                            center: Text('${trip.score}',
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _RouteCard(trip: trip),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FadeSlideIn(
                    child: StatsStrip(items: [
                      ('${trip.distanceKm.toStringAsFixed(1)} ${app.t('km')}',
                          app.t('distance'), null),
                      ('${trip.durationMin} ${app.t('min')}',
                          app.t('duration'), null),
                      (
                        '${trip.maxSpeed}',
                        app.t('maxSpeed'),
                        trip.maxSpeed > 120 ? AppColors.dangerSoft : null
                      ),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 120),
                    child: _AlertsCard(trip: trip),
                  ),
                  const SizedBox(height: 14),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 240),
                    child: _SpeedCard(trip: trip),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      '${scoreLabel(trip.score)}'
                      '${previous == null ? '' : ' · ${_compare(previous!)}'}',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color.lerp(color, AppColors.ink, 0.45)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                          trip.synced
                              ? Icons.cloud_done_outlined
                              : Icons.cloud_upload_outlined,
                          size: 18,
                          color: trip.synced
                              ? AppColors.success
                              : AppColors.muted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                            trip.synced
                                ? app.t('synced')
                                : app.t('savedOffline'),
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.muted)),
                      ),
                    ],
                  ),
                  if (justEnded) ...[
                    const SizedBox(height: 22),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(app.t('done')),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  String _compare(TripView p) {
    final app = AppState.instance;
    final diff = trip.score - p.score;
    if (diff == 0) return app.t('sameAsLast');
    return diff > 0
        ? '${app.t('betterThanLast')} ${diff.abs()}'
        : '${app.t('worseThanLast')} ${diff.abs()}';
  }
}

/// The GPS route drawn in, with a dot for every risky event.
class _RouteCard extends StatelessWidget {
  final TripView trip;
  const _RouteCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    final route = trip.route;
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: const Color(0xFF13201D),
        borderRadius: BorderRadius.circular(20),
      ),
      child: route.length < 2
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.route, color: AppColors.mint, size: 32),
                  const SizedBox(height: 6),
                  Text(app.t('noRoute'),
                      style: const TextStyle(color: AppColors.mint)),
                ],
              ),
            )
          : Stack(
              children: [
                Positioned.fill(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 2000),
                    curve: Curves.easeInOut,
                    builder: (context, v, _) => CustomPaint(
                        painter: _RoutePainter(route, trip.eventPoints, v)),
                  ),
                ),
                PositionedDirectional(
                  end: 12,
                  bottom: 10,
                  child: Text(app.t('routeHint'),
                      style:
                          const TextStyle(fontSize: 11, color: AppColors.mint)),
                ),
              ],
            ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  final List<(double, double)> route;
  final List<(String, double, double)> events;
  final double progress;
  _RoutePainter(this.route, this.events, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    // Faint grid, like streets.
    final grid = Paint()
      ..color = const Color(0x0DFFFFFF)
      ..strokeWidth = 10;
    for (final f in [0.25, 0.55, 0.8]) {
      canvas.drawLine(Offset(0, size.height * f),
          Offset(size.width, size.height * f), grid);
    }
    for (final f in [0.2, 0.45, 0.72]) {
      canvas.drawLine(Offset(size.width * f, 0),
          Offset(size.width * f, size.height), grid);
    }

    double minLat = route.first.$1, maxLat = route.first.$1;
    double minLng = route.first.$2, maxLng = route.first.$2;
    for (final p in route) {
      minLat = math.min(minLat, p.$1);
      maxLat = math.max(maxLat, p.$1);
      minLng = math.min(minLng, p.$2);
      maxLng = math.max(maxLng, p.$2);
    }
    const pad = 26.0;
    final spanLat = math.max(maxLat - minLat, 1e-6);
    final spanLng = math.max(maxLng - minLng, 1e-6);
    final scale = math.min((size.width - pad * 2) / spanLng,
        (size.height - pad * 2) / spanLat);
    final ox = (size.width - spanLng * scale) / 2;
    final oy = (size.height - spanLat * scale) / 2;
    Offset at(double lat, double lng) =>
        Offset(ox + (lng - minLng) * scale, oy + (maxLat - lat) * scale);

    final path = Path();
    for (int i = 0; i < route.length; i++) {
      final o = at(route[i].$1, route[i].$2);
      if (i == 0) {
        path.moveTo(o.dx, o.dy);
      } else {
        path.lineTo(o.dx, o.dy);
      }
    }
    final line = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final m in path.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * progress), line);
    }

    canvas.drawCircle(at(route.first.$1, route.first.$2), 7,
        Paint()..color = Colors.white);
    if (progress >= 1) {
      canvas.drawCircle(at(route.last.$1, route.last.$2), 7,
          Paint()..color = AppColors.successBright);
    }

    // Event dots pop in once the line has been drawn.
    final pop = ((progress - 0.75) / 0.25).clamp(0.0, 1.0).toDouble();
    if (pop > 0) {
      for (final e in events) {
        final c = e.$1 == EventType.speeding.name
            ? AppColors.danger
            : e.$1 == EventType.harshBraking.name
                ? AppColors.warning
                : AppColors.blue;
        final o = at(e.$2, e.$3);
        canvas.drawCircle(o, 9 * pop, Paint()..color = const Color(0xFF13201D));
        canvas.drawCircle(o, 6.5 * pop, Paint()..color = c);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RoutePainter old) => old.progress != progress;
}

class _AlertsCard extends StatelessWidget {
  final TripView trip;
  const _AlertsCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    final total = trip.alerts;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${app.t('alertsTitle')}: $total',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 12,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 1100),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => Container(
                  color: const Color(0xFFEDF1EF),
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: total == 0 ? 0 : v,
                    child: Row(
                      children: [
                        if (trip.speeding > 0)
                          Expanded(
                              flex: trip.speeding,
                              child: Container(color: AppColors.danger)),
                        if (trip.braking > 0)
                          Expanded(
                              flex: trip.braking,
                              child: Container(color: AppColors.warning)),
                        if (trip.accel > 0)
                          Expanded(
                              flex: trip.accel,
                              child: Container(color: AppColors.blue)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              LegendDot(
                  color: AppColors.danger,
                  label: '${app.t('speeding')} · ${trip.speeding}'),
              LegendDot(
                  color: AppColors.warning,
                  label: '${app.t('harshBraking')} · ${trip.braking}'),
              LegendDot(
                  color: AppColors.blue,
                  label:
                      '${app.t('aggressiveAcceleration')} · ${trip.accel}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpeedCard extends StatelessWidget {
  final TripView trip;
  const _SpeedCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    final samples = trip.speedSamples;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(app.t('speedOverTrip'),
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700)),
              ),
              Text('${app.t('avgSpeed')} ${trip.avgSpeed} ${app.t('kmh')}',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 120,
            child: samples.length < 2
                ? Center(
                    child: Text(app.t('noRoute'),
                        style: const TextStyle(color: AppColors.muted)))
                : TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 1400),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, _) => CustomPaint(
                      size: Size.infinite,
                      painter: _SpeedPainter(
                          samples, v, '${app.t('limit')} 120',
                          Directionality.of(context)),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SpeedPainter extends CustomPainter {
  final List<double> samples;
  final double progress;
  final String limitLabel;
  final TextDirection dir;
  _SpeedPainter(this.samples, this.progress, this.limitLabel, this.dir);

  @override
  void paint(Canvas canvas, Size size) {
    final top = math.max(140.0, samples.reduce((a, b) => a > b ? a : b) + 10);
    double y(double v) => size.height - v / top * (size.height - 4);
    final step = size.width / (samples.length - 1);

    // Speed limit line.
    final ly = y(120);
    for (double x = 0; x < size.width; x += 10) {
      canvas.drawLine(Offset(x, ly), Offset(x + 5, ly),
          Paint()
            ..color = AppColors.danger
            ..strokeWidth = 1.5);
    }
    final tp = TextPainter(
      text: TextSpan(
          text: limitLabel,
          style: const TextStyle(
              fontSize: 10, color: AppColors.alert, fontFamily: 'IBMPlexArabic')),
      textDirection: dir,
    )..layout();
    tp.paint(canvas, Offset(size.width - tp.width, ly - tp.height - 2));

    final line = Path();
    final area = Path()..moveTo(0, size.height);
    for (int i = 0; i < samples.length; i++) {
      final p = Offset(i * step, y(samples[i] * progress));
      if (i == 0) {
        line.moveTo(p.dx, p.dy);
      } else {
        line.lineTo(p.dx, p.dy);
      }
      area.lineTo(p.dx, p.dy);
    }
    area
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(area, Paint()..color = AppColors.light);
    canvas.drawPath(
        line,
        Paint()
          ..color = AppColors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(covariant _SpeedPainter old) =>
      old.progress != progress || old.limitLabel != limitLabel;
}
