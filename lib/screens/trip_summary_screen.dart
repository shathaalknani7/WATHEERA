import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models/watheera_models.dart';
import '../widgets/common.dart';

/// UC-05 trip summary: score, distance, duration and risky events (PB-02).
class TripSummaryScreen extends StatelessWidget {
  final Trip trip;
  const TripSummaryScreen({super.key, required this.trip});

  Color _scoreColor(int score) {
    if (score >= 80) return AppColors.primary;
    if (score >= 50) return AppColors.warning;
    return AppColors.alert;
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    final s = trip.calculateScore(BehaviorClass.normal);
    return LangBuilder(
      builder: (context) => Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(app.t('tripSummary')),
          actions: const [LanguageButton()],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Column(
                children: [
                  Text(app.t('score'),
                      style:
                          TextStyle(fontSize: 16, color: Colors.grey.shade700)),
                  Text('${s.score}',
                      style: TextStyle(
                          fontSize: 72,
                          fontWeight: FontWeight.bold,
                          color: _scoreColor(s.score))),
                  const Text('/ 100', style: TextStyle(fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                StatTile(
                    icon: Icons.route,
                    value: trip.distanceKm.toStringAsFixed(1),
                    label: '${app.t('distance')} (${app.t('km')})'),
                const SizedBox(width: 12),
                StatTile(
                    icon: Icons.timer_outlined,
                    value: '${trip.durationMin}',
                    label: '${app.t('duration')} (${app.t('min')})'),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                StatTile(
                    icon: Icons.speed,
                    value: '${s.speedingCount}',
                    label: app.t('speeding'),
                    color: AppColors.alert),
                const SizedBox(width: 12),
                StatTile(
                    icon: Icons.warning_amber_rounded,
                    value: '${s.harshBrakingCount}',
                    label: app.t('harshBraking'),
                    color: AppColors.alert),
                const SizedBox(width: 12),
                StatTile(
                    icon: Icons.trending_up,
                    value: '${s.aggressiveAccelCount}',
                    label: app.t('aggressiveAcceleration'),
                    color: AppColors.alert),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Icon(
                    trip.syncStatus == SyncStatus.synced
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_upload_outlined,
                    color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                      trip.syncStatus == SyncStatus.synced
                          ? app.t('synced')
                          : app.t('savedOffline'),
                      style: TextStyle(color: Colors.grey.shade600)),
                ),
              ],
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(app.t('done')),
            ),
          ],
        ),
      ),
    );
  }
}
