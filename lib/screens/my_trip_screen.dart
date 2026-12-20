import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'my_car_screen.dart';
import 'stay_screen.dart';

/// Figma "14 · رحلتي · غامق" (node 12:352).
class MyTripScreen extends StatelessWidget {
  const MyTripScreen({super.key});

  static const _step = Duration(milliseconds: 60);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Figma lattice: x −120, y −100, 320 square.
            const PositionedDirectional(
              end: -120,
              top: -100,
              child: LatticeBackground(size: 320, opacity: 0.5),
            ),
            Column(
              children: [
                const VipTopBar(),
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
                              FadeSlideIn(
                                child: _Inset(
                                  child: SizedBox(
                                    height: 18,
                                    child: Text(
                                      context.l10n.tripEyebrow,
                                      style: body(
                                        size: 12,
                                        weight: FontWeight.w800,
                                        color: VipColors.goldText,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              FadeSlideIn(
                                delay: _step,
                                child: _Inset(
                                  child: SizedBox(
                                    height: 58,
                                    child: Text(
                                      context.l10n.tripTitle,
                                      style: display(size: 30),
                                    ),
                                  ),
                                ),
                              ),
                              // y 140 boarding pass (300 tall).
                              FadeSlideIn(
                                delay: _step * 2,
                                child: const _BoardingPass(),
                              ),
                              const SizedBox(height: 20),
                              // y 460 heading, timeline at y 484.
                              FadeSlideIn(
                                delay: _step * 3,
                                child: _Inset(
                                  child: SizedBox(
                                    height: 24,
                                    child: Text(
                                      context.l10n.tripOnArrival,
                                      style: body(
                                        size: 13,
                                        weight: FontWeight.w800,
                                        color: VipColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              _ArrivalTimeline(
                                delay: _step * 4,
                                onCar: () =>
                                    Navigator.of(context)
                                        .push(vipRoute(const MyCarScreen())),
                                onHotel: () =>
                                    Navigator.of(context)
                                        .push(vipRoute(const StayScreen())),
                              ),
                              const Spacer(),
                              const SizedBox(height: 24),
                              FadeSlideIn(
                                delay: _step * 8,
                                child: _OutlineButton(
                                  label: context.l10n.tripBoardingPdf,
                                  icon: 'b_download',
                                  onTap: () => showVipToast(
                                    context,
                                    context.l10n.tripPdfSaved,
                                  ),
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
          ],
        ),
      ),
    );
  }
}

/// Headings sit 20 from the screen edge (4 more than the 16 content inset).
class _Inset extends StatelessWidget {
  const _Inset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: child);
}

/// Boarding pass (Figma 358×300). On entry the plane flies along the dashed
/// arc from the departure city to its resting spot at the top, and a soft
/// scan line sweeps the barcode.
class _BoardingPass extends StatefulWidget {
  const _BoardingPass();

  @override
  State<_BoardingPass> createState() => _BoardingPassState();
}

class _BoardingPassState extends State<_BoardingPass>
    with TickerProviderStateMixin {
  late final AnimationController _fly = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  late final AnimationController _scan = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..repeat();

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _fly.forward();
    });
  }

  @override
  void dispose() {
    _fly.dispose();
    _scan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Positions are inside the 1px border (Figma values minus 1).
    return Container(
      height: 300,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: VipColors.surfaceHighlight,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: VipColors.goldA(0.35)),
        boxShadow: [
          BoxShadow(
            color: VipColors.shadow,
            blurRadius: 24,
            spreadRadius: -6,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final l10n = context.l10n;
          final cx = box.maxWidth / 2;
          // The departure city sits at the start side: the right in Arabic,
          // the left in English. The plane's path and tilt mirror with it.
          final rtl = Directionality.of(context) == TextDirection.rtl;
          final side = rtl ? 1.0 : -1.0;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              PositionedDirectional(
                start: 15,
                top: 17,
                child: Text(
                  l10n.tripAirline(Persona.flightNo),
                  style: body(
                    size: 12,
                    weight: FontWeight.w700,
                    color: VipColors.textTertiary,
                  ),
                ),
              ),
              PositionedDirectional(
                end: 15,
                top: 15,
                child: GoldChip(
                  label: l10n.tripConfirmed,
                  color: VipColors.successTint,
                  textColor: VipColors.success,
                ),
              ),
              PositionedDirectional(
                start: 15,
                top: 47,
                child: Text('CMN', style: display(size: 40, height: 1.2)),
              ),
              PositionedDirectional(
                start: 15,
                top: 97,
                child: Text(
                  Persona.flightFrom,
                  style: body(size: 12, color: VipColors.textTertiary),
                ),
              ),
              PositionedDirectional(
                end: 15,
                top: 47,
                child: Text(
                  'CAI',
                  style: display(
                    size: 40,
                    color: VipColors.goldText,
                    height: 1.2,
                  ),
                ),
              ),
              PositionedDirectional(
                end: 15,
                top: 97,
                child: Text(
                  l10n.tripCairo,
                  style: body(size: 12, color: VipColors.textTertiary),
                ),
              ),
              // Dashed arc 142×25 centred at y 54.
              Positioned(
                left: cx - 71.5,
                top: 53,
                child: const VipIcon('b_arc', width: 143, height: 26),
              ),
              // Plane follows the arc: t = 1 at the departure end, 0 at the top.
              AnimatedBuilder(
                animation: _fly,
                builder: (context, child) {
                  final t = 1 - Curves.easeInOutCubic.transform(_fly.value);
                  final x = cx + side * 71 * t;
                  final y = 51 + 24.25 * t * t;
                  final tilt = side * math.atan2(48.5 * t, 71) * 0.6;
                  return Positioned(
                    left: x - 14,
                    top: y - 14,
                    child: Opacity(
                      opacity: _fly.value.clamp(0.0, 0.2) * 5,
                      child: Transform.rotate(angle: tilt, child: child),
                    ),
                  );
                },
                child: Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: VipColors.gold,
                    shape: BoxShape.circle,
                  ),
                  child: Transform.flip(
                    flipX: !rtl,
                    child: const VipIcon('b_plane', size: 16),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 75,
                child: Text(
                  l10n.tripDuration,
                  textAlign: TextAlign.center,
                  style: body(
                    size: 10,
                    weight: FontWeight.w700,
                    color: VipColors.textSecondary,
                  ),
                ),
              ),
              // Perforation with a notch on each side.
              Positioned(
                left: 17,
                right: 17,
                top: 129,
                child: CustomPaint(
                  size: const Size(double.infinity, 1),
                  painter: _DashPainter(),
                ),
              ),
              const Positioned(left: -13, top: 117, child: _Notch()),
              const Positioned(right: -13, top: 117, child: _Notch()),
              _Fact(
                start: 15,
                top: 147,
                label: l10n.tripDeparture,
                value: l10n.tripDepartureTime,
              ),
              _Fact(
                start: 129,
                top: 147,
                label: l10n.tripArrival,
                value: l10n.tripArrivalTime,
              ),
              _Fact(
                start: 243,
                top: 147,
                label: l10n.tripDate,
                value: Persona.checkIn,
              ),
              _Fact(
                start: 15,
                top: 199,
                label: l10n.tripSeat,
                value: localDigits('2A'),
              ),
              _Fact(
                start: 129,
                top: 199,
                label: l10n.tripClass,
                value: l10n.tripBusiness,
              ),
              _Fact(start: 243, top: 199, label: l10n.tripGate, value: '—'),
              Positioned(
                left: 15,
                right: 15,
                top: 251,
                height: 32,
                child: AnimatedBuilder(
                  animation: _scan,
                  builder: (context, _) => CustomPaint(
                    painter: _BarcodePainter(scan: _scan.value, rtl: rtl),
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

class _Notch extends StatelessWidget {
  const _Notch();

  @override
  Widget build(BuildContext context) => Container(
    width: 24,
    height: 24,
    decoration: BoxDecoration(color: VipColors.bgBase, shape: BoxShape.circle),
  );
}

/// Label 16 above its value (Figma label y, value y + 16).
class _Fact extends StatelessWidget {
  const _Fact({
    required this.start,
    required this.top,
    required this.label,
    required this.value,
  });

  /// Distance from the start edge (the right in Arabic, as in Figma).
  final double start;
  final double top;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return PositionedDirectional(
      start: start,
      top: top,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 16,
            child: Text(
              label,
              style: body(size: 10, color: VipColors.textTertiary),
            ),
          ),
          Text(value, style: body(size: 13, weight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = VipColors.borderStrong
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 6) {
      canvas.drawLine(
        Offset(x, 0.5),
        Offset(math.min(x + 3, size.width), 0.5),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => false;
}

/// Figma barcode: bars every 5.4 with widths 3,2,1,3,1,2 repeating.
class _BarcodePainter extends CustomPainter {
  _BarcodePainter({required this.scan, required this.rtl});

  final double scan;

  /// The scan line runs from the start side to the end side.
  final bool rtl;

  static const _widths = [3.0, 2.0, 1.0, 3.0, 1.0, 2.0];

  @override
  void paint(Canvas canvas, Size size) {
    final bar = Paint()..color = VipColors.goldA(0.45);
    var i = 0;
    for (double x = 0; x + 3 <= size.width; x += 5.4, i++) {
      canvas.drawRect(Rect.fromLTWH(x, 0, _widths[i % 6], size.height), bar);
    }
    // Scan line crosses during the first half of each loop.
    final p = (scan / 0.5).clamp(0.0, 1.0);
    if (p > 0 && p < 1) {
      final x = size.width * (rtl ? 1 - p : p);
      final glow = Rect.fromLTWH(x - 18, -3, 36, size.height + 6);
      final light = AppTheme.isLight;
      final glowColor = light ? VipColors.gold : VipColors.goldAccent;
      // Fading through transparent black would leave a grey smudge on light.
      final edge = light ? glowColor.withValues(alpha: 0) : Colors.transparent;
      canvas.drawRect(
        glow,
        Paint()
          ..shader = LinearGradient(
            colors: [edge, glowColor.withValues(alpha: 0.35), edge],
          ).createShader(glow),
      );
    }
  }

  @override
  bool shouldRepaint(_BarcodePainter old) => old.scan != scan || old.rtl != rtl;
}

/// Arrival steps (Figma "arrival timeline", rail 11 from the start edge).
/// The first step is the active one: its node pulses and the gold rail
/// grows down to it on entry.
class _ArrivalTimeline extends StatefulWidget {
  const _ArrivalTimeline({
    required this.delay,
    required this.onCar,
    required this.onHotel,
  });

  final Duration delay;
  final VoidCallback onCar;
  final VoidCallback onHotel;

  @override
  State<_ArrivalTimeline> createState() => _ArrivalTimelineState();
}

class _ArrivalTimelineState extends State<_ArrivalTimeline>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.delay;
    const step = Duration(milliseconds: 60);
    return SizedBox(
      height: 182,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Rail: x 345 (11 from the start edge), y 10, 170 tall.
          PositionedDirectional(
            start: 11,
            top: 10,
            width: 2,
            height: 170,
            child: ColoredBox(color: VipColors.borderStrong),
          ),
          PositionedDirectional(
            start: 11,
            top: 10,
            width: 2,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 58),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, h, _) => Container(
                height: h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [VipColors.gold, VipColors.goldA(0)],
                  ),
                ),
              ),
            ),
          ),
          FadeSlideIn(
            delay: d,
            child: _Step(
              top: 0,
              active: true,
              pulse: _pulse,
              icon: 'b_user_dark',
              title: context.l10n.tripStepVip,
              sub: context.l10n.tripStepVipSub,
              time: context.l10n.tripArrivalTime,
              onTap: () => showVipToast(
                context,
                context.l10n.tripStepVipToast,
                icon: 'user_gold',
              ),
            ),
          ),
          FadeSlideIn(
            delay: d + step,
            child: _Step(
              top: 68,
              icon: 'b_car_sm',
              title: context.l10n.tripStepCar,
              sub: context.l10n.tripStepCarSub(Persona.plate, Persona.driver),
              time: context.l10n.tripStepCarTime,
              onTap: widget.onCar,
            ),
          ),
          FadeSlideIn(
            delay: d + step * 2,
            child: _Step(
              top: 136,
              icon: 'b_hotel_sm',
              title: context.l10n.tripStepCheckIn,
              sub: context.l10n.tripStepCheckInSub(Persona.hotel),
              time: context.l10n.tripStepCheckInTime,
              onTap: widget.onHotel,
            ),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.top,
    required this.icon,
    required this.title,
    required this.sub,
    required this.time,
    this.active = false,
    this.pulse,
    this.onTap,
  });

  final double top;
  final String icon;
  final String title;
  final String sub;
  final String time;
  final bool active;
  final Animation<double>? pulse;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final node = Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? VipColors.gold : VipColors.bgBase,
        shape: BoxShape.circle,
        border: active ? null : Border.all(color: VipColors.borderStrong),
      ),
      child: VipIcon(icon, size: 14),
    );
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: PressScale(
        onTap: onTap,
        scale: 0.98,
        child: SizedBox(
          height: 46,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              PositionedDirectional(
                start: 0,
                top: 0,
                child: active && pulse != null
                    ? AnimatedBuilder(
                        animation: pulse!,
                        builder: (context, child) {
                          final p = pulse!.value;
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              Transform.scale(
                                scale: 1 + 0.7 * p,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: VipColors.gold.withValues(
                                      alpha: 0.3 * (1 - p),
                                    ),
                                  ),
                                ),
                              ),
                              child!,
                            ],
                          );
                        },
                        child: node,
                      )
                    : node,
              ),
              PositionedDirectional(
                start: 36,
                end: 56,
                top: 0,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 14, weight: FontWeight.w800),
                ),
              ),
              PositionedDirectional(
                start: 36,
                end: 56,
                top: 22,
                child: Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 11, color: VipColors.textTertiary),
                ),
              ),
              PositionedDirectional(
                end: 0,
                top: 2,
                child: Text(
                  time,
                  style: body(
                    size: 11,
                    weight: FontWeight.w700,
                    color: active ? VipColors.goldAccent : VipColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Secondary 54-tall outlined button (Figma "Button" secondary variant).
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
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: VipColors.borderStrong),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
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
            VipIcon(icon, size: 18),
          ],
        ),
      ),
    );
  }
}
