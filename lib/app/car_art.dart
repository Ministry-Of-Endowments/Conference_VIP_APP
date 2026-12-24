import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../api/session.dart';
import 'theme.dart';

/// Paint for the car's colour as the API names it (Arabic or English), or
/// null when the name is not known.
Color? carPaint(AssignedCar car) {
  final name = '${car.colorEn} ${car.colorAr}'.toLowerCase();
  for (final (words, color) in _paints) {
    if (words.any((w) => _has(name, w))) return color;
  }
  return null;
}

/// Whole words in English, so "business" is not a bus; any part in Arabic,
/// where endings and «ال» vary.
bool _has(String text, String word) => word.codeUnitAt(0) < 128
    ? RegExp('\\b$word\\b').hasMatch(text)
    : text.contains(word);

// First match wins, so "navy blue" comes before "blue".
const _paints = [
  (['navy', 'كحل'], Color(0xFF1E2F5C)),
  (['black', 'أسود', 'اسود', 'سوداء'], Color(0xFF1B1E25)),
  (['white', 'pearl', 'أبيض', 'ابيض', 'بيضاء'], Color(0xFFEDEFF2)),
  (['silver', 'فضي', 'فضى'], Color(0xFFB9BFC8)),
  (['gray', 'grey', 'رماد', 'رصاص'], Color(0xFF6E7681)),
  (['maroon', 'burgundy', 'نبيت', 'خمري', 'عناب'], Color(0xFF6A1B2B)),
  (['red', 'أحمر', 'احمر', 'حمراء'], Color(0xFFB3261E)),
  (['blue', 'أزرق', 'ازرق', 'زرقاء'], Color(0xFF2B5FA8)),
  (['green', 'أخضر', 'اخضر', 'خضراء'], Color(0xFF2F6B4A)),
  (['brown', 'بني', 'بنى'], Color(0xFF6B4A32)),
  (['beige', 'champagne', 'بيج'], Color(0xFFD3C3A1)),
  (['gold', 'ذهبي', 'ذهبى'], Color(0xFFBFA056)),
  (['orange', 'برتقال'], Color(0xFFD9662B)),
  (['yellow', 'أصفر', 'اصفر', 'صفراء'], Color(0xFFE0B93A)),
];

/// Whether the car is drawn tall, as an SUV or a van, and not as a sedan.
bool isTallCar(AssignedCar car) {
  final type = '${car.typeEn} ${car.typeAr}'.toLowerCase();
  return const [
    'suv', 'jeep', 'van', '4x4', 'crossover', 'bus', //
    'جيب', 'دفع رباعي', 'فان', 'باص',
  ].any((w) => _has(type, w));
}

/// The guest's car from the side, in its own colour. It faces the way the
/// language reads. [travel] is how far it still has to drive, in widths of
/// the car: the wheels turn with it. [lights] and [sheen] go from 0 to 1.
class CarArt extends StatelessWidget {
  const CarArt({
    super.key,
    required this.car,
    required this.width,
    this.travel = 0,
    this.lights = 0,
    this.sheen = 0,
    this.pitch = 0,
  });

  final AssignedCar car;
  final double width;
  final double travel;
  final double lights;
  final double sheen;

  /// Nose-down lean while braking, in radians.
  final double pitch;

  @override
  Widget build(BuildContext context) {
    return Transform.flip(
      flipX: Directionality.of(context) == TextDirection.ltr,
      child: CustomPaint(
        size: Size(width, width * _CarPainter.size.height / 300),
        painter: _CarPainter(
          paint: carPaint(car) ?? const Color(0xFF9A9385),
          tall: isTallCar(car),
          light: AppTheme.isLight,
          travel: travel,
          lights: lights,
          sheen: sheen,
          pitch: pitch,
        ),
      ),
    );
  }
}

/// Drawn on a 300×112 sheet, facing left.
class _CarPainter extends CustomPainter {
  _CarPainter({
    required Color paint,
    required this.tall,
    required this.light,
    required this.travel,
    required this.lights,
    required this.sheen,
    required this.pitch,
  }) : base = paint;

  static const size = Size(300, 112);
  static const _front = Offset(66, 86);
  static const _rear = Offset(236, 86);
  static const _wheel = 18.5;

  final Color base;
  final bool tall;
  final bool light;
  final double travel;
  final double lights;
  final double sheen;
  final double pitch;

  static Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

  /// The body with both wheel arches cut out.
  Path _body() {
    final p = Path()..moveTo(12, 84);
    p.cubicTo(5, 82, 6, 74, 7, 68);
    if (tall) {
      p
        ..cubicTo(8, 56, 14, 51, 26, 48)
        ..cubicTo(46, 43, 66, 41, 82, 40)
        ..cubicTo(94, 28, 106, 14, 120, 10)
        ..cubicTo(156, 5, 214, 5, 254, 10)
        ..cubicTo(266, 14, 276, 32, 281, 46);
    } else {
      p
        ..cubicTo(9, 58, 18, 54, 30, 51)
        ..cubicTo(52, 46, 70, 44, 86, 43)
        ..cubicTo(104, 32, 122, 20, 142, 17)
        ..cubicTo(164, 14, 188, 15, 204, 20)
        ..cubicTo(222, 27, 236, 38, 246, 43)
        ..cubicTo(262, 44, 274, 45, 284, 47);
    }
    p
      ..cubicTo(291, 52, 293, 62, 293, 70)
      ..cubicTo(293, 80, 290, 84, 284, 85)
      ..lineTo(_rear.dx + 22, 88)
      ..arcToPoint(
        Offset(_rear.dx - 22, 88),
        radius: const Radius.circular(22),
        clockwise: false,
      )
      ..lineTo(_front.dx + 22, 88)
      ..arcToPoint(
        Offset(_front.dx - 22, 87),
        radius: const Radius.circular(22),
        clockwise: false,
      )
      ..close();
    return p;
  }

  Path _glass() => tall
      ? (Path()
          ..moveTo(94, 40)
          ..cubicTo(104, 28, 113, 18, 124, 15)
          ..cubicTo(158, 11, 212, 11, 250, 15)
          ..cubicTo(259, 20, 266, 31, 270, 41)
          ..close())
      : (Path()
          ..moveTo(98, 43)
          ..cubicTo(112, 33, 126, 24, 144, 21.5)
          ..cubicTo(164, 19, 186, 20, 201, 24.5)
          ..cubicTo(215, 30, 226, 37, 234, 43)
          ..close());

  @override
  void paint(Canvas canvas, Size s) {
    canvas.scale(s.width / size.width);
    // The ground shadow stays level while the body leans.
    canvas.drawOval(
      const Rect.fromLTRB(16, 98, 286, 109),
      Paint()
        ..color = const Color(0xFF0A1222).withValues(alpha: light ? .28 : .6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    if (lights > 0) _beam(canvas);

    canvas.save();
    canvas.translate(_front.dx, _front.dy);
    canvas.rotate(-pitch);
    canvas.translate(-_front.dx, -_front.dy);
    _shell(canvas);
    canvas.restore();

    for (final hub in [_front, _rear]) {
      _drawWheel(canvas, hub);
    }
  }

  void _beam(Canvas canvas) {
    const from = Offset(12, 61);
    canvas.drawPath(
      Path()
        ..moveTo(from.dx, from.dy - 3)
        ..lineTo(-62, 46)
        ..lineTo(-62, 100)
        ..lineTo(from.dx, from.dy + 4)
        ..close(),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [
            const Color(0xFFFFE9A8).withValues(alpha: .75 * lights),
            const Color(0x00FFE9A8),
          ],
        ).createShader(const Rect.fromLTRB(-62, 46, 12, 100))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
  }

  void _shell(Canvas canvas) {
    final body = _body();
    final bounds = const Rect.fromLTRB(0, 8, 300, 90);
    // Dark wells behind the wheels.
    for (final hub in [_front, _rear]) {
      canvas.drawCircle(hub, 22, Paint()..color = const Color(0xFF0B0D12));
    }
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _mix(base, Colors.white, .38),
            _mix(base, Colors.white, .1),
            base,
            _mix(base, Colors.black, .42),
          ],
          stops: const [0, .42, .6, 1],
        ).createShader(bounds),
    );

    canvas.save();
    canvas.clipPath(body);
    // Light along the shoulder, and the shade under the crease.
    canvas.drawPath(
      Path()
        ..moveTo(10, 60)
        ..cubicTo(80, 50, 200, 49, 292, 55),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = Colors.white.withValues(alpha: .34)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
    );
    canvas.drawPath(
      Path()
        ..moveTo(88, 75)
        ..cubicTo(130, 72, 180, 72, 214, 75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white.withValues(alpha: .16),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 82, 300, 90),
      Paint()..color = const Color(0xFF0B0D12).withValues(alpha: .55),
    );
    canvas.restore();

    _windows(canvas);
    _details(canvas);

    if (sheen > 0 && sheen < 1) {
      canvas.save();
      canvas.clipPath(body);
      // Slanted, and clear at both edges so it has no hard line.
      canvas.skew(-.35, 0);
      final band = Rect.fromLTWH(-60 + 420 * sheen, 0, 72, 100);
      canvas.drawRect(
        band,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: .4),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(band),
      );
      canvas.restore();
    }

    // A fine edge keeps a dark car readable on the dark card.
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .9
        ..color = light
            ? _mix(base, Colors.black, .5).withValues(alpha: .55)
            : VipColors.goldA(.6),
    );
  }

  void _windows(Canvas canvas) {
    final glass = _glass();
    canvas.drawPath(
      glass,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5E7390), Color(0xFF1B2638), Color(0xFF111824)],
          stops: [0, .5, 1],
        ).createShader(glass.getBounds()),
    );
    canvas.save();
    canvas.clipPath(glass);
    canvas.drawPath(
      Path()
        ..moveTo(128, 10)
        ..lineTo(146, 10)
        ..lineTo(126, 48)
        ..lineTo(108, 48)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: .16),
    );
    // Pillars.
    final pillar = Paint()
      ..color = _mix(base, Colors.black, .35)
      ..strokeWidth = 4;
    canvas.drawLine(const Offset(163, 8), const Offset(166, 46), pillar);
    canvas.drawLine(
      Offset(tall ? 222 : 206, 8),
      Offset(tall ? 230 : 216, 46),
      pillar,
    );
    canvas.restore();
    // Gold trim, as on the conference's cards.
    canvas.drawPath(
      glass,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = VipColors.gold,
    );
  }

  void _details(Canvas canvas) {
    final seam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9
      ..color = Colors.black.withValues(alpha: .38);
    canvas.drawPath(
      Path()
        ..moveTo(98, 45)
        ..cubicTo(94, 58, 96, 72, 100, 83)
        ..moveTo(166, 45)
        ..lineTo(167, 83)
        ..moveTo(218, 45)
        ..cubicTo(220, 54, 216, 61, 211, 68),
      seam,
    );
    final chrome = Paint()
      ..color = VipColors.gold
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(150, 57), const Offset(160, 57), chrome);
    canvas.drawLine(const Offset(202, 57), const Offset(211, 57), chrome);
    // Mirror.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(98, 36, 11, 7),
        const Radius.circular(3),
      ),
      Paint()..color = _mix(base, Colors.black, .2),
    );
    // Headlight, brighter while the lights are on.
    final head = Path()
      ..moveTo(10, 60)
      ..cubicTo(18, 56, 28, 54, 37, 54)
      ..cubicTo(34, 60, 22, 64, 9.5, 65)
      ..close();
    if (lights > 0) {
      canvas.drawPath(
        head,
        Paint()
          ..color = const Color(0xFFFFE9A8).withValues(alpha: lights)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
    }
    canvas.drawPath(
      head,
      Paint()
        ..color = _mix(
          const Color(0xFFD5DEE8),
          const Color(0xFFFFF6D6),
          lights,
        ),
    );
    canvas.drawPath(head, seam);
    // Tail light.
    canvas.drawPath(
      Path()
        ..moveTo(291, 56)
        ..cubicTo(284, 54, 276, 54, 269, 56)
        ..cubicTo(275, 62, 284, 64, 293, 64)
        ..close(),
      Paint()
        ..color = _mix(
          const Color(0xFF9E2318),
          const Color(0xFFFF4A34),
          lights,
        ),
    );
    // Grille edge.
    canvas.drawLine(const Offset(9, 72), const Offset(20, 71), chrome);
  }

  void _drawWheel(Canvas canvas, Offset hub) {
    canvas.save();
    canvas.translate(hub.dx, hub.dy);
    canvas.drawCircle(
      Offset.zero,
      _wheel,
      Paint()..color = const Color(0xFF14161B),
    );
    canvas.drawCircle(
      Offset.zero,
      13,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF5B616B), Color(0xFF2A2E36)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 13)),
    );
    // Rolls without slipping: the distance over the radius.
    canvas.rotate(travel * size.width / _wheel);
    final spoke = Paint()
      ..color = const Color(0xFFD9DDE3)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 5; i++) {
      final a = i * math.pi * 2 / 5;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(d * 3, d * 11.4, spoke);
    }
    canvas.restore();
    canvas.drawCircle(
      hub,
      13,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFFD9DDE3),
    );
    canvas.drawCircle(hub, 3, Paint()..color = VipColors.gold);
  }

  @override
  bool shouldRepaint(_CarPainter old) =>
      old.base != base ||
      old.tall != tall ||
      old.light != light ||
      old.travel != travel ||
      old.lights != lights ||
      old.sheen != sheen ||
      old.pitch != pitch;
}
