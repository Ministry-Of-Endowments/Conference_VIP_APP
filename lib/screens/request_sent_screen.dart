import 'package:flutter/material.dart';

import '../api/car_requests.dart';
import '../app/cairo_time.dart';
import '../app/formats.dart';
import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'my_requests_screen.dart';
import 'request_status.dart';

/// Figma "22 · تم إرسال الطلب · غامق". Shown after a car request is confirmed.
class RequestSentScreen extends StatelessWidget {
  const RequestSentScreen({
    super.key,
    required this.request,
    this.now = cairoNow,
  });

  /// The request just sent: its number, trip time and destination show on
  /// the stub.
  final CarRequest request;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            VipTopBar(title: l.reqSentTitle),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      // Figma buttons end at 828: 16 above the frame bottom.
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Lattice 320 at y 58 (4 under the bar's top edge
                          // of content), seal 100 at y 168.
                          SizedBox(
                            height: 330,
                            child: Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.topCenter,
                              children: const [
                                Positioned(
                                  top: -4,
                                  child: IgnorePointer(
                                    child: LatticeBackground(
                                      size: 320,
                                      opacity: 0.6,
                                    ),
                                  ),
                                ),
                                Positioned(top: 106, child: _Seal()),
                              ],
                            ),
                          ),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 360),
                            child: SizedBox(
                              height: 44,
                              child: Text(
                                l.reqSentHeadline,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                style: display(size: 30),
                              ),
                            ),
                          ),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 420),
                            child: SizedBox(
                              height: 60,
                              child: Center(
                                child: SizedBox(
                                  width: 300,
                                  child: Text(
                                    l.reqSentBody,
                                    textAlign: TextAlign.center,
                                    style: body(
                                      size: 13,
                                      color: VipColors.textTertiary,
                                      height: 1.6,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 480),
                            child: _Stub(request: request, now: now()),
                          ),
                          const SizedBox(height: 14),
                          const FadeSlideIn(
                            delay: Duration(milliseconds: 540),
                            child: _Steps(),
                          ),
                          const Spacer(),
                          const SizedBox(height: 12),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 600),
                            child: GoldButton(
                              label: l.reqSentTrack,
                              onTap: () => Navigator.of(context)
                                  .pushReplacement(
                                    vipRoute(MyRequestsScreen(now: now)),
                                  ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 640),
                            child: _OutlineButton(
                              label: l.reqSentBackHome,
                              onTap: () =>
                                  Navigator.of(context)
                                      .popUntil((r) => r.isFirst),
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

/// Seal 100: pops in, the gold core follows, then the check draws itself.
/// Soft rings keep rippling out afterwards.
class _Seal extends StatefulWidget {
  const _Seal();

  @override
  State<_Seal> createState() => _SealState();
}

class _SealState extends State<_Seal> with TickerProviderStateMixin {
  late final AnimationController _in = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  late final AnimationController _ripple = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      _in.forward().whenComplete(() {
        if (mounted) _ripple.repeat();
      });
    });
  }

  @override
  void dispose() {
    _in.dispose();
    _ripple.dispose();
    super.dispose();
  }

  double _seg(double t, double a, double b) =>
      ((t - a) / (b - a)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      height: 100,
      child: AnimatedBuilder(
        animation: Listenable.merge([_in, _ripple]),
        builder: (context, _) {
          final t = _in.value;
          final seal = Curves.easeOutBack.transform(_seg(t, 0, 0.45));
          final core = Curves.easeOutBack.transform(_seg(t, 0.25, 0.65));
          final check = Curves.easeInOutCubic.transform(_seg(t, 0.6, 1));
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              for (final shift in const [0.0, 0.5])
                if (_ripple.isAnimating)
                  Builder(
                    builder: (context) {
                      final r = (_ripple.value + shift) % 1;
                      return Transform.scale(
                        scale: 1 + 0.5 * r,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: VipColors.goldA(0.4 * (1 - r)),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              Transform.scale(
                scale: seal,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: VipColors.surfaceHighlight,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: VipColors.goldA(0.55),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              Transform.scale(
                scale: core,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: VipColors.gold,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              SizedBox(
                width: 32,
                height: 32,
                child: CustomPaint(painter: _CheckPainter(check)),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Figma Icon/check (32): drawn progressively from the short stroke.
class _CheckPainter extends CustomPainter {
  _CheckPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final s = size.width / 32;
    final path = Path()
      ..moveTo(5.333 * s, 16 * s)
      ..lineTo(12 * s, 22.667 * s)
      ..lineTo(26.667 * s, 8 * s);
    final m = path.computeMetrics().first;
    canvas.drawPath(
      m.extractPath(0, m.length * t),
      Paint()
        ..color = VipColors.onAction
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t;
}

/// Ticket stub 358×150 with perforation and side notches; positions are
/// inside the 1px border.
class _Stub extends StatelessWidget {
  const _Stub({required this.request, required this.now});

  final CarRequest request;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      height: 150,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: VipColors.surfaceCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: VipColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: VipColors.shadow,
            blurRadius: 24,
            spreadRadius: -6,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            start: 15,
            top: 15,
            child: Text(
              l.reqSentRequestNo,
              style: body(size: 11, color: VipColors.textTertiary),
            ),
          ),
          PositionedDirectional(
            start: 15,
            top: 29,
            child: Text(
              localDigits(request.number),
              style: display(size: 34, color: VipColors.goldText),
            ),
          ),
          PositionedDirectional(
            end: 15,
            top: 19,
            child: RequestStatusBadge(status: request.status),
          ),
          Positioned(
            left: 17,
            right: 17,
            top: 81,
            height: 1,
            child: CustomPaint(painter: _DashPainter()),
          ),
          for (final left in const [true, false])
            Positioned(
              left: left ? -13 : null,
              right: left ? null : -13,
              top: 69,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: VipColors.bgBase,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          PositionedDirectional(
            start: 15,
            top: 99,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: VipColors.gold,
                shape: BoxShape.circle,
              ),
            ),
          ),
          PositionedDirectional(
            start: 18,
            top: 109,
            child: Container(
              width: 2,
              height: 22,
              color: VipColors.borderStrong,
            ),
          ),
          PositionedDirectional(
            start: 15,
            top: 131,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: VipColors.gold, width: 1.5),
              ),
            ),
          ),
          PositionedDirectional(
            start: 33,
            end: 15,
            top: 94,
            child: Text(
              formatTrip(request, now),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 13, weight: FontWeight.w700),
            ),
          ),
          PositionedDirectional(
            start: 33,
            end: 15,
            top: 125,
            child: Text(
              request.destination,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 13, weight: FontWeight.w700),
            ),
          ),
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
      canvas.drawLine(Offset(x, 0.5), Offset(x + 3, 0.5), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => false;
}

/// Next steps (358×40): three steps centred 58 from each edge and in the
/// middle; the current one glows.
class _Steps extends StatefulWidget {
  const _Steps();

  @override
  State<_Steps> createState() => _StepsState();
}

class _StepsState extends State<_Steps> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final labels = [
      l.reqSentStepReview,
      l.reqSentStepAssign,
      l.reqSentStepNotify,
    ];
    return SizedBox(
      height: 40,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          // Centres measured from the end edge (left in Arabic), so the
          // first step sits at the start and the track mirrors in English.
          final cx = [w - 58, w / 2, 58.0];
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Link from step 1 (r 8) to step 2 (r 7): 4 and 5 gaps.
              PositionedDirectional(
                end: cx[1] + 7 + 5,
                width: (cx[0] - 8 - 4) - (cx[1] + 7 + 5),
                top: 7,
                height: 2,
                child: Container(color: VipColors.goldA(0.35)),
              ),
              PositionedDirectional(
                end: cx[2] + 7 + 5,
                width: (cx[1] - 7 - 5) - (cx[2] + 7 + 5),
                top: 7,
                height: 2,
                child: Container(color: VipColors.borderStrong),
              ),
              PositionedDirectional(
                end: cx[0] - 8,
                top: 0,
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, child) => Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: VipColors.gold,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: VipColors.goldA(0.5 * _c.value),
                          blurRadius: 10,
                          spreadRadius: 2 * _c.value,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              for (final i in const [1, 2])
                PositionedDirectional(
                  end: cx[i] - 7,
                  top: 1,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: VipColors.bgBase,
                      shape: BoxShape.circle,
                      border: Border.all(color: VipColors.borderStrong),
                    ),
                  ),
                ),
              for (var i = 0; i < 3; i++)
                PositionedDirectional(
                  end: cx[i] - 50,
                  width: 100,
                  top: 22,
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: body(
                      size: 11,
                      weight: i == 0 ? FontWeight.w800 : FontWeight.w400,
                      color: i == 0
                          ? VipColors.goldAccent
                          : VipColors.textTertiary,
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

/// Secondary Figma button without icon: 54 tall, 1px strong border.
class _OutlineButton extends StatelessWidget {
  const _OutlineButton({required this.label, this.onTap});

  final String label;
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
        child: Text(
          label,
          style: body(
            size: 16,
            weight: FontWeight.w800,
            color: VipColors.goldAccent,
          ),
        ),
      ),
    );
  }
}
