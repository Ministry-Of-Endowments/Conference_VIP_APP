import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../app/dial.dart';
import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';

/// Figma "06 · تتبع السيارة · غامق". The car drives along the dashed route
/// towards the hotel; the route behind it fades.
class CarTrackingScreen extends StatelessWidget {
  const CarTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            VipTopBar(title: l.carTrackTitle),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const FadeSlideIn(child: _MapCard()),
                          const SizedBox(height: 12),
                          const FadeSlideIn(
                            delay: Duration(milliseconds: 60),
                            child: _EtaCard(),
                          ),
                          const SizedBox(height: 14),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 120),
                            child: _DriverCard(
                              onCall: () => callDriver(context),
                              onChat: () => showVipToast(
                                context,
                                l.myCarChatOpened,
                                icon: 'chat',
                              ),
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(height: 24),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 180),
                            child: _OutlineButton(
                              label: l.carTrackShareSpot,
                              icon: 'send',
                              onTap: () =>
                                  showVipToast(context, l.carTrackShared),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

BoxShadow get _shadow => BoxShadow(
  color: VipColors.shadow,
  blurRadius: 24,
  spreadRadius: -6,
  offset: const Offset(0, 8),
);

/// Route in map coordinates (outer edge of the 358×330 map): from the hotel
/// pin at (80, 70) down to the car at (290, 270), as in the Figma route vector.
/// The map is geography, so it is drawn the same in both languages.
Path _routePath() => Path()
  ..moveTo(80, 70)
  ..cubicTo(120, 100, 150, 155, 200, 160)
  ..cubicTo(255, 168, 255, 230, 290, 270);

class _MapCard extends StatefulWidget {
  const _MapCard();

  @override
  State<_MapCard> createState() => _MapCardState();
}

class _MapCardState extends State<_MapCard> with TickerProviderStateMixin {
  // One trip: drive for 85% of the cycle, then fade back to the start.
  late final AnimationController _trip = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 11),
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();
  late final PathMetric _metric = _routePath().computeMetrics().first;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (mounted) _trip.repeat();
    });
  }

  @override
  void dispose() {
    _trip.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 330,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: VipColors.bgInset,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [_shadow],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: VipColors.borderSubtle),
      ),
      child: AnimatedBuilder(
        animation: Listenable.merge([_trip, _pulse]),
        builder: (context, _) {
          final t = _trip.value;
          final drive = Curves.easeInOutSine.transform((t / 0.85).clamp(0, 1));
          // Fraction of the route still ahead of the car (1 = at the start).
          final ahead = 1 - 0.86 * drive;
          final fade = t < 0.85 ? 1.0 : 1 - ((t - 0.85) / 0.15);
          final pos = _metric
              .getTangentForOffset(_metric.length * ahead)!
              .position;
          final p = _pulse.value;
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _MapPainter(metric: _metric, ahead: ahead),
                ),
              ),
              Positioned(
                left: pos.dx - 18,
                top: pos.dy - 18,
                child: Opacity(
                  opacity: fade.clamp(0.0, 1.0),
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        // Pulse ring expanding out of the halo.
                        Transform.scale(
                          scale: 1 + 0.7 * p,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: VipColors.goldA(0.25 * (1 - p)),
                            ),
                          ),
                        ),
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: VipColors.goldA(0.35),
                          ),
                        ),
                        Container(
                          width: 20,
                          height: 20,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: VipColors.gold,
                          ),
                          child: const VipIcon('a_car_ink', size: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 62,
                top: 48,
                child: Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: VipColors.success,
                    shape: BoxShape.circle,
                  ),
                  child: const VipIcon('pin', size: 18, color: Colors.white),
                ),
              ),
              Positioned(
                left: 110,
                top: 52,
                child: Container(
                  height: 24,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: VipColors.surfaceCard,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    Persona.hotel.isEmpty
                        ? context.l10n.homeStay
                        : Persona.hotel,
                    style: body(size: 11, weight: FontWeight.w800),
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

/// Grid every 40 down / 45 across, then the dashed route: gold ahead of the
/// car, faint behind it.
class _MapPainter extends CustomPainter {
  _MapPainter({required this.metric, required this.ahead});

  final PathMetric metric;
  final double ahead;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = VipColors.borderSubtle
      ..strokeWidth = 1;
    for (double y = 0.5; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    for (double x = 0.5; x < size.width; x += 45) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }

    final split = metric.length * ahead;
    final aheadPaint = Paint()
      ..color = VipColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final behind = Paint()
      ..color = VipColors.goldA(0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    const dash = 6.0, gap = 6.0;
    for (double d = 0; d < metric.length; d += dash + gap) {
      final end = math.min(d + dash, metric.length);
      canvas.drawPath(
        metric.extractPath(d, end),
        d < split ? aheadPaint : behind,
      );
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.ahead != ahead;
}

class _EtaCard extends StatefulWidget {
  const _EtaCard();

  @override
  State<_EtaCard> createState() => _EtaCardState();
}

class _EtaCardState extends State<_EtaCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 250), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      height: 160,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: VipColors.surfaceHighlight,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: VipColors.goldA(0.35)),
        boxShadow: [_shadow],
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: 15,
            top: 19,
            width: 96,
            height: 96,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, child) => CustomPaint(
                painter: _ArcPainter(
                  progress: 0.7 * Curves.easeOutCubic.transform(_c.value),
                ),
                child: child,
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 16,
                    child: Text(
                      localDigits(6),
                      textAlign: TextAlign.center,
                      style: display(size: 36, color: VipColors.goldText),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 62,
                    child: Text(
                      l.carTrackMinutes(6),
                      textAlign: TextAlign.center,
                      style: body(size: 10, color: VipColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            start: 15,
            top: 17,
            child: GoldChip(
              label: l.carTrackOnTheWay,
              color: VipColors.successTint,
              textColor: VipColors.success,
            ),
          ),
          PositionedDirectional(
            start: 15,
            top: 51,
            child: Text(
              l.carTrackArrives(localDigits('14:51')),
              style: display(size: 24),
            ),
          ),
          PositionedDirectional(
            start: 15,
            end: 121,
            top: 87,
            child: Text(
              l.carTrackDistance,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 12, color: VipColors.textTertiary),
            ),
          ),
          Positioned(
            left: 15,
            right: 15,
            top: 123,
            child: Container(height: 1, color: VipColors.borderSubtle),
          ),
          PositionedDirectional(
            start: 15,
            top: 131,
            child: Text(
              l.carTrackManualNote,
              style: body(size: 10, color: VipColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 6.72;
    final r = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawArc(
      r,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = VipColors.goldA(0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    canvas.drawArc(
      r,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      Paint()
        ..color = VipColors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.progress != progress;
}

class _DriverCard extends StatelessWidget {
  const _DriverCard({required this.onCall, required this.onChat});

  final VoidCallback onCall;
  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 128,
      decoration: BoxDecoration(
        color: VipColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: VipColors.borderSubtle),
        boxShadow: [_shadow],
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            start: 15,
            top: 15,
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: VipColors.goldFill(0.08),
                shape: BoxShape.circle,
                border: Border.all(color: VipColors.goldA(0.45)),
              ),
              child: Text(
                Persona.driverInitial,
                style: display(size: 17.6, color: VipColors.goldAccent),
              ),
            ),
          ),
          PositionedDirectional(
            start: 67,
            end: 110,
            top: 13,
            child: Text(
              Persona.driver,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 14, weight: FontWeight.w800),
            ),
          ),
          PositionedDirectional(
            start: 67,
            end: 110,
            top: 35,
            child: Text(
              context.l10n.myCarDriverRole,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 11, color: VipColors.textTertiary),
            ),
          ),
          PositionedDirectional(
            end: 15,
            top: 15,
            child: _RoundButton(
              icon: 'a_phone_ink',
              color: VipColors.action,
              onTap: onCall,
            ),
          ),
          PositionedDirectional(
            end: 61,
            top: 15,
            child: _RoundButton(
              icon: 'chat',
              color: VipColors.goldA(0.16),
              onTap: onChat,
            ),
          ),
          PositionedDirectional(
            start: 15,
            end: 15,
            top: 70,
            child: Divider(
              height: 1,
              thickness: 1,
              color: VipColors.borderSubtle,
            ),
          ),
          PositionedDirectional(
            start: 15,
            end: 15,
            top: 80,
            height: 36.3,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    Persona.carModel,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: body(
                      size: 12,
                      weight: FontWeight.w700,
                      color: VipColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                CarPlate(Persona.plate, width: 132),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scale: 0.9,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: VipIcon(icon, size: 20),
      ),
    );
  }
}

/// Secondary Figma button: 54 tall, 1px strong border, accent label + icon.
class _OutlineButton extends StatelessWidget {
  const _OutlineButton({required this.label, required this.icon, this.onTap});

  final String label;
  final String icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: VipColors.borderStrong),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: body(
                  size: 16,
                  weight: FontWeight.w800,
                  color: VipColors.goldAccent,
                ),
              ),
              const SizedBox(width: 8),
              VipIcon(icon, size: 18, color: VipColors.goldAccent),
            ],
          ),
        ),
      ),
    );
  }
}
