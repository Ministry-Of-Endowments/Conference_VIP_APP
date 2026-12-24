import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'login_screen.dart';

/// The opening moment, after the conference title "Inventors in Islam": a gear
/// train in the manner of al-Jazari's drawings is engraved in gold, turns and
/// comes to rest, and the two logos appear at its heart. The logos then glide
/// to their place on the sign-in screen (a [Hero]). A tap skips ahead.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  /// Clears the words before the sign-in form fades in over them.
  late final AnimationController _exit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  Timer? _still;
  bool _started = false;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed && _still == null) _leave();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Decoded before they are due, so they do not pop in.
    precacheImage(const AssetImage(awqafLogo), context);
    precacheImage(AssetImage(councilLogo), context);
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Reduced motion: the finished picture, held for a moment.
      _still = Timer(const Duration(milliseconds: 1400), _leave);
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _still?.cancel();
    _c.dispose();
    _exit.dispose();
    super.dispose();
  }

  void _leave() {
    if (_left || !mounted) return;
    _left = true;
    _exit.forward();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 750),
        pageBuilder: (_, _, _) =>
            const LoginScreen(askBiometric: true, fromSplash: true),
        transitionsBuilder: (_, a, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: a, curve: Curves.easeInOut),
          child: child,
        ),
      ),
    );
  }

  /// Progress of one part of the sequence, given in fractions of the whole.
  double _part(double from, double to, [Curve curve = Curves.easeOutCubic]) =>
      Interval(from, to, curve: curve).transform(_c.value);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _leave,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final h = box.maxHeight;
            // Drawn for a 390 × 760 space; grows on tablets, up to a point.
            final s = math.min(1.5, math.min(w / 390, h / 760));
            final center = Offset(w / 2, h / 2 - 72 * s);
            final logos = Size(BrandLogos.width, BrandLogos.height) * 1.1 * s;
            return Stack(
              children: [
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _GearTrainPainter(
                          animation: _c,
                          center: center,
                          scale: s,
                          line: AppTheme.isLight
                              ? VipColors.goldText
                              : VipColors.gold,
                          glow: AppTheme.isLight
                              ? VipColors.surfaceCard
                              : VipColors.surfaceHighlight,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: center.dx - logos.width / 2,
                  top: center.dy - logos.height / 2,
                  width: logos.width,
                  height: logos.height,
                  child: Hero(
                    tag: BrandLogos.heroTag,
                    flightShuttleBuilder: (_, _, _, _, _) =>
                        const FittedBox(child: BrandLogos()),
                    child: AnimatedBuilder(
                      animation: _c,
                      builder: (context, child) {
                        final t = _part(0.30, 0.56);
                        return Opacity(
                          opacity: t,
                          child: Transform.scale(
                            scale: 0.9 + 0.1 * t,
                            child: child,
                          ),
                        );
                      },
                      child: const FittedBox(child: BrandLogos()),
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  top: center.dy + 218 * s,
                  height: 132 * s,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_c, _exit]),
                    builder: (context, child) => Opacity(
                      opacity: 1 - _exit.value,
                      child: _Unveil(
                        progress: _part(0.48, 0.78, Curves.easeInOut),
                        child: child!,
                      ),
                    ),
                    child: FittedBox(
                      fit: s < 1 ? BoxFit.scaleDown : BoxFit.contain,
                      alignment: Alignment.topCenter,
                      child: Column(
                        children: [
                          Text(
                            l.brandConference,
                            style: body(
                              size: 14,
                              color: VipColors.textSecondary,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l.brandTitle,
                            style: display(size: 36, height: 1.35),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l.brandTagline,
                            style: display(
                              size: 18,
                              weight: FontWeight.w600,
                              color: VipColors.goldAccent,
                              height: 1.4,
                            ),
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
      ),
    );
  }
}

/// Uncovers its child in the reading direction, with a soft edge, as a pen
/// would write it.
class _Unveil extends StatelessWidget {
  const _Unveil({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (progress >= 1) return child;
    if (progress <= 0) return Opacity(opacity: 0, child: child);
    const soft = 0.25;
    final edge = progress * (1 + soft);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => LinearGradient(
        begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
        end: rtl ? Alignment.centerLeft : Alignment.centerRight,
        colors: const [Colors.white, Colors.transparent],
        stops: [math.max(0, edge - soft), math.min(1, edge)],
      ).createShader(rect),
      child: child,
    );
  }
}

/// A toothed wheel, centred on the origin with a tooth at angle 0.
class _Gear {
  _Gear(this.teeth) : radius = teeth * module / 2 {
    final pitch = 2 * math.pi / teeth;
    final root = radius - module * 1.1;
    final tip = radius + module * 0.9;
    for (var i = 0; i < teeth; i++) {
      final a = i * pitch;
      for (final (r, d) in [
        (root, -0.30),
        (tip, -0.14),
        (tip, 0.14),
        (root, 0.30),
      ]) {
        final p = Offset.fromDirection(a + d * pitch, r);
        i == 0 && d == -0.30
            ? outline.moveTo(p.dx, p.dy)
            : outline.lineTo(p.dx, p.dy);
      }
    }
    outline.close();
  }

  /// Pitch diameter per tooth. Wheels mesh only if they share it.
  static const module = 7.5;

  final int teeth;
  final double radius;
  final Path outline = Path();
  late final _metric = outline.computeMetrics().first;

  /// The first part of the outline, as far as it has been engraved.
  Path upTo(double t) =>
      t >= 1 ? outline : _metric.extractPath(0, _metric.length * t);
}

class _GearTrainPainter extends CustomPainter {
  _GearTrainPainter({
    required this.animation,
    required this.center,
    required this.scale,
    required this.line,
    required this.glow,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final Offset center;
  final double scale;
  final Color line;
  final Color glow;

  static final _main = _Gear(48);

  /// The driven wheels, and the direction each one lies in from the main wheel.
  static final _driven = [
    (_Gear(32), -52 * math.pi / 180),
    (_Gear(20), 148 * math.pi / 180),
  ];

  double _part(double from, double to, Curve curve) =>
      Interval(from, to, curve: curve).transform(animation.value);

  Paint _stroke(double width, double alpha) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..color = line.withValues(alpha: alpha);

  @override
  void paint(Canvas canvas, Size size) {
    final engrave = _part(0, 0.38, Curves.easeInOutCubic);
    final engraveDriven = _part(0.12, 0.48, Curves.easeInOutCubic);
    final light = _part(0.24, 0.6, Curves.easeOut);
    // Turns and slows to rest.
    final turn = -1.1 * (1 - _part(0, 0.86, Curves.easeOutCubic));

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(scale);

    // Light behind the logos once the wheel is whole.
    canvas.drawCircle(
      Offset.zero,
      290,
      Paint()
        ..shader = RadialGradient(
          colors: [
            glow.withValues(alpha: light),
            glow.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 290)),
    );

    for (final (gear, direction) in _driven) {
      _paintDriven(canvas, gear, direction, turn, engraveDriven);
    }

    // Uncovered clockwise from the top together with the scale, while the
    // wheel itself is already turning.
    canvas.save();
    if (engrave < 1) {
      canvas.clipPath(
        Path()
          ..moveTo(0, 0)
          ..arcTo(
            Rect.fromCircle(center: Offset.zero, radius: 220),
            -math.pi / 2,
            2 * math.pi * engrave,
            false,
          )
          ..close(),
      );
    }
    canvas
      ..rotate(turn - math.pi / 2)
      ..drawPath(_main.outline, _stroke(1.6, 0.95))
      ..restore();
    _paintScale(canvas, engrave);
    canvas.restore();
  }

  /// The graduated circle inside the main wheel, as on an astrolabe: it stays
  /// still while the wheel turns around it.
  void _paintScale(Canvas canvas, double t) {
    if (t <= 0) return;
    const count = 180;
    const outer = 163.0;
    final fine = Path();
    final strong = Path();
    for (var i = 0; i < count * t; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / count;
      final major = i % 15 == 0;
      final from = Offset.fromDirection(a, outer);
      final to = Offset.fromDirection(
        a,
        outer - (major ? 10 : (i % 5 == 0 ? 7 : 4)),
      );
      (major ? strong : fine)
        ..moveTo(from.dx, from.dy)
        ..lineTo(to.dx, to.dy);
    }
    canvas
      ..drawArc(
        Rect.fromCircle(center: Offset.zero, radius: outer),
        -math.pi / 2,
        2 * math.pi * t,
        false,
        _stroke(0.8, 0.6),
      )
      ..drawPath(fine, _stroke(0.7, 0.45))
      ..drawPath(strong, _stroke(1.4, 0.9));
  }

  void _paintDriven(
    Canvas canvas,
    _Gear gear,
    double direction,
    double turn,
    double t,
  ) {
    if (t <= 0) return;
    // Its gap faces the main wheel's tooth at the point where they meet, and
    // it turns the other way at the speed its tooth count gives.
    final toothAtContact =
        (direction - (turn - math.pi / 2)) * _main.teeth / (2 * math.pi);
    final rotation =
        direction + math.pi - (0.5 - toothAtContact) * 2 * math.pi / gear.teeth;
    final at = Offset.fromDirection(direction, _main.radius + gear.radius);
    final rim = gear.radius * 0.80;
    final hub = gear.radius * 0.20;

    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(rotation)
      ..drawPath(gear.upTo(t), _stroke(1.2, 0.5));
    final inner = _stroke(0.9, 0.35 * t);
    canvas
      ..drawCircle(Offset.zero, rim, inner)
      ..drawCircle(Offset.zero, hub, inner)
      ..drawCircle(Offset.zero, hub * 0.4, inner);
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      for (final side in [-1, 1]) {
        canvas.drawLine(
          Offset.fromDirection(a + side * 0.24, hub),
          Offset.fromDirection(a + side * 0.05, rim),
          inner,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GearTrainPainter old) =>
      old.center != center ||
      old.scale != scale ||
      old.line != line ||
      old.glow != glow;
}
