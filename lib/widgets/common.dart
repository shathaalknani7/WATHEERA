import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';

/// Rebuilds its child when the language changes.
class LangBuilder extends StatelessWidget {
  final WidgetBuilder builder;
  const LangBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: AppState.instance.language,
      builder: (context, _, __) => builder(context),
    );
  }
}

/// Switches the whole app between Arabic and English.
class LanguageButton extends StatelessWidget {
  /// White outline style for dark headers.
  final bool onDark;
  const LanguageButton({super.key, this.onDark = false});

  // Listens to the language itself: screens build it with `const`, and a
  // const widget is not rebuilt when its parent rebuilds.
  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    final color = onDark ? Colors.white : AppColors.primary;
    return LangBuilder(
      builder: (context) => TextButton.icon(
        onPressed: app.toggleLanguage,
        style: TextButton.styleFrom(
          foregroundColor: color,
          backgroundColor:
              onDark ? const Color(0x1FFFFFFF) : const Color(0x00000000),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
            side: BorderSide(
                color: onDark ? const Color(0x40FFFFFF) : AppColors.line),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        ),
        icon: Icon(Icons.language, color: color, size: 18),
        label: Text(app.t('language'),
            style: TextStyle(color: color, fontSize: 14)),
      ),
    );
  }
}

/// The WATHEERA shield logo.
class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 76});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: const [
          BoxShadow(
              color: Color(0x40000000), blurRadius: 30, offset: Offset(0, 10)),
        ],
      ),
      child: CustomPaint(painter: _ShieldPainter()),
    );
  }
}

class _ShieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24 * 0.58;
    canvas.translate(size.width / 2 - 12 * s, size.height / 2 - 12 * s);
    final shield = Path()
      ..moveTo(12 * s, 2.5 * s)
      ..lineTo(20 * s, 5.5 * s)
      ..lineTo(20 * s, 11.5 * s)
      ..cubicTo(20 * s, 16.5 * s, 16.6 * s, 20.1 * s, 12 * s, 21.5 * s)
      ..cubicTo(7.4 * s, 20.1 * s, 4 * s, 16.5 * s, 4 * s, 11.5 * s)
      ..lineTo(4 * s, 5.5 * s)
      ..close();
    canvas.drawPath(
        shield,
        Paint()
          ..color = AppColors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8 * s
          ..strokeJoin = StrokeJoin.round);
    final road = Path()
      ..moveTo(9 * s, 15.5 * s)
      ..quadraticBezierTo(10.5 * s, 11.5 * s, 12 * s, 8.5 * s)
      ..quadraticBezierTo(13.5 * s, 11.5 * s, 15 * s, 15.5 * s);
    canvas.drawPath(
        road,
        Paint()
          ..color = AppColors.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8 * s
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Logo, app name and tagline.
class BrandHeader extends StatelessWidget {
  final bool onDark;
  const BrandHeader({super.key, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    // Listens to the language itself (built with `const` on the login screen).
    return LangBuilder(
      builder: (context) => Column(
        children: [
          const AppLogo(),
          const SizedBox(height: 14),
          Text(app.t('appName'),
              style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                  color: onDark ? Colors.white : AppColors.primary)),
          const SizedBox(height: 6),
          Text(app.t('tagline'),
              style: TextStyle(
                  fontSize: 16,
                  color: onDark ? const Color(0xFFD9E8E3) : AppColors.muted)),
        ],
      ),
    );
  }
}

void showMessage(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(text),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    backgroundColor: error ? AppColors.alert : AppColors.ink,
  ));
}

/// Fades and slides its child in once, after [delay].
class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final double offsetY;
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offsetY = 18,
  });

  @override
  Widget build(BuildContext context) {
    const run = Duration(milliseconds: 600);
    final total = delay + run;
    final start = delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
            offset: Offset(0, (1 - v) * offsetY), child: child),
      ),
      child: child,
    );
  }
}

/// A score ring that fills up when it first appears.
class ScoreRing extends StatelessWidget {
  final int? score;
  final double size;
  final double stroke;
  final Color? color;
  final Color trackColor;
  final Widget? center;

  const ScoreRing({
    super.key,
    required this.score,
    this.size = 104,
    this.stroke = 10,
    this.color,
    this.trackColor = const Color(0x1FFFFFFF),
    this.center,
  });

  @override
  Widget build(BuildContext context) {
    final value = (score ?? 0) / 100;
    final ringColor = color ?? AppColors.forScore(score ?? 0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(v, ringColor, trackColor, stroke),
          child: Center(child: center),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value;
  final Color color;
  final Color track;
  final double stroke;
  _RingPainter(this.value, this.color, this.track, this.stroke);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke,
        size.height - stroke);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, base..color = track);
    if (value > 0) {
      canvas.drawArc(
          rect, -math.pi / 2, math.pi * 2 * value, false, base..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.value != value || old.color != color;
}

/// The black strip of three figures used on trip cards and screens.
class StatsStrip extends StatelessWidget {
  final List<(String value, String label, Color? color)> items;
  const StatsStrip({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      if (i > 0) {
        children.add(Container(width: 1, height: 30, color: const Color(0x26FFFFFF)));
      }
      children.add(Expanded(
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(item.$1,
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: item.$3 ?? Colors.white)),
            ),
            const SizedBox(height: 2),
            Text(item.$2,
                style: const TextStyle(fontSize: 11, color: AppColors.mint)),
          ],
        ),
      ));
    }
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: children),
    );
  }
}

/// A white rounded card with a soft shadow.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      shadowColor: const Color(0x140B1412),
      elevation: 3,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// A square icon button (back, menu, actions).
class SquareIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final bool onDark;
  const SquareIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: onDark ? const Color(0x14FFFFFF) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: onDark
              ? BorderSide.none
              : const BorderSide(color: AppColors.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onPressed,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon,
                size: 20, color: onDark ? Colors.white : AppColors.text),
          ),
        ),
      ),
    );
  }
}

/// Back button and the four-step progress bar of sign-up.
class StepHeader extends StatelessWidget {
  final int step; // 1..4
  final bool canGoBack;
  const StepHeader({super.key, required this.step, this.canGoBack = true});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return Row(
      children: [
        if (canGoBack) ...[
          SquareIconButton(
            icon: Icons.arrow_back,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Row(
            children: [
              for (int i = 1; i <= 4; i++) ...[
                if (i > 1) const SizedBox(width: 6),
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: i <= step ? 1 : 0),
                    duration: Duration(milliseconds: 400 + i * 120),
                    builder: (context, v, _) => Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: Color.lerp(
                            const Color(0xFFD5DFDC), AppColors.primary, v),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text('${app.t('step')} $step ${app.t('of')} 4',
            style: const TextStyle(fontSize: 13, color: AppColors.muted)),
      ],
    );
  }
}

/// A big rounded icon tile, used at the top of the sign-up steps.
class IconTile extends StatelessWidget {
  final IconData icon;
  const IconTile({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.elasticOut,
      builder: (context, v, child) => Transform.scale(scale: v, child: child),
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          color: AppColors.light,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Icon(icon, size: 46, color: AppColors.primary),
      ),
    );
  }
}

/// Small colored dot with a label (legends).
class LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const LegendDot({super.key, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF3F4D49))),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// The animated car on the road (splash and driving mode).
// ---------------------------------------------------------------------------

/// Top-down WATHEERA car.
class CarPainter extends CustomPainter {
  final bool brakeLightsOn;
  CarPainter({this.brakeLightsOn = true});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 70;
    final sy = size.height / 128;
    canvas.scale(sx, sy);
    final body = RRect.fromRectAndRadius(
        const Rect.fromLTWH(4, 6, 62, 118), const Radius.circular(22));
    canvas.drawRRect(
        body.shift(const Offset(0, 4)), Paint()..color = const Color(0x55000000));
    canvas.drawRRect(body, Paint()..color = AppColors.primary);
    canvas.drawRRect(
        body,
        Paint()
          ..color = AppColors.mid
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    final glass = Paint()..color = const Color(0xE69FD3C7);
    canvas.drawPath(
        Path()
          ..moveTo(14, 34)
          ..quadraticBezierTo(35, 24, 56, 34)
          ..lineTo(52, 50)
          ..quadraticBezierTo(35, 46, 18, 50)
          ..close(),
        glass);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(16, 56, 38, 34), const Radius.circular(8)),
        Paint()..color = const Color(0xFF0A3B36));
    canvas.drawPath(
        Path()
          ..moveTo(18, 96)
          ..quadraticBezierTo(35, 100, 52, 96)
          ..lineTo(54, 108)
          ..quadraticBezierTo(35, 112, 16, 108)
          ..close(),
        Paint()..color = const Color(0x999FD3C7));
    final head = Paint()..color = AppColors.goldSoft;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(10, 8, 12, 5), const Radius.circular(2.5)),
        head);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(48, 8, 12, 5), const Radius.circular(2.5)),
        head);
    final tail = Paint()
      ..color = brakeLightsOn ? AppColors.danger : const Color(0x66E5484D);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(10, 118, 12, 4), const Radius.circular(2)),
        tail);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(48, 118, 12, 4), const Radius.circular(2)),
        tail);
  }

  @override
  bool shouldRepaint(covariant CarPainter old) =>
      old.brakeLightsOn != brakeLightsOn;
}

/// A road with moving lane marks and the car driving on it.
class RoadScene extends StatefulWidget {
  final double height;

  /// Narrower at the top, like looking down the road.
  final bool perspective;

  /// Lane speed: 1 = normal, 0 = parked.
  final double speed;
  final bool headlights;

  const RoadScene({
    super.key,
    required this.height,
    this.perspective = false,
    this.speed = 1,
    this.headlights = true,
  });

  @override
  State<RoadScene> createState() => _RoadSceneState();
}

class _RoadSceneState extends State<RoadScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  double _lane = 0;
  double _lastT = 0;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          var dt = t - _lastT;
          if (dt < 0) dt += 1;
          _lastT = t;
          _lane = (_lane + dt * 6 * widget.speed) % 1;
          final sway = math.sin(t * math.pi * 2);
          final blink = (math.sin(t * math.pi * 8) + 1) / 2;
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fill(
                child: CustomPaint(
                    painter: _RoadPainter(_lane, widget.perspective)),
              ),
              Align(
                alignment: const Alignment(0, 0.82),
                child: Transform.translate(
                  offset: Offset(sway * 5, 0),
                  child: Transform.rotate(
                    angle: sway * 0.025,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.topCenter,
                      children: [
                        if (widget.headlights)
                          Positioned(
                            top: -110,
                            child: Opacity(
                              opacity: 0.35 + 0.45 * (1 - blink * 0.5),
                              child: Container(
                                width: 110,
                                height: 120,
                                decoration: const BoxDecoration(
                                  gradient: RadialGradient(
                                    center: Alignment.bottomCenter,
                                    radius: 0.9,
                                    colors: [
                                      Color(0x8CF1D58E),
                                      Color(0x00F1D58E)
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        CustomPaint(
                          size: const Size(70, 128),
                          painter: CarPainter(brakeLightsOn: blink > 0.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RoadPainter extends CustomPainter {
  final double lane; // 0..1
  final bool perspective;
  _RoadPainter(this.lane, this.perspective);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final bottomHalf = math.min(150.0, w * 0.4);
    final topHalf = perspective ? bottomHalf * 0.25 : bottomHalf;
    final road = Path()
      ..moveTo(cx - topHalf, 0)
      ..lineTo(cx + topHalf, 0)
      ..lineTo(cx + bottomHalf, h)
      ..lineTo(cx - bottomHalf, h)
      ..close();
    canvas.drawPath(road, Paint()..color = AppColors.road);

    final edge = Paint()
      ..color = const Color(0x99C9A24A)
      ..strokeWidth = 3;
    canvas.drawLine(Offset(cx - topHalf, 0), Offset(cx - bottomHalf, h), edge);
    canvas.drawLine(Offset(cx + topHalf, 0), Offset(cx + bottomHalf, h), edge);

    // Center dashes moving towards the viewer.
    const period = 80.0;
    final dash = Paint()..color = const Color(0xCCF1D58E);
    for (double y = -period + lane * period; y < h; y += period) {
      final y2 = y + period / 2;
      final f1 = perspective ? 0.35 + 0.65 * (y.clamp(0, h) / h) : 1.0;
      final f2 = perspective ? 0.35 + 0.65 * (y2.clamp(0, h) / h) : 1.0;
      final quad = Path()
        ..moveTo(cx - 2.5 * f1, y)
        ..lineTo(cx + 2.5 * f1, y)
        ..lineTo(cx + 2.5 * f2, y2)
        ..lineTo(cx - 2.5 * f2, y2)
        ..close();
      canvas.drawPath(quad, dash);
    }
  }

  @override
  bool shouldRepaint(covariant _RoadPainter old) => old.lane != lane;
}
