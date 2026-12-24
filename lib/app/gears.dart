import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

/// A toothed wheel, centred on the origin with a tooth at angle 0.
class Gear {
  Gear(this.teeth) : radius = teeth * module / 2 {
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

  /// The turn of [driven], which lies in [direction] from this wheel, when
  /// this one is turned by [turn]. Its gap faces this wheel's tooth where the
  /// two meet, and it goes the other way at the speed its tooth count gives.
  double turnOf(Gear driven, double direction, double turn) {
    final toothAtContact = (direction - turn) * teeth / (2 * math.pi);
    return direction +
        math.pi -
        (0.5 - toothAtContact) * 2 * math.pi / driven.teeth;
  }
}

/// Al-Jazari's three gears, really meshed. They spin up when they appear and
/// then turn slowly; with reduced motion they stand still.
class TurningGears extends StatefulWidget {
  const TurningGears({super.key, this.width = 100});

  /// As wide as the `gears` icon this stands in for, at 100 × 83.3.
  final double width;

  @override
  State<TurningGears> createState() => _TurningGearsState();
}

class _TurningGearsState extends State<TurningGears>
    with TickerProviderStateMixin {
  /// One turn of the big wheel. The others then make 2 and 3 whole turns, so
  /// the loop has no seam.
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 36),
  );
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _loop.stop();
      _spin.value = 1;
    } else if (!_loop.isAnimating) {
      _loop.repeat();
      _spin.forward();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size(widget.width, widget.width / 1.2),
        painter: _TurningGearsPainter(_loop, _spin),
      ),
    ),
  );
}

class _TurningGearsPainter extends CustomPainter {
  _TurningGearsPainter(this.loop, this.spin)
    : super(repaint: Listenable.merge([loop, spin]));

  final Animation<double> loop;
  final Animation<double> spin;

  static final _main = Gear(24);
  static final _driven = [
    (Gear(12), -40 * math.pi / 180),
    (Gear(8), 46 * math.pi / 180),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // The icon has its big wheel at (88, 96) of 240 × 200, 74 in radius.
    final unit = size.width / 240;
    final scale = 72 * unit / _main.radius;
    canvas
      ..translate(88 * unit, 100 * unit)
      ..scale(scale);
    final turn =
        loop.value * 2 * math.pi -
        1.6 * (1 - Curves.easeOutCubic.transform(spin.value));
    _wheel(canvas, _main, turn, scale);
    for (final (gear, direction) in _driven) {
      final at = Offset.fromDirection(direction, _main.radius + gear.radius);
      canvas
        ..save()
        ..translate(at.dx, at.dy);
      _wheel(canvas, gear, _main.turnOf(gear, direction, turn), scale);
      canvas.restore();
    }
  }

  void _wheel(Canvas canvas, Gear gear, double turn, double scale) {
    Paint line(double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width / scale
      ..strokeJoin = StrokeJoin.round
      ..color = VipColors.gold;
    final thin = line(0.45);
    final rim = gear.radius * 0.72;
    final hub = gear.radius * 0.18;
    canvas
      ..save()
      ..rotate(turn)
      ..drawPath(gear.outline, line(0.8))
      ..drawCircle(Offset.zero, rim, thin)
      ..drawCircle(Offset.zero, hub, thin);
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      canvas.drawLine(
        Offset.fromDirection(a, hub),
        Offset.fromDirection(a, rim),
        thin,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TurningGearsPainter old) =>
      old.loop != loop || old.spin != spin;
}
