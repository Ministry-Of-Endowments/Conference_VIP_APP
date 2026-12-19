import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'car_request_screen.dart';
import 'car_tracking_screen.dart';

/// Figma "23 · طلباتي · غامق".
class MyRequestsScreen extends StatelessWidget {
  const MyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: Stack(
        children: [
          // Figma lattice 320 at (190, -120): hangs off the top-start corner.
          const PositionedDirectional(
            start: -120,
            top: -120,
            child: IgnorePointer(
              child: LatticeBackground(size: 320, opacity: 0.6),
            ),
          ),
          SafeArea(
            child: Column(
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
                              _Inset(
                                child: FadeSlideIn(
                                  child: SizedBox(
                                    height: 18,
                                    child: Text(
                                      l.myReqSection,
                                      style: body(
                                        size: 12,
                                        weight: FontWeight.w800,
                                        color: VipColors.goldText,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              _Inset(
                                child: FadeSlideIn(
                                  delay: const Duration(milliseconds: 60),
                                  child: SizedBox(
                                    height: 58,
                                    child: Text(
                                      l.myReqTitle,
                                      style: display(size: 30),
                                    ),
                                  ),
                                ),
                              ),
                              const FadeSlideIn(
                                delay: Duration(milliseconds: 120),
                                child: _Stats(),
                              ),
                              const SizedBox(height: 16),
                              FadeSlideIn(
                                delay: const Duration(milliseconds: 180),
                                child: PressScale(
                                  scale: 0.98,
                                  onTap: () => Navigator.of(
                                    context,
                                  ).push(vipRoute(const CarTrackingScreen())),
                                  child: const _ActiveRequest(),
                                ),
                              ),
                              const SizedBox(height: 18),
                              _Inset(
                                child: FadeSlideIn(
                                  delay: const Duration(milliseconds: 240),
                                  child: SizedBox(
                                    height: 24,
                                    child: Text(
                                      l.myReqPast,
                                      style: body(
                                        size: 13,
                                        weight: FontWeight.w800,
                                        color: VipColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              FadeSlideIn(
                                delay: const Duration(milliseconds: 300),
                                child: _PastRequest(
                                  no: localDigits(1029),
                                  title: l.myReqFromVenue(Persona.hotel),
                                  when: l.myReqPast1When,
                                  onTap: () => showVipToast(
                                    context,
                                    l.myReqCompletedToast(localDigits(1029)),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              FadeSlideIn(
                                delay: const Duration(milliseconds: 360),
                                child: _PastRequest(
                                  no: localDigits(1018),
                                  title: l.myReqFromAirport(Persona.hotel),
                                  when: l.myReqPast2When,
                                  onTap: () => showVipToast(
                                    context,
                                    l.myReqCompletedToast(localDigits(1018)),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              const SizedBox(height: 24),
                              FadeSlideIn(
                                delay: const Duration(milliseconds: 420),
                                child: GoldButton(
                                  label: l.myReqNewCar,
                                  icon: 'a_car_ink',
                                  onTap: () => Navigator.of(context)
                                      .push(vipRoute(const CarRequestScreen())),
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
        ],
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

/// Three stats in thirds (centres at 1/6, 1/2, 5/6 as in Figma), numbers
/// counting up on entry.
class _Stats extends StatelessWidget {
  const _Stats();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget stat(int value, String label, Color color) => Expanded(
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.toDouble()),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => SizedBox(
              height: 40,
              child: Text(
                localDigits(v.round()),
                style: display(size: 30, color: color),
              ),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: body(size: 11, color: VipColors.textTertiary),
          ),
        ],
      ),
    );
    Widget rule() => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(width: 1, height: 40, color: VipColors.borderDefault),
    );
    return SizedBox(
      height: 60,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          stat(3, l.myReqStatTotal, VipColors.textPrimary),
          rule(),
          stat(1, l.myReqStatActive, VipColors.goldText),
          rule(),
          stat(2, l.myReqStatDone, VipColors.textSecondary),
        ],
      ),
    );
  }
}

/// Active request card 358×232 (positions inside the 1px border).
class _ActiveRequest extends StatelessWidget {
  const _ActiveRequest();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      height: 232,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: VipColors.surfaceHighlight,
        borderRadius: BorderRadius.circular(22),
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
      child: Stack(
        children: [
          const PositionedDirectional(
            end: -45,
            top: 39,
            child: IgnorePointer(
              child: LatticeBackground(size: 150, opacity: 0.6),
            ),
          ),
          PositionedDirectional(
            start: 15,
            top: 17,
            child: Text(
              l.myReqActiveNo(localDigits(1030)),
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
              label: l.myReqOnTheWay,
              color: VipColors.successTint,
              textColor: VipColors.success,
            ),
          ),
          PositionedDirectional(
            start: 13,
            top: 57,
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: VipColors.gold,
                shape: BoxShape.circle,
              ),
            ),
          ),
          PositionedDirectional(
            start: 17,
            top: 71,
            child: Container(
              width: 2,
              height: 42,
              color: VipColors.borderStrong,
            ),
          ),
          PositionedDirectional(
            start: 13,
            top: 117,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: VipColors.gold, width: 2),
              ),
            ),
          ),
          for (final (top, text, strong) in [
            (49.0, l.carReqFrom, false),
            (65.0, l.carReqHotelEntrance(Persona.hotel), true),
            (109.0, l.carReqTo, false),
            (125.0, l.carReqVenueGate, true),
          ])
            PositionedDirectional(
              start: 35,
              top: top,
              child: Text(
                text,
                style: strong
                    ? body(size: 14, weight: FontWeight.w800)
                    : body(size: 11, color: VipColors.textTertiary),
              ),
            ),
          const Positioned(left: 15, right: 15, top: 161, child: _Progress()),
          PositionedDirectional(
            start: 15,
            end: 15,
            top: 205,
            child: Text(
              l.myReqLastUpdate(localDigits('14:42')),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 10, color: VipColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

/// Three status segments (7 apart) that fill in turn; the current one
/// ("on the way") keeps a light sweeping across it.
class _Progress extends StatefulWidget {
  const _Progress();

  @override
  State<_Progress> createState() => _ProgressState();
}

class _ProgressState extends State<_Progress> with TickerProviderStateMixin {
  late final AnimationController _fill = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      _fill.forward().whenComplete(() {
        if (mounted) _sweep.repeat();
      });
    });
  }

  @override
  void dispose() {
    _fill.dispose();
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // The sweep runs toward the end edge: right to left in Arabic.
    final dir = Directionality.of(context) == TextDirection.rtl ? 1.0 : -1.0;
    return AnimatedBuilder(
      animation: Listenable.merge([_fill, _sweep]),
      builder: (context, _) {
        final t = _fill.value;
        double seg(double a, double b) =>
            Curves.easeOutCubic.transform(((t - a) / (b - a)).clamp(0.0, 1.0));
        return Row(
          children: [
            _segment(
              fill: seg(0, 0.5),
              label: l.myReqStepAssigned,
              dir: dir,
              style: body(size: 11, color: VipColors.textSecondary),
            ),
            const SizedBox(width: 7),
            _segment(
              fill: seg(0.5, 1),
              sweep: _sweep.isAnimating ? _sweep.value : null,
              label: l.myReqStepOnWay,
              dir: dir,
              style: body(
                size: 11,
                weight: FontWeight.w800,
                color: VipColors.goldAccent,
              ),
            ),
            const SizedBox(width: 7),
            _segment(
              fill: 0,
              label: l.myReqStepArrived,
              dir: dir,
              style: body(size: 11, color: VipColors.textMuted),
            ),
          ],
        );
      },
    );
  }

  Widget _segment({
    required double fill,
    required String label,
    required TextStyle style,
    required double dir,
    double? sweep,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 4,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: VipColors.borderStrong,
              borderRadius: BorderRadius.circular(2),
            ),
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: fill,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: sweep == null ? VipColors.gold : null,
                  gradient: sweep == null
                      ? null
                      : LinearGradient(
                          // Moves from start to end, the direction of travel.
                          begin: Alignment(dir * (1.5 - sweep * 3 + 0.5), 0),
                          end: Alignment(dir * (1.5 - sweep * 3 - 0.5), 0),
                          colors: const [
                            VipColors.gold,
                            VipColors.cream,
                            VipColors.gold,
                          ],
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ],
      ),
    );
  }
}

class _PastRequest extends StatelessWidget {
  const _PastRequest({
    required this.no,
    required this.title,
    required this.when,
    required this.onTap,
  });

  final String no;
  final String title;
  final String when;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 74,
        decoration: BoxDecoration(
          color: VipColors.surfaceCard,
          borderRadius: BorderRadius.circular(18),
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
          children: [
            PositionedDirectional(
              end: 15,
              top: 13,
              child: Text(
                no,
                style: display(
                  size: 24,
                  color: AppTheme.isLight
                      ? VipColors.goldText
                      : VipColors.goldA(0.55),
                ),
              ),
            ),
            PositionedDirectional(
              start: 15,
              end: 90,
              top: 15,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: body(size: 13, weight: FontWeight.w700),
              ),
            ),
            PositionedDirectional(
              start: 15,
              top: 39,
              child: Text(
                when,
                style: body(size: 11, color: VipColors.textTertiary),
              ),
            ),
            PositionedDirectional(
              end: 15,
              top: 45,
              child: Container(
                height: 20,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: VipColors.goldFill(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  context.l10n.myReqDone,
                  style: body(
                    size: 11,
                    weight: FontWeight.w800,
                    color: VipColors.textMuted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
