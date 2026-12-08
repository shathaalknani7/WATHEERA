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
  final _focus = FocusNode();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _code.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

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

  Widget _box(int i) {
    final text = _code.text;
    final filled = i < text.length;
    final current = i == text.length && _focus.hasFocus;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 48,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: current
              ? AppColors.gold
              : filled
                  ? AppColors.primary
                  : AppColors.line,
          width: current ? 2 : 1.5,
        ),
        boxShadow: current
            ? const [BoxShadow(color: Color(0x2EC9A24A), spreadRadius: 4)]
            : null,
      ),
      child: Text(filled ? text[i] : '',
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return LangBuilder(
      builder: (context) => Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              const StepHeader(step: 3),
              const SizedBox(height: 32),
              const Center(child: IconTile(icon: Icons.mark_email_unread_outlined)),
              const SizedBox(height: 18),
              Text(app.t('otpTitle'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(app.t('otpSent'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, color: AppColors.muted)),
              const SizedBox(height: 2),
              Text(
                AuthService.normalizeMobile(app.pendingMobile),
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 28),
              // Six boxes on top of one hidden text field.
              Stack(
                alignment: Alignment.center,
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (int i = 0; i < 6; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          _box(i),
                        ],
                      ],
                    ),
                  ),
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0,
                      child: TextField(
                        controller: _code,
                        focusNode: _focus,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        showCursor: false,
                        onTap: () => setState(() {}),
                        onSubmitted: (_) => _verify(),
                        decoration: const InputDecoration(
                            counterText: '', filled: false),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(app.t('resendHint'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: AppColors.muted)),
              const SizedBox(height: 28),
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
      ),
    );
  }
}
