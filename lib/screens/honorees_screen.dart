import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';

/// Figma "17 · الشخصيات المكرمة · غامق" (node 13:331).
/// Names stay as Figma's placeholders; tapping a card features that honoree.
class HonoreesScreen extends StatefulWidget {
  const HonoreesScreen({super.key});

  @override
  State<HonoreesScreen> createState() => _HonoreesScreenState();
}

class _Honoree {
  const _Honoree(this.letter, this.award, this.name, this.org);

  final String letter;
  final String award;
  final String name;
  final String org;
}

List<_Honoree> _honorees(AppLocalizations l) => [
  _Honoree(
    l.honoree1Letter,
    l.honoreesAwardCreativity,
    l.honoree1Name,
    l.honoree1Org,
  ),
  _Honoree(
    l.honoree2Letter,
    l.honoreesAwardLeadership,
    l.honoree2Name,
    l.honoree2Org,
  ),
  _Honoree(
    l.honoree3Letter,
    l.honoreesAwardHeritage,
    l.honoree3Name,
    l.honoree3Org,
  ),
  _Honoree(
    l.honoree4Letter,
    l.honoreesAwardCreativity,
    l.honoree4Name,
    l.honoree4Org,
  ),
  _Honoree(
    l.honoree5Letter,
    l.honoreesAwardLeadership,
    l.honoree5Name,
    l.honoree5Org,
  ),
  _Honoree(
    l.honoree6Letter,
    l.honoreesAwardHeritage,
    l.honoree6Name,
    l.honoree6Org,
  ),
];

class _HonoreesScreenState extends State<HonoreesScreen> {
  /// -1 = the special honoree shown in Figma's featured card.
  int _featured = -1;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final honorees = _honorees(l);
    // Spacing follows Figma 17: featured y 140 (230 tall), heading y 390,
    // grid from y 414 (173×106 cards, 12 apart).
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const VipTopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 2, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Heading(
                      child: FadeSlideIn(
                        child: SizedBox(
                          height: 18,
                          child: Text(
                            l.honoreesEyebrow,
                            style: body(
                              size: 12,
                              weight: FontWeight.w800,
                              color: VipColors.gold,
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
                            l.honoreesTitle,
                            style: display(size: 30),
                          ),
                        ),
                      ),
                    ),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 120),
                      child: PressScale(
                        scale: 0.98,
                        onTap: () => setState(() => _featured = -1),
                        child: _Featured(index: _featured),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 180),
                      child: _Heading(
                        child: SizedBox(
                          height: 24,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.honoreesListHeading,
                                style: body(
                                  size: 13,
                                  weight: FontWeight.w800,
                                  color: VipColors.textSecondary,
                                ),
                              ),
                              const Spacer(),
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  top: 2,
                                ),
                                child: Text(
                                  l.honoreesCount(12, localDigits(12)),
                                  style: body(
                                    size: 11,
                                    color: VipColors.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    for (var r = 0; r < 3; r++) ...[
                      if (r > 0) const SizedBox(height: 12),
                      Row(
                        children: [
                          for (var c = 0; c < 2; c++) ...[
                            if (c > 0) const SizedBox(width: 12),
                            Expanded(
                              child: FadeSlideIn(
                                delay: Duration(
                                  milliseconds: 240 + 60 * (r * 2 + c),
                                ),
                                child: _HonoreeCard(
                                  data: honorees[r * 2 + c],
                                  selected: _featured == r * 2 + c,
                                  onTap: () =>
                                      setState(() => _featured = r * 2 + c),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma "featured": 230-tall highlight card; arched portrait 32 from the
/// start edge, gold medal below it, text block 172 from the start edge.
class _Featured extends StatelessWidget {
  const _Featured({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final special = index < 0;
    final h = special ? null : _honorees(l)[index];
    final letter = h?.letter ?? l.honoreesSpecialLetter;
    final chip = h?.award ?? l.honoreesSpecialChip;
    final name = h?.name ?? l.honoreesSpecialName;
    final org = h?.org ?? l.honoreesSpecialOrg;
    return SizedBox(
      height: 230,
      child: VipCard(
        radius: 26,
        color: VipColors.surfaceHighlight,
        borderColor: VipColors.goldA(0.35),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: Stack(
            children: [
              const PositionedDirectional(
                start: -60,
                top: -42,
                child: IgnorePointer(child: VipIcon('lattice', size: 240)),
              ),
              PositionedDirectional(
                start: 32,
                top: 28,
                child: Container(
                  width: 120,
                  height: 150,
                  decoration: BoxDecoration(
                    color: VipColors.goldA(0.12),
                    border: Border.all(color: VipColors.goldA(0.55)),
                    borderRadius: const BorderRadiusDirectional.only(
                      topEnd: Radius.circular(60),
                      topStart: Radius.circular(60),
                      bottomEnd: Radius.circular(8),
                      bottomStart: Radius.circular(8),
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Positioned(
                        top: 38,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 320),
                          transitionBuilder: (child, a) => FadeTransition(
                            opacity: a,
                            child: ScaleTransition(
                              scale: Tween(begin: 0.7, end: 1.0).animate(a),
                              child: child,
                            ),
                          ),
                          child: Text(
                            letter,
                            key: ValueKey(letter),
                            style: display(size: 56, color: VipColors.gold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const PositionedDirectional(
                start: 118,
                top: 148,
                child: _Medal(),
              ),
              PositionedDirectional(
                start: 172,
                end: 8,
                top: 28,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position: Tween(
                        begin: Offset(context.isAr ? 0.06 : -0.06, 0),
                        end: Offset.zero,
                      ).animate(a),
                      child: child,
                    ),
                  ),
                  layoutBuilder: (current, previous) => Stack(
                    alignment: AlignmentDirectional.topStart,
                    children: [...previous, ?current],
                  ),
                  child: SizedBox(
                    key: ValueKey(index),
                    height: 190,
                    // Offsets from y 28: name y 64, role y 96, citation y 122.
                    child: Stack(
                      children: [
                        PositionedDirectional(
                          start: 0,
                          top: 0,
                          child: Container(
                            height: 24,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: special
                                  ? VipColors.orange
                                  : VipColors.gold,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              widthFactor: 1,
                              child: Text(
                                chip,
                                style: body(
                                  size: 11,
                                  weight: FontWeight.w800,
                                  color: special ? Colors.white : VipColors.ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          start: 0,
                          end: 0,
                          top: 36,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(name, style: display(size: 20)),
                          ),
                        ),
                        PositionedDirectional(
                          start: 0,
                          end: 0,
                          top: 68,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              org,
                              style: body(
                                size: 12,
                                color: VipColors.textTertiary,
                              ),
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          start: 0,
                          top: 94,
                          width: 160,
                          child: Text(
                            h == null
                                ? l.honoreesSpecialCitation
                                : l.honoreesCitation(h.award),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: body(
                              size: 12,
                              color: VipColors.textSecondary,
                              height: 1.55,
                            ),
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
      ),
    );
  }
}

/// Gold medal with a light glint that sweeps across it every few seconds.
class _Medal extends StatefulWidget {
  const _Medal();

  @override
  State<_Medal> createState() => _MedalState();
}

class _MedalState extends State<_Medal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final p = (_c.value / 0.35).clamp(0.0, 1.0);
        final x = -1.6 + 3.2 * p;
        final wobble = math.sin(p * math.pi) * 0.12;
        return Transform.rotate(
          angle: wobble,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment(x - 0.5, -1),
                end: Alignment(x + 0.5, 1),
                colors: const [
                  VipColors.gold,
                  VipColors.goldAccent,
                  VipColors.gold,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: child,
          ),
        );
      },
      child: const Center(child: VipIcon('c_award', size: 20)),
    );
  }
}

/// Figma "honoree": 173×106 card; arched portrait 14 from the right, name 70,
/// award label 14 from the right at y 76 (inner values).
class _HonoreeCard extends StatelessWidget {
  const _HonoreeCard({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _Honoree data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: SizedBox(
        height: 106,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          decoration: BoxDecoration(
            color: selected
                ? VipColors.surfaceHighlight
                : VipColors.surfaceCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? VipColors.goldA(0.45) : VipColors.borderSubtle,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              PositionedDirectional(
                start: 14,
                top: 12,
                child: Container(
                  width: 44,
                  height: 52,
                  decoration: BoxDecoration(
                    color: VipColors.goldA(0.08),
                    border: Border.all(color: VipColors.goldA(0.45)),
                    borderRadius: const BorderRadiusDirectional.only(
                      topEnd: Radius.circular(22),
                      topStart: Radius.circular(22),
                      bottomEnd: Radius.circular(6),
                      bottomStart: Radius.circular(6),
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Positioned(
                        top: 8,
                        child: Text(
                          data.letter,
                          style: display(size: 22, color: VipColors.goldAccent),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PositionedDirectional(
                start: 66,
                end: 8,
                top: 14,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    data.name,
                    style: body(size: 13, weight: FontWeight.w800),
                  ),
                ),
              ),
              PositionedDirectional(
                start: 66,
                end: 8,
                top: 36,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    data.org,
                    style: body(size: 11, color: VipColors.textTertiary),
                  ),
                ),
              ),
              PositionedDirectional(
                start: 14,
                end: 8,
                top: 76,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    data.award,
                    style: body(
                      size: 10,
                      weight: FontWeight.w700,
                      color: VipColors.gold,
                    ),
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

class _Heading extends StatelessWidget {
  const _Heading({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: child);
}
