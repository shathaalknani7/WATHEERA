import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/trip_format.dart';

/// Reports tab: alerts per day for one week, plus the week's totals.
class ReportTab extends StatefulWidget {
  final List<Map<String, dynamic>> trips;
  const ReportTab({super.key, required this.trips});

  @override
  State<ReportTab> createState() => _ReportTabState();
}

class _ReportTabState extends State<ReportTab> {
  int _weeksBack = 0;

  /// Weeks start on Sunday (Saudi week).
  DateTime get _weekStart {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sinceSunday = today.weekday % 7; // Sunday = 0
    return today.subtract(Duration(days: sinceSunday + 7 * _weeksBack));
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    final start = _weekStart;
    final end = start.add(const Duration(days: 7));
    final week = [
      for (final t in widget.trips.map(TripView.new))
        if (!t.start.isBefore(start) && t.start.isBefore(end)) t,
    ];

    // Alerts per day, split by type.
    final perDay = List.generate(7, (_) => [0, 0, 0]);
    for (final t in week) {
      final d = t.start.difference(start).inDays.clamp(0, 6).toInt();
      perDay[d][0] += t.speeding;
      perDay[d][1] += t.braking;
      perDay[d][2] += t.accel;
    }
    final speeding = week.fold<int>(0, (s, t) => s + t.speeding);
    final braking = week.fold<int>(0, (s, t) => s + t.braking);
    final accel = week.fold<int>(0, (s, t) => s + t.accel);
    final total = speeding + braking + accel;
    final distance = week.fold<double>(0, (s, t) => s + t.distanceKm);
    final top = week.fold<int>(0, (s, t) => t.maxSpeed > s ? t.maxSpeed : s);
    final maxDay = perDay
        .map((d) => d[0] + d[1] + d[2])
        .fold<int>(1, (a, b) => b > a ? b : a);
    final todayIndex =
        _weeksBack == 0 ? DateTime.now().weekday % 7 : -1;

    const daysAr = ['أحد', 'إثن', 'ثلا', 'أرب', 'خمي', 'جمع', 'سبت'];
    const daysEn = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final days = app.isArabic ? daysAr : daysEn;
    final last = end.subtract(const Duration(days: 1));

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 120),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(app.t('weeklyReport'),
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w700)),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999)),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: app.t('prevWeek'),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => setState(() => _weeksBack++),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text('${start.day}/${start.month} – ${last.day}/${last.month}',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                    IconButton(
                      tooltip: app.t('nextWeek'),
                      visualDensity: VisualDensity.compact,
                      onPressed: _weeksBack == 0
                          ? null
                          : () => setState(() => _weeksBack--),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(app.t('totalAlerts'),
                    style:
                        const TextStyle(fontSize: 14, color: AppColors.muted)),
                Text('$total',
                    style: const TextStyle(
                        fontSize: 34, fontWeight: FontWeight.w700, height: 1.2)),
                const SizedBox(height: 14),
                // Bars grow from the bottom each time the week changes.
                SizedBox(
                  height: 180,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (int d = 0; d < 7; d++) ...[
                        if (d > 0) const SizedBox(width: 10),
                        Expanded(
                          child: TweenAnimationBuilder<double>(
                            key: ValueKey('$_weeksBack-$d'),
                            tween: Tween(begin: 0, end: 1),
                            duration: Duration(milliseconds: 700 + d * 70),
                            curve: Curves.easeOutCubic,
                            builder: (context, v, _) => _DayBar(
                              counts: perDay[d],
                              maxDay: maxDay,
                              progress: v,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Divider(height: 14),
                Row(
                  children: [
                    for (int d = 0; d < 7; d++) ...[
                      if (d > 0) const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          decoration: BoxDecoration(
                            color: d == todayIndex
                                ? AppColors.ink
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(days[d],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: d == todayIndex
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                  color: d == todayIndex
                                      ? Colors.white
                                      : AppColors.muted)),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    LegendDot(
                        color: AppColors.danger,
                        label: '${app.t('speeding')} · $speeding'),
                    LegendDot(
                        color: AppColors.warning,
                        label: '${app.t('harshBraking')} · $braking'),
                    LegendDot(
                        color: AppColors.blue,
                        label: '${app.t('aggressiveAcceleration')} · $accel'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                _row(app.t('tripsCount'), '${week.length}'),
                const Divider(color: Color(0x1AFFFFFF), height: 1),
                _row(app.t('totalDistance'),
                    '${distance.toStringAsFixed(1)} ${app.t('km')}'),
                const Divider(color: Color(0x1AFFFFFF), height: 1),
                _row(app.t('weekTopSpeed'), '$top ${app.t('kmh')}',
                    color: top > 120 ? AppColors.dangerSoft : Colors.white),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {Color color = Colors.white}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 14, color: AppColors.mint))),
            Text(value,
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
      );
}

class _DayBar extends StatelessWidget {
  final List<int> counts; // speeding, braking, accel
  final int maxDay;
  final double progress;
  const _DayBar(
      {required this.counts, required this.maxDay, required this.progress});

  @override
  Widget build(BuildContext context) {
    final total = counts[0] + counts[1] + counts[2];
    if (total == 0) {
      return Container(
        height: 8,
        decoration: BoxDecoration(
          color: const Color(0xFFEDF1EF),
          borderRadius: BorderRadius.circular(8),
        ),
      );
    }
    const full = 170.0;
    final unit = full / maxDay * progress;
    const colors = [AppColors.danger, AppColors.warning, AppColors.blue];
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        for (int i = 2; i >= 0; i--)
          if (counts[i] > 0)
            Container(
              height: counts[i] * unit,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: colors[i],
                borderRadius: BorderRadius.circular(6),
              ),
            ),
      ],
    );
  }
}
