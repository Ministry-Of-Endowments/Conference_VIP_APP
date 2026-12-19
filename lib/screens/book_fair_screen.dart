import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'map_screen.dart';

/// Figma "15 · معرض الكتاب · غامق" (node 12:406).
class BookFairScreen extends StatefulWidget {
  const BookFairScreen({super.key});

  @override
  State<BookFairScreen> createState() => _BookFairScreenState();
}

class _BookFairScreenState extends State<BookFairScreen> {
  int _active = 0;
  bool _confirmed = false;

  static List<(String, String, String)> _steps(AppLocalizations l) => [
    (l.fairStep1Title, l.fairStep1Sub, localDigits('4:30')),
    (l.fairStep2Title, l.fairStep2Sub, localDigits('4:45')),
    (l.fairStep3Title, l.fairStep3Sub, localDigits('5:30')),
    (l.fairStep4Title, l.fairStep4Sub, localDigits('6:15')),
  ];

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final steps = _steps(l);
    // Spacing follows Figma 15: eyebrow y 64, title y 82, hero y 140,
    // program heading y 340, program y 364, gift y 566, buttons y 766.
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const VipTopBar(),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        2,
                        16,
                        24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Heading(
                            child: FadeSlideIn(
                              child: SizedBox(
                                height: 18,
                                child: Text(
                                  l.fairEyebrow,
                                  style: body(
                                    size: 12,
                                    weight: FontWeight.w800,
                                    color: VipColors.goldText,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          _Heading(
                            child: FadeSlideIn(
                              delay: const Duration(milliseconds: 60),
                              child: SizedBox(
                                height: 58,
                                child: Text(
                                  l.fairTitle,
                                  style: display(size: 30),
                                ),
                              ),
                            ),
                          ),
                          const FadeSlideIn(
                            delay: Duration(milliseconds: 120),
                            child: _Hero(),
                          ),
                          const SizedBox(height: 20),
                          _Heading(
                            child: FadeSlideIn(
                              delay: const Duration(milliseconds: 180),
                              child: SizedBox(
                                height: 24,
                                child: Text(
                                  l.fairProgramHeading,
                                  style: body(
                                    size: 13,
                                    weight: FontWeight.w800,
                                    color: VipColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 190,
                            child: Stack(
                              children: [
                                // Rail 11 from the right, 160 tall; the gold part
                                // follows the selected step.
                                PositionedDirectional(
                                  start: 11,
                                  top: 8,
                                  child: Container(
                                    width: 2,
                                    height: 160,
                                    color: VipColors.borderStrong,
                                  ),
                                ),
                                PositionedDirectional(
                                  start: 11,
                                  top: 8,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 450),
                                    curve: Curves.easeOutCubic,
                                    width: 2,
                                    height: 48.0 * _active,
                                    color: VipColors.gold,
                                  ),
                                ),
                                for (var i = 0; i < steps.length; i++)
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    top: 48.0 * i,
                                    height: i == 3 ? 46 : 48,
                                    child: FadeSlideIn(
                                      delay: Duration(
                                        milliseconds: 240 + 60 * i,
                                      ),
                                      child: _Step(
                                        title: steps[i].$1,
                                        sub: steps[i].$2,
                                        time: steps[i].$3,
                                        active: i == _active,
                                        done: i < _active,
                                        onTap: () =>
                                            setState(() => _active = i),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 480),
                            child: PressScale(
                              scale: 0.98,
                              onTap: () =>
                                  showVipToast(context, l.fairGiftToast),
                              child: const _GiftCard(),
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(height: 24),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 540),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 240,
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 300),
                                    child: _confirmed
                                        ? const _ConfirmedPill(
                                            key: ValueKey('done'),
                                          )
                                        : KeyedSubtree(
                                            key: const ValueKey('btn'),
                                            child: GoldButton(
                                              label: l.fairConfirm,
                                              icon: 'c_check_ink',
                                              onTap: () {
                                                setState(
                                                  () => _confirmed = true,
                                                );
                                                showVipToast(
                                                  context,
                                                  l.fairConfirmedToast,
                                                );
                                              },
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 110,
                                  child: _OutlineButton(
                                    label: l.fairMap,
                                    icon: 'c_map',
                                    onTap: () =>
                                        Navigator.of(context)
                                            .push(vipRoute(const MapScreen())),
                                  ),
                                ),
                              ],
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

/// Figma "hero": 358×180 highlight card with a shelf of books on the end side
/// and the date tile 16 from the start edge (card-inner values).
class _Hero extends StatelessWidget {
  const _Hero();

  // (end, top, width, height, colour alpha) from Figma (left edge in Arabic),
  // minus the 1px border.
  static const _books = [
    (22.0, 44.0, 18.0, 110.0, 1.0),
    (42.0, 64.0, 14.0, 90.0, 0.35),
    (58.0, 30.0, 22.0, 124.0, 0.16),
    (82.0, 54.0, 16.0, 100.0, 1.0),
    (100.0, 38.0, 20.0, 116.0, 0.35),
    (138.0, 24.0, 24.0, 130.0, 1.0),
    (164.0, 50.0, 18.0, 104.0, 0.35),
    (184.0, 58.0, 16.0, 96.0, 0.16),
  ];

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SizedBox(
      height: 180,
      child: VipCard(
        radius: 26,
        color: VipColors.surfaceHighlight,
        borderColor: VipColors.goldA(0.35),
        child: Stack(
          children: [
            for (var i = 0; i < _books.length; i++)
              PositionedDirectional(
                end: _books[i].$1,
                top: _books[i].$2,
                child: _GrowBook(
                  delay: 250 + 70 * i,
                  width: _books[i].$3,
                  height: _books[i].$4,
                  color: _books[i].$5 == 1
                      ? VipColors.gold
                      : VipColors.goldA(_books[i].$5),
                ),
              ),
            // The leaning book: 14×84 rotated 12°, centred at (120, 112.5).
            PositionedDirectional(
              end: 113.1,
              top: 70.5,
              child: _GrowBook(
                delay: 600,
                width: 14,
                height: 84,
                color: VipColors.goldA(0.16),
                // Mirrored with the shelf in English.
                lean: (context.isAr ? 12 : -12) * math.pi / 180,
              ),
            ),
            PositionedDirectional(
              start: 16,
              top: 18,
              child: Container(
                width: 86,
                height: 96,
                decoration: BoxDecoration(
                  color: VipColors.bgBase,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: VipColors.goldA(0.55)),
                ),
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Positioned(
                      top: 8,
                      child: Text(
                        l.fairDateMonth,
                        style: body(
                          size: 11,
                          weight: FontWeight.w700,
                          color: VipColors.textTertiary,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 24,
                      child: Text(
                        l.fairDateDay,
                        style: display(size: 36, color: VipColors.goldText),
                      ),
                    ),
                    Positioned(
                      top: 70,
                      child: Text(
                        l.fairDateWeekday,
                        style: body(size: 10, color: VipColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              start: 16,
              top: 128,
              child: Text(
                l.fairHeroTimePlace,
                style: body(
                  size: 12,
                  weight: FontWeight.w700,
                  color: VipColors.textSecondary,
                ),
              ),
            ),
            PositionedDirectional(
              start: 16,
              top: 148,
              child: Text(
                l.fairHeroTitle,
                style: body(size: 13, weight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A book spine that rises from the shelf on entry.
class _GrowBook extends StatelessWidget {
  const _GrowBook({
    required this.delay,
    required this.width,
    required this.height,
    required this.color,
    this.lean = 0,
  });

  final int delay;
  final double width;
  final double height;
  final Color color;
  final double lean;

  @override
  Widget build(BuildContext context) {
    final total = 500 + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      builder: (context, v, child) {
        final t = Curves.easeOutBack.transform(
          ((v * total - delay) / 500).clamp(0.0, 1.0),
        );
        return Transform.rotate(
          angle: lean * t.clamp(0.0, 1.0),
          child: Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.diagonal3Values(1, t, 1),
            child: child,
          ),
        );
      },
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}

/// One program row: node 6 from the start edge, text 32, time on the end side.
class _Step extends StatelessWidget {
  const _Step({
    required this.title,
    required this.sub,
    required this.time,
    required this.active,
    required this.done,
    required this.onTap,
  });

  final String title;
  final String sub;
  final String time;
  final bool active;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lit = active || done;
    return PressScale(
      onTap: onTap,
      scale: 0.98,
      child: Stack(
        children: [
          PositionedDirectional(
            start: 6,
            top: 4,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: lit ? VipColors.gold : VipColors.bgBase,
                border: Border.all(
                  color: lit ? VipColors.gold : VipColors.borderStrong,
                ),
                boxShadow: [
                  if (active)
                    BoxShadow(color: VipColors.goldA(0.5), blurRadius: 8),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            start: 32,
            end: 44,
            top: 0,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 13, weight: FontWeight.w800),
            ),
          ),
          PositionedDirectional(
            start: 32,
            end: 44,
            top: 20,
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
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: display(
                size: 14,
                color: active ? VipColors.goldText : VipColors.textMuted,
              ),
              child: Text(time),
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma "gift": 96-tall gold-tint card with a navy gift book 24 from the end
/// edge (left in Arabic).
class _GiftCard extends StatefulWidget {
  const _GiftCard();

  @override
  State<_GiftCard> createState() => _GiftCardState();
}

class _GiftCardState extends State<_GiftCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: VipCard(
        radius: 20,
        color: VipColors.goldFill(0.08),
        borderColor: VipColors.goldA(0.35),
        child: Stack(
          children: [
            PositionedDirectional(
              start: 16,
              top: 16,
              child: Text(
                context.l10n.fairGiftTitle,
                style: body(
                  size: 13,
                  weight: FontWeight.w800,
                  color: VipColors.goldText,
                ),
              ),
            ),
            PositionedDirectional(
              start: 16,
              top: 38,
              width: 240,
              child: Text(
                context.l10n.fairGiftDesc,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: body(
                  size: 12,
                  color: VipColors.textSecondary,
                  height: 1.55,
                ),
              ),
            ),
            PositionedDirectional(
              end: 24,
              top: 16,
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, child) {
                  final t = Curves.easeInOut.transform(_c.value);
                  return Transform.translate(
                    offset: Offset(0, -2 * t),
                    child: Transform.rotate(
                      angle: (-3 + 6 * t) * math.pi / 180,
                      child: child,
                    ),
                  );
                },
                child: Container(
                  width: 44,
                  height: 60,
                  decoration: BoxDecoration(
                    color: VipColors.navy,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        child: Container(
                          width: 5,
                          color: VipColors.goldA(0.35),
                        ),
                      ),
                      for (final y in const [10.0, 14.0, 44.0, 48.0])
                        Positioned(
                          left: 10,
                          top: y,
                          child: Container(
                            width: 28,
                            height: 1,
                            color: VipColors.goldA(0.55),
                          ),
                        ),
                    ],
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
        padding: const EdgeInsets.symmetric(horizontal: 12),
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
              VipIcon(icon, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfirmedPill extends StatelessWidget {
  const _ConfirmedPill({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: VipColors.goldFill(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: VipColors.goldA(0.45)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.fairConfirmed,
              style: body(
                size: 16,
                weight: FontWeight.w800,
                color: VipColors.goldAccent,
              ),
            ),
            const SizedBox(width: 8),
            const VipIcon('check', size: 18),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: child);
}
