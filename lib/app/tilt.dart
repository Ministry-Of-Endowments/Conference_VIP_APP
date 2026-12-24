import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'theme.dart';

/// Follows the tilt of the phone, and a finger on the card. The value goes
/// from -1 to 1 each way and comes back to zero when the phone is held
/// still, however it is held. Zero always with reduced motion.
class Tilt extends StatefulWidget {
  const Tilt({super.key, required this.builder});

  final Widget Function(BuildContext context, Animation<Offset> tilt) builder;

  /// Gravity along the phone's x and y, in m/s². Tests put their own here.
  static Stream<Offset> Function() gravity = _sensor;

  static Stream<Offset> _sensor() =>
      accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval)
          .map((e) => Offset(e.x, e.y));

  @override
  State<Tilt> createState() => _TiltState();
}

class _TiltState extends State<Tilt> with SingleTickerProviderStateMixin {
  final _value = _TiltValue();
  late final Ticker _ticker = createTicker(_ease);
  StreamSubscription<Offset>? _events;
  Duration _last = Duration.zero;
  Offset _target = Offset.zero;

  /// How the phone is usually held; follows slowly.
  Offset? _rest;
  bool _touched = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Not while the screen is covered or motion is off.
    final on =
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context);
    if (on) {
      // A phone without the sensor still follows the finger.
      _events ??= Tilt.gravity().listen(_tilted, onError: (_) {});
    } else {
      _stop();
    }
  }

  void _stop() {
    _events?.cancel();
    _events = null;
    _rest = null;
    _ticker.stop();
    _target = Offset.zero;
  }

  void _tilted(Offset g) {
    final rest = _rest = Offset.lerp(_rest ?? g, g, 0.03)!;
    if (_touched) return;
    // About 20° from rest is all the way.
    _aim((g - rest) / 3.4);
  }

  void _touch(PointerEvent e) {
    if (_events == null) return;
    final size = context.size;
    if (size == null || size.isEmpty) return;
    _touched = true;
    _aim(
      Offset(
        1 - 2 * e.localPosition.dx / size.width,
        2 * e.localPosition.dy / size.height - 1,
      ),
    );
  }

  void _release(PointerEvent _) {
    _touched = false;
    _aim(Offset.zero);
  }

  void _aim(Offset to) {
    _target = Offset(to.dx.clamp(-1.0, 1.0), to.dy.clamp(-1.0, 1.0));
    if (!_ticker.isActive && (_target - _value.value).distance > 0.01) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _ease(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    final next = Offset.lerp(_value.value, _target, 1 - math.exp(-7 * dt))!;
    final there = (next - _target).distance < 0.002;
    _value.value = there ? _target : next;
    if (there) _ticker.stop();
  }

  @override
  void dispose() {
    _events?.cancel();
    _ticker.dispose();
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _touch,
    onPointerMove: _touch,
    onPointerUp: _release,
    onPointerCancel: _release,
    child: widget.builder(context, _value),
  );
}

class _TiltValue extends Animation<Offset>
    with
        AnimationLocalListenersMixin,
        AnimationEagerListenerMixin,
        AnimationLocalStatusListenersMixin {
  Offset _v = Offset.zero;

  @override
  Offset get value => _v;
  set value(Offset v) {
    if (v == _v) return;
    _v = v;
    notifyListeners();
  }

  @override
  AnimationStatus get status => AnimationStatus.forward;
}

/// Turns its child in space with the tilt, a few degrees at most.
class TiltTransform extends AnimatedWidget {
  const TiltTransform({
    super.key,
    required Animation<Offset> tilt,
    required this.child,
  }) : super(listenable: tilt);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<Offset>).value;
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0011)
        ..rotateX(-0.11 * t.dy)
        ..rotateY(0.14 * -t.dx),
      child: child,
    );
  }
}

/// Security foil: a faint lattice of eight-pointed stars that a band of gold
/// light runs over. [enter] brings the light in once, from 0 to 1; then it
/// moves with [tilt]. [edge] draws the lit border instead, for the front.
class FoilPainter extends CustomPainter {
  FoilPainter({
    required this.tilt,
    required this.enter,
    this.edge = false,
    this.radius = 28,
  }) : light = AppTheme.isLight,
       super(repaint: Listenable.merge([tilt, enter]));

  final Animation<Offset> tilt;
  final Animation<double> enter;
  final bool edge;
  final double radius;
  final bool light;

  static const _cell = 46.0;

  static Path _stars(Size size) {
    final path = Path();
    const r = _cell * 0.36;
    for (var y = 0.0; y < size.height + _cell; y += _cell) {
      for (var x = 0.0; x < size.width + _cell; x += _cell) {
        for (final turn in [0.0, math.pi / 4]) {
          path.addPolygon([
            for (var i = 0; i < 4; i++)
              Offset(x, y) + Offset.fromDirection(turn + i * math.pi / 2, r),
          ], true);
        }
        // Joins each star to the next.
        path
          ..moveTo(x + r, y)
          ..lineTo(x + _cell - r, y)
          ..moveTo(x, y + r)
          ..lineTo(x, y + _cell - r);
      }
    }
    return path;
  }

  static Size? _madeFor;
  static Path _made = Path();

  /// Where the light is along the diagonal; 0 and 1 are the corners.
  double get _at {
    final t = tilt.value;
    final come = Curves.easeOutCubic.transform(enter.value);
    return -0.4 + 0.9 * come + 0.42 * t.dx + 0.22 * t.dy;
  }

  Shader _band(Rect rect, double alpha, double width) {
    final c = _at;
    Color gold(double a) => (light ? VipColors.gold : const Color(0xFFF0DC9E))
        .withValues(alpha: a * alpha);
    final stops = [c - width, c - width * .45, c, c + width * .45, c + width];
    // The gradient runs past the card, so the stops stay between 0 and 1.
    return LinearGradient(
      begin: const Alignment(-3, -3),
      end: const Alignment(3, 3),
      colors: [
        gold(0),
        gold(.35),
        Color.lerp(gold(1), Colors.white.withValues(alpha: alpha), .3)!,
        gold(.35),
        gold(0),
      ],
      stops: [for (final s in stops) ((s + 1) / 3).clamp(0.0, 1.0)],
    ).createShader(rect);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (edge) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(.75), Radius.circular(radius)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..shader = _band(rect, 1, .3),
      );
      return;
    }
    if (_madeFor != size) {
      _madeFor = size;
      _made = _stars(size);
    }
    Paint line(double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    canvas
      ..save()
      ..clipRect(rect)
      ..drawPath(_made, line(.7)..color = VipColors.goldA(light ? .13 : .1))
      ..drawRect(rect, Paint()..shader = _band(rect, light ? .34 : .2, .34))
      ..drawPath(_made, line(1.1)..shader = _band(rect, light ? 1 : .38, .4))
      ..restore();
  }

  @override
  bool shouldRepaint(FoilPainter old) =>
      old.tilt != tilt || old.enter != enter || old.light != light;
}
