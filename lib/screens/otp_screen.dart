import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../services/auth_service.dart';
import '../widgets/common.dart';
import 'permissions_screen.dart';

/// UC-01 step 3: one-time code verification (PB-01).
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _code = TextEditingController();
  bool _busy = false;

  Future<void> _verify() async {
    final app = AppState.instance;
    if (!RegExp(r'^\d{6}$').hasMatch(_code.text.trim())) {
      showMessage(context, app.t('otpInvalid'), error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      final user = await app.auth.verifyOtp(_code.text);
      user.setLanguage(app.language.value);
      app.currentUser = user;
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PermissionsScreen()),
        (_) => false,
      );
    } catch (e) {
      if (mounted) showMessage(context, '${app.t('error')}: $e', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return LangBuilder(
      builder: (context) => Scaffold(
        appBar: AppBar(title: Text(app.t('otpTitle'))),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(Icons.sms_outlined, size: 56, color: AppColors.primary),
            const SizedBox(height: 16),
            Text(app.t('otpSent'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 4),
            Text(
              AuthService.normalizeMobile(app.pendingMobile),
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, letterSpacing: 12),
              decoration: const InputDecoration(counterText: ''),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _busy ? null : _verify,
              child: _busy
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text(app.t('verify')),
            ),
          ],
        ),
      ),
    );
  }
}
