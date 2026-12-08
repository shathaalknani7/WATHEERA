import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../widgets/common.dart';
import 'login_screen.dart';

/// Animated start screen: the WATHEERA car driving down the road.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _next;

  @override
  void initState() {
    super.initState();
    _next = Timer(const Duration(milliseconds: 3000), _goOn);
  }

  @override
  void dispose() {
    _next?.cancel();
    super.dispose();
  }

  void _goOn() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 700),
      pageBuilder: (_, __, ___) => const LoginScreen(),
      transitionsBuilder: (_, a, __, child) =>
          FadeTransition(opacity: a, child: child),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            RoadScene(height: box.maxHeight),
            Positioned(
              top: box.maxHeight * 0.14,
              left: 0,
              right: 0,
              child: const FadeSlideIn(child: BrandHeader(onDark: true)),
            ),
            Positioned(
              left: 60,
              right: 60,
              bottom: 56,
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.05, end: 1),
                      duration: const Duration(milliseconds: 2800),
                      curve: Curves.easeInOut,
                      builder: (context, v, _) => LinearProgressIndicator(
                        value: v,
                        minHeight: 6,
                        color: AppColors.gold,
                        backgroundColor: const Color(0x1FFFFFFF),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(app.t('loading'),
                      style:
                          const TextStyle(fontSize: 13, color: AppColors.mint)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
