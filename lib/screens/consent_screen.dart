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

  Widget _point(IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return LangBuilder(
      builder: (context) => Scaffold(
        appBar: AppBar(title: Text(app.t('privacyTitle'))),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(Icons.privacy_tip_outlined,
                size: 56, color: AppColors.primary),
            const SizedBox(height: 16),
            Text(app.t('privacyIntro'), style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 12),
            _point(Icons.location_on_outlined, app.t('privacy1')),
            _point(Icons.sensors, app.t('privacy2')),
            _point(Icons.lock_outline, app.t('privacy3')),
            const SizedBox(height: 12),
            CheckboxListTile(
              value: _agreed,
              onChanged: (v) => setState(() => _agreed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.primary,
              contentPadding: EdgeInsets.zero,
              title: Text(app.t('privacyAgree')),
            ),
            const SizedBox(height: 16),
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
              child: Text(app.t('decline'),
                  style: const TextStyle(color: AppColors.alert)),
            ),
          ],
        ),
      ),
    );
  }
}
