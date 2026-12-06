import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../app_state.dart';
import '../widgets/common.dart';
import 'home_screen.dart';

/// Asks for location and motion permissions before the first trip
/// (UC-03 precondition, PB-02).
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  bool _denied = false;

  Future<void> _allow() async {
    final granted = await AppState.instance.trips.checkPermissions();
    if (!mounted) return;
    if (granted) {
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      setState(() => _denied = true);
    }
  }

  Widget _item(IconData icon, String title, String why) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.light,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, size: 32, color: AppColors.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(why, style: TextStyle(color: Colors.grey.shade700)),
                ],
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return LangBuilder(
      builder: (context) => Scaffold(
        appBar: AppBar(title: Text(app.t('permTitle'))),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _item(Icons.location_on_outlined, app.t('permLocation'),
                app.t('permLocationWhy')),
            _item(Icons.screen_rotation_alt, app.t('permMotion'),
                app.t('permMotionWhy')),
            if (_denied) ...[
              const SizedBox(height: 8),
              Text(app.t('permDenied'),
                  style: const TextStyle(color: AppColors.alert)),
              TextButton(
                onPressed: openAppSettings,
                child: Text(app.t('openSettings')),
              ),
            ],
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _allow, child: Text(app.t('allow'))),
          ],
        ),
      ),
    );
  }
}
