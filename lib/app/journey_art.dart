import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'theme.dart';

/// The colours of the arrival scene: Cairo by night in dark mode, and in the
/// first light of the day in light mode.
class _Tones {
  const _Tones({
    required this.sky,
    required this.dawn,
    required this.nile,
    required this.building,
    required this.line,
    required this.light,
    required this.window,
    required this.ripple,
    required this.sail,
    required this.hull,
    required this.stars,
  });

  static const night = _Tones(
    sky: [
      Color(0xFF050A17),
      Color(0xFF0D1A36),
      Color(0xFF2A3354),
      Color(0xFF6B5A45),
    ],
    dawn: Color(0xFFEBBE69),
    nile: [Color(0xFF3A3A4C), Color(0xFF14213F), Color(0xFF081022)],
    building: [Color(0xFF1C2B4C), Color(0xFF0D1730)],
    line: VipColors.gold,
    light: Color(0xFFF3E2A9),
    window: Color(0xFFFFE196),
    ripple: Color(0xFFF3D78C),
    sail: Color(0xFFF4EEDF),
    hull: Color(0xFF070D1C),
    stars: true,
  );

  static const day = _Tones(
    sky: [
      Color(0xFFDDE7F6),
      Color(0xFFF1F4FA),
      Color(0xFFFBF1DC),
      Color(0xFFF6DDA8),
    ],
    dawn: Color(0xFFFFD98A),
    nile: [Color(0xFFF0DDB2), Color(0xFFDCE6F3), Color(0xFFEEF2F9)],
    building: [Color(0xFFFFFDF7), Color(0xFFF1E3C3)],
    line: Color(0xFF9A7820),
    light: Color(0xFF8A6A14),
    window: Color(0xFFC99A35),
    ripple: Color(0xFFB98F35),
    sail: Color(0xFFFFFFFF),
    hull: Color(0xFF182848),
    stars: false,
  );

  final List<Color> sky;
  final Color dawn;
  final List<Color> nile;
  final List<Color> building;
  final Color line;

  /// The plane, its trail and the landing light.
  final Color light;
  final Color window;
  final Color ripple;
  final Color sail;
  final Color hull;
  final bool stars;
}

/// The guest's journey: a plane crosses the sky with a dotted trail and lands
/// by the Nile, and Cairo's skyline appears from where it touched down.
///
/// Drawn for a 390 × 844 space with the horizon at [horizon]; the sky and the
/// river fill whatever is around it.
class JourneyPainter extends CustomPainter {
  JourneyPainter({required this.clock, required this.scale, required this.gy})
    : _c = AppTheme.isLight ? _Tones.day : _Tones.night,
      super(repaint: clock);

  /// Seconds since the scene began.
  final Animation<double> clock;
  final double scale;

  /// Where the horizon lies on the screen.
  final double gy;
  final _Tones _c;

  static const horizon = 560.0;
  static const _mid = 195.0;

  /// The scene fades out moving down by this much, so the sky starts above.
  static const drop = 70.0;

  static double part(
    double t,
    double from,
    double to, [
    Curve curve = Curves.easeOutCubic,
  ]) => curve.transform(((t - from) / (to - from)).clamp(0.0, 1.0));

  /// The same scattered numbers on every frame.
  static double _rnd(int n) {
    final x = math.sin(n * 127.1 + 311.7) * 43758.5453;
    return x - x.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    final left = _mid - size.width / 2 / scale;
    final right = _mid + size.width / 2 / scale;
    final top = horizon - (gy + drop) / scale;
    final bottom = horizon + (size.height - gy) / scale;
    final dawn = part(t, 2.5, 4.4, Curves.easeInOut);
    final reveal = part(t, 2.75, 4.5, Curves.easeInOutCubic);

    canvas
      ..save()
      ..translate(size.width / 2 - _mid * scale, gy - horizon * scale)
      ..scale(scale);

    final sky = Rect.fromLTRB(left, top, right, horizon);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _c.sky,
          stops: const [0, 0.55, 0.85, 1],
        ).createShader(sky),
    );
    _glow(canvas, 300, _c.dawn, 0.18 + 0.4 * dawn);
    if (_c.stars) _paintStars(canvas, sky, t);

    final nile = Rect.fromLTRB(left, horizon, right, bottom);
    canvas.drawRect(
      nile,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _c.nile,
          stops: const [0, 0.25, 1],
        ).createShader(nile),
    );
    if (reveal > 0) {
      // The city's reflection in the river.
      canvas
        ..save()
        ..clipRect(nile)
        ..translate(0, 2 * horizon)
        ..scale(1, -1)
        ..saveLayer(
          const Rect.fromLTRB(-20, 380, 410, horizon + 10),
          Paint()..color = const Color(0x33000000),
        );
      _paintCity(canvas, t, reveal);
      canvas
        ..restore()
        ..restore();
    }
    _paintRipples(canvas, t, dawn);
    if (reveal > 0) {
      final half = (right - left) / 2 * reveal;
      canvas.drawLine(
        Offset(_mid - half, horizon),
        Offset(_mid + half, horizon),
        _stroke(1.2, 0.7),
      );
      _paintCity(canvas, t, reveal);
    }
    _paintFelucca(canvas, t);
    _paintFlight(canvas, t);
    canvas.restore();
  }

  Paint _stroke(double width, double alpha, [Color? color]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..color = (color ?? _c.line).withValues(alpha: alpha);

  /// Light around the place where the plane lands.
  void _glow(Canvas canvas, double radius, Color color, double alpha) {
    if (alpha <= 0) return;
    const center = Offset(_mid, horizon);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: alpha * 0.4),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.4, 1],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _paintStars(Canvas canvas, Rect sky, double t) {
    final paint = Paint();
    for (var i = 0; i < 90; i++) {
      final down = _rnd(i) * 0.84;
      final alpha =
          (0.25 + 0.6 * _rnd(i + 50)) *
          (0.6 + 0.4 * math.sin(t * 2 + i)) *
          (1 - down);
      canvas.drawCircle(
        Offset(
          sky.left + _rnd(i + 200) * sky.width,
          sky.top + down * sky.height,
        ),
        0.5 + _rnd(i + 9) * 0.9,
        paint..color = const Color(0xFFF4EEDF).withValues(alpha: alpha),
      );
    }
  }

  void _paintRipples(Canvas canvas, double t, double dawn) {
    for (var i = 0; i < 46; i++) {
      final d = _rnd(i + 400);
      final y = horizon + 5 + d * d * 240;
      final w = (12 + _rnd(i + 30) * 46) * (0.5 + d);
      final x =
          _mid +
          (_rnd(i + 77) - 0.5) * (90 + d * 330) +
          math.sin(t * 0.9 + i) * 7;
      final alpha =
          (0.1 + 0.4 * dawn) *
          (1 - d) *
          (0.5 + 0.5 * math.sin(t * 2.2 + i * 1.7));
      canvas.drawLine(
        Offset(x - w / 2, y),
        Offset(x + w / 2, y),
        _stroke(1.1, alpha, _c.ripple),
      );
    }
  }

  /// The pyramids, a mosque between its minarets, and the Cairo Tower.
  static final _skyline = Path()
    ..moveTo(-10, 0)
    ..lineTo(4, 0)
    ..lineTo(46, -62)
    ..lineTo(72, -24)
    ..lineTo(88, -46)
    ..lineTo(118, 0)
    ..lineTo(124, 0)
    ..lineTo(124, -74)
    ..lineTo(121, -74)
    ..lineTo(121, -80)
    ..lineTo(125, -80)
    ..lineTo(125, -112)
    ..lineTo(122, -112)
    ..lineTo(122, -117)
    ..lineTo(126, -117)
    ..quadraticBezierTo(125, -130, 129, -138)
    ..quadraticBezierTo(133, -130, 132, -117)
    ..lineTo(136, -117)
    ..lineTo(136, -112)
    ..lineTo(133, -112)
    ..lineTo(133, -80)
    ..lineTo(137, -80)
    ..lineTo(137, -74)
    ..lineTo(134, -74)
    ..lineTo(134, -44)
    ..lineTo(150, -44)
    ..lineTo(150, -56)
    ..quadraticBezierTo(152, -66, 162, -66)
    ..lineTo(165, -66)
    ..lineTo(165, -74)
    ..cubicTo(160, -100, 186, -112, 195, -126)
    ..cubicTo(204, -112, 230, -100, 225, -74)
    ..lineTo(225, -66)
    ..lineTo(228, -66)
    ..quadraticBezierTo(238, -66, 240, -56)
    ..lineTo(240, -44)
    ..lineTo(256, -44)
    ..lineTo(256, -74)
    ..lineTo(253, -74)
    ..lineTo(253, -80)
    ..lineTo(257, -80)
    ..lineTo(257, -112)
    ..lineTo(254, -112)
    ..lineTo(254, -117)
    ..lineTo(258, -117)
    ..quadraticBezierTo(257, -130, 261, -138)
    ..quadraticBezierTo(265, -130, 264, -117)
    ..lineTo(268, -117)
    ..lineTo(268, -112)
    ..lineTo(265, -112)
    ..lineTo(265, -80)
    ..lineTo(269, -80)
    ..lineTo(269, -74)
    ..lineTo(266, -74)
    ..lineTo(266, 0)
    ..lineTo(282, 0)
    ..lineTo(282, -34)
    ..lineTo(300, -34)
    ..lineTo(300, -52)
    ..lineTo(314, -52)
    ..lineTo(314, -22)
    ..lineTo(326, -22)
    ..lineTo(330, -120)
    ..lineTo(326, -128)
    ..lineTo(326, -138)
    ..lineTo(332, -142)
    ..lineTo(334, -168)
    ..lineTo(336, -142)
    ..lineTo(342, -138)
    ..lineTo(342, -128)
    ..lineTo(338, -120)
    ..lineTo(342, -18)
    ..lineTo(356, -18)
    ..lineTo(356, -40)
    ..lineTo(374, -40)
    ..lineTo(374, 0)
    ..lineTo(400, 0);

  /// Everything in the city that stays still, drawn once.
  late final ui.Picture _city = _recordCity();

  ui.Picture _recordCity() {
    const y = horizon;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..translate(0, y);
    canvas
      ..drawPath(
        _skyline,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _c.building,
          ).createShader(const Rect.fromLTWH(0, -140, 390, 140)),
      )
      ..drawPath(
        _skyline,
        _stroke(3, 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5),
      )
      ..drawPath(_skyline, _stroke(1.5, 1));
    final detail = Path()
      ..moveTo(46, -62)
      ..lineTo(58, 0)
      ..moveTo(88, -46)
      ..lineTo(96, 0)
      ..moveTo(165, -72)
      ..lineTo(225, -72);
    for (var i = -2; i <= 2; i++) {
      final x = _mid + i * 19;
      detail
        ..moveTo(x - 6, 0)
        ..lineTo(x - 6, -20)
        ..quadraticBezierTo(x - 6, -30, x, -35)
        ..quadraticBezierTo(x + 6, -30, x + 6, -20)
        ..lineTo(x + 6, 0);
    }
    canvas
      ..drawPath(detail, _stroke(0.9, 0.45))
      // The crescent on the dome.
      ..drawArc(
        Rect.fromCircle(center: const Offset(_mid, -134), radius: 4.5),
        0.9,
        4.7,
        false,
        _stroke(1.4, 1, _c.light),
      );
    return recorder.endRecording();
  }

  static const _windowX = <double>[
    130,
    130,
    195,
    176,
    214,
    287,
    293,
    305,
    309,
    305,
    362,
    368,
    334,
    334,
    334, //
  ];
  static const _windowY = <double>[
    60, 95, 24, 24, 24, 14, 24, 14, 26, 40, 12, 28, 40, 70, 100, //
  ];

  /// [reveal]: how much of it shows, from the landing place outwards.
  void _paintCity(Canvas canvas, double t, double reveal) {
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(
          _mid - 215 * reveal,
          0,
          _mid + 215 * reveal,
          horizon + 10,
        ),
      )
      ..drawPicture(_city);
    for (var i = 0; i < _windowX.length; i++) {
      final alpha = 0.35 + 0.5 * math.sin(t * 1.3 + i * 2).abs();
      canvas.drawRect(
        Rect.fromLTWH(_windowX[i] - 1, horizon - _windowY[i], 2, 2.6),
        Paint()..color = _c.window.withValues(alpha: alpha),
      );
    }
    canvas.restore();
  }

  void _paintFelucca(Canvas canvas, double t) {
    final alpha = part(t, 3.4, 4.6);
    if (alpha <= 0) return;
    final sail = Path()
      ..moveTo(0, -4)
      ..quadraticBezierTo(-26, -32, 9, -78)
      ..quadraticBezierTo(20, -34, 20, -6)
      ..close();
    final hull = Path()
      ..moveTo(-32, 0)
      ..quadraticBezierTo(0, 15, 34, -2)
      ..quadraticBezierTo(0, 3, -32, 0)
      ..close();
    canvas
      ..save()
      ..translate(318 - t * 9, 650 + math.sin(t * 1.6) * 1.5)
      ..rotate(math.sin(t * 1.3) * 0.02)
      ..drawPath(sail, Paint()..color = _c.sail.withValues(alpha: alpha))
      ..drawPath(sail, _stroke(0.8, 0.6 * alpha))
      ..drawPath(hull, Paint()..color = _c.hull.withValues(alpha: alpha))
      ..drawPath(hull, _stroke(1.2, alpha))
      ..restore();
  }

  /// The plane's way down to the river.
  static Offset _way(double u) {
    const p = [Offset(-40, 330), Offset(30, 40), Offset(470, 70)];
    const end = Offset(_mid, horizon - 4);
    final v = 1 - u;
    return p[0] * (v * v * v) +
        p[1] * (3 * v * v * u) +
        p[2] * (3 * v * u * u) +
        end * (u * u * u);
  }

  static final _plane = Path()
    ..moveTo(24, 0)
    ..quadraticBezierTo(20, -3.4, 13, -3.4)
    ..lineTo(5, -3.4)
    ..lineTo(-6, -20)
    ..lineTo(-10.5, -20)
    ..lineTo(-5, -3.4)
    ..lineTo(-14, -3)
    ..lineTo(-19, -9)
    ..lineTo(-22.5, -9)
    ..lineTo(-20, 0)
    ..lineTo(-22.5, 9)
    ..lineTo(-19, 9)
    ..lineTo(-14, 3)
    ..lineTo(-5, 3.4)
    ..lineTo(-10.5, 20)
    ..lineTo(-6, 20)
    ..lineTo(5, 3.4)
    ..lineTo(13, 3.4)
    ..quadraticBezierTo(20, 3.4, 24, 0)
    ..close();

  void _paintFlight(Canvas canvas, double t) {
    final u = part(t, 0.35, 2.8, Curves.easeInOut);
    final trail = 1 - part(t, 2.9, 4, Curves.easeInOut);
    if (trail > 0) {
      final dot = Paint();
      for (var i = 0; i < 70; i++) {
        final v = i / 70;
        if (v > u - 0.02) break;
        canvas.drawCircle(
          _way(v),
          1.7 - 0.8 * v,
          dot
            ..color = _c.light.withValues(
              alpha: trail * (0.25 + 0.65 * v / math.max(u, 0.01)),
            ),
        );
      }
    }
    if (u > 0 && u < 1) {
      final alpha = part(u, 0, 0.06) * (1 - part(u, 0.96, 1));
      final size = 1.45 - 1.11 * Curves.easeInOut.transform(u);
      canvas
        ..save()
        ..translate(_way(u).dx, _way(u).dy)
        ..rotate((_way(math.min(1, u + 0.01)) - _way(u - 0.01)).direction)
        ..scale(size)
        ..drawPath(
          _plane,
          Paint()
            ..color = _c.light.withValues(alpha: 0.5 * alpha)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
        )
        ..drawPath(_plane, Paint()..color = _c.light.withValues(alpha: alpha))
        ..restore();
    }
    // It touches the water.
    for (var i = 0; i < 3; i++) {
      final r = part(t, 2.72 + i * 0.22, 4.2 + i * 0.22);
      if (r <= 0 || r >= 1) continue;
      canvas.drawOval(
        Rect.fromCenter(
          center: const Offset(_mid, horizon),
          width: r * 380,
          height: r * 92,
        ),
        _stroke(1.6, 0.8 * (1 - r), _c.light),
      );
    }
    _glow(
      canvas,
      120 * part(t, 2.7, 3.1) + 1,
      _c.dawn,
      0.9 * part(t, 2.7, 2.95) * (1 - part(t, 3, 4.2)),
    );
  }

  @override
  bool shouldRepaint(JourneyPainter old) =>
      old.scale != scale || old.gy != gy || old._c != _c;
}
