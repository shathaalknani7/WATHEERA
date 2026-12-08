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

  Widget _item(int i, IconData icon, String title, String why) => FadeSlideIn(
        delay: Duration(milliseconds: 150 * i),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.light,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 28, color: AppColors.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(why,
                        style: const TextStyle(
                            color: AppColors.muted, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return LangBuilder(
      builder: (context) => Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              const StepHeader(step: 4, canGoBack: false),
              const SizedBox(height: 24),
              const Center(child: IconTile(icon: Icons.my_location)),
              const SizedBox(height: 16),
              Text(app.t('permTitle'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(app.t('permSub'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, color: AppColors.muted)),
              const SizedBox(height: 22),
              _item(1, Icons.location_on_outlined, app.t('permLocation'),
                  app.t('permLocationWhy')),
              _item(2, Icons.screen_rotation_alt, app.t('permMotion'),
                  app.t('permMotionWhy')),
              if (_denied) ...[
                const SizedBox(height: 4),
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
      ),
    );
  }
}
