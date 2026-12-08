import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../widgets/common.dart';
import 'otp_screen.dart';

/// UC-01 step 2: the privacy notice and consent (NFR-05, PB-01).
class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key});

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  bool _agreed = false;
  bool _busy = false;

  Future<void> _accept() async {
    final app = AppState.instance;
    if (!app.firebaseReady) {
      showMessage(context, app.t('firebaseMissing'), error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await app.auth.register(
        fullName: app.pendingName,
        mobile: app.pendingMobile,
        password: app.pendingPassword,
        privacyAccepted: _agreed,
      );
      if (!mounted) return;
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const OtpScreen()));
    } catch (e) {
      if (mounted) showMessage(context, '${app.t('error')}: $e', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _decline() {
    final app = AppState.instance;
    showMessage(context, app.t('declined'), error: true);
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Widget _point(int i, IconData icon, String text) => FadeSlideIn(
        delay: Duration(milliseconds: 120 * i),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.light,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(text,
                      style: const TextStyle(fontSize: 15, height: 1.5))),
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
              const StepHeader(step: 2),
              const SizedBox(height: 24),
              const Center(child: IconTile(icon: Icons.shield_outlined)),
              const SizedBox(height: 16),
              Text(app.t('privacyTitle'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(app.t('privacyIntro'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 15, color: AppColors.muted, height: 1.5)),
              const SizedBox(height: 20),
              _point(1, Icons.location_on_outlined, app.t('privacy1')),
              _point(2, Icons.sensors, app.t('privacy2')),
              _point(3, Icons.lock_outline, app.t('privacy3')),
              const SizedBox(height: 6),
              Material(
                color: _agreed ? AppColors.light : Colors.white,
                borderRadius: BorderRadius.circular(18),
                child: CheckboxListTile(
                  value: _agreed,
                  onChanged: (v) => setState(() => _agreed = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  title: Text(app.t('privacyAgree'),
                      style: const TextStyle(fontSize: 15)),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: (_agreed && !_busy) ? _accept : null,
                child: _busy
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text(app.t('accept')),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _decline,
                style: TextButton.styleFrom(foregroundColor: AppColors.alert),
                child: Text(app.t('decline')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
