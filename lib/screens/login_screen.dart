import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../widgets/common.dart';
import 'home_screen.dart';
import 'register_screen.dart';

/// UC-02 Log In (PB-01).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _mobile = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hidden = true;

  Future<void> _login() async {
    final app = AppState.instance;
    if (!app.firebaseReady) {
      showMessage(context, app.t('firebaseMissing'), error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      final user = await app.auth.login(_mobile.text, _password.text);
      app.currentUser = user;
      app.language.value = user.language;
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()));
    } catch (e) {
      if (mounted) showMessage(context, '${app.t('error')}: $e', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    final screenH = MediaQuery.sizeOf(context).height;
    return LangBuilder(
      builder: (context) => Scaffold(
        backgroundColor: AppColors.primary,
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Dark green hero with a curved road behind the logo.
            SizedBox(
              height: 330,
              child: Stack(
                children: [
                  const Positioned.fill(
                      child: CustomPaint(painter: _HeroRoadPainter())),
                  SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        const Padding(
                          padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: LanguageButton(onDark: true),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const FadeSlideIn(child: BrandHeader(onDark: true)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // White sheet with the form.
            Container(
              constraints: BoxConstraints(minHeight: screenH - 330),
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 28),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: FadeSlideIn(
                delay: const Duration(milliseconds: 200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(app.t('welcomeBack'),
                        style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text)),
                    const SizedBox(height: 4),
                    Text(app.t('loginSub'),
                        style: const TextStyle(
                            fontSize: 15, color: AppColors.muted)),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _mobile,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: app.t('mobile'),
                        hintText: app.t('mobileHint'),
                        prefixIcon: const Icon(Icons.phone_iphone),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _password,
                      obscureText: _hidden,
                      decoration: InputDecoration(
                        labelText: app.t('password'),
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: app.t('password'),
                          onPressed: () => setState(() => _hidden = !_hidden),
                          icon: Icon(_hidden
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    ElevatedButton(
                      onPressed: _busy ? null : _login,
                      child: _busy
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : Text(app.t('login')),
                    ),
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const RegisterScreen())),
                      child: Text(app.t('noAccount')),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The curved road drawn behind the logo on the login hero.
class _HeroRoadPainter extends CustomPainter {
  const _HeroRoadPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final road = Path()
      ..moveTo(-20, h * 0.92)
      ..cubicTo(w * 0.25, h * 0.7, w * 0.36, h * 0.42, w * 0.66, h * 0.33)
      ..cubicTo(w * 0.9, h * 0.26, w * 1.0, h * 0.15, w + 30, h * 0.04);
    canvas.drawPath(
        road,
        Paint()
          ..color = AppColors.mid
          ..style = PaintingStyle.stroke
          ..strokeWidth = 56
          ..strokeCap = StrokeCap.round);
    final dashes = Paint()
      ..color = const Color(0xB3C9A24A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final m in road.computeMetrics()) {
      for (double d = 0; d < m.length; d += 26) {
        canvas.drawPath(m.extractPath(d, d + 14), dashes);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
