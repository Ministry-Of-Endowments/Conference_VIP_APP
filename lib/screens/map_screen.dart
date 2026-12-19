import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  int _tab = 0;

  late final AnimationController _gate = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  late final AnimationController _seat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _gate.dispose();
    _seat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tabs = [l.mapTabVenue, l.mapTabHotel, l.mapTabExhibition];
    return Scaffold(
      body: VipHeaderBand(
        child: Stack(
          children: [
            // Figma Motif/Lattice: 380 square at x 100, y 480.
            const PositionedDirectional(
              end: 100,
              top: 480,
              child: IgnorePointer(child: LatticeBackground(size: 380)),
            ),
            Column(
              children: [
                VipTopBar(title: l.mapTitle, accentBack: true),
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
                                child: _Tabs(
                                  labels: tabs,
                                  selected: _tab,
                                  onSelect: (i) => setState(() => _tab = i),
                                ),
                              ),
                              const SizedBox(height: 12),
                              FadeSlideIn(
                                delay: const Duration(milliseconds: 120),
                                child: VipCard(
                                  radius: 24,
                                  padding: const EdgeInsets.all(11),
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 350),
                                    child: _tab == 0
                                        ? KeyedSubtree(
                                            key: const ValueKey('plan'),
                                            child: _FloorPlan(
                                              gate: _gate,
                                              seat: _seat,
                                            ),
                                          )
                                        : SizedBox(
                                            key: const ValueKey('soon'),
                                            height: 330,
                                            child: Center(
                                              child: Text(
                                                l.mapComingSoon,
                                                style: TextStyle(
                                                  color: VipColors.textMuted,
                                                ),
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              FadeSlideIn(
                                delay: const Duration(milliseconds: 200),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _LegendRow(
                                      color: VipColors.orange,
                                      square: true,
                                      text: l.mapYourSeat(
                                        localDigits(3),
                                        localDigits(12),
                                      ),
                                    ),
                                    _LegendRow(
                                      color: VipColors.gold,
                                      square: false,
                                      text: l.mapVipGate(localDigits(2)),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              const SizedBox(height: 24),
                              FadeSlideIn(
                                delay: const Duration(milliseconds: 260),
                                child: GoldButton(
                                  label: l.mapDirections,
                                  icon: 'directions',
                                  onTap: () {},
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

class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.labels,
    required this.selected,
    required this.onSelect,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: VipColors.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: VipColors.shadow,
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Gold pill slides between tabs.
          AnimatedAlign(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            alignment: _alignFor(selected),
            child: FractionallySizedBox(
              widthFactor: 1 / labels.length,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: VipColors.action,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(
                  child: PressScale(
                    onTap: () => onSelect(i),
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 250),
                        style: body(
                          size: 13,
                          weight: selected == i
                              ? FontWeight.w800
                              : FontWeight.w700,
                          color: selected == i
                              ? VipColors.onAction
                              : VipColors.textSecondary,
                        ),
                        child: Text(labels[i]),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // Index 0 sits at the start edge (right in Arabic).
  AlignmentDirectional _alignFor(int i) {
    final n = labels.length;
    final x = -1 + (2 * i / (n - 1));
    return AlignmentDirectional(x, 0);
  }
}

class _FloorPlan extends StatelessWidget {
  const _FloorPlan({required this.gate, required this.seat});

  final Animation<double> gate;
  final Animation<double> seat;

  static const double _w = 332;
  static const double _h = 330;

  @override
  Widget build(BuildContext context) {
    // The floor plan is a physical place: it keeps the same layout in both
    // languages; only its labels are translated.
    final l = context.l10n;
    return Center(
      child: SizedBox(
        width: _w,
        height: _h,
        child: Container(
          decoration: BoxDecoration(
            color: VipColors.bgBase,
            border: Border.all(color: VipColors.borderDefault),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Main hall with seat grid (10 x 5). Seat at row 2, col 0 is
              // the guest's seat.
              Positioned(
                left: 17,
                top: 17,
                width: 200,
                height: 170,
                child: Container(
                  decoration: BoxDecoration(
                    color: VipColors.goldFill(0.12),
                    border: Border.all(color: VipColors.gold, width: 1.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 15,
                        left: 0,
                        right: 0,
                        child: Text(
                          l.mapMainHall,
                          textAlign: TextAlign.center,
                          style: body(
                            size: 13,
                            weight: FontWeight.w800,
                            color: VipColors.goldAccent,
                          ),
                        ),
                      ),
                      for (var r = 0; r < 5; r++)
                        for (var c = 0; c < 10; c++)
                          Positioned(
                            left: 17 + c * 16,
                            top: 57 + r * 16,
                            child: (r == 2 && c == 0)
                                ? AnimatedBuilder(
                                    animation: seat,
                                    builder: (context, _) => Transform.scale(
                                      scale: 1 + 0.25 * seat.value,
                                      child: Container(
                                        width: 10,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: VipColors.orange,
                                          borderRadius: BorderRadius.circular(
                                            2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: VipColors.orange
                                                  .withValues(
                                                    alpha: 0.6 * seat.value,
                                                  ),
                                              blurRadius: 8,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  )
                                : Container(
                                    width: 10,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: VipColors.borderStrong,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                          ),
                    ],
                  ),
                ),
              ),
              _Room(
                left: 237,
                top: 17,
                w: 74,
                h: 80,
                label: l.mapHall(localDigits(1)),
              ),
              _Room(
                left: 237,
                top: 107,
                w: 74,
                h: 80,
                label: l.mapHall(localDigits(2)),
              ),
              _Room(
                left: 17,
                top: 207,
                w: 130,
                h: 100,
                label: l.mapVipHall,
                vip: true,
              ),
              _Room(left: 167, top: 207, w: 144, h: 100, label: l.mapLounge),
              // Entrance path and pulsing gate marker.
              Positioned(
                left: 158,
                top: 309,
                width: 2,
                height: 19,
                child: Container(color: VipColors.gold),
              ),
              Positioned(
                left: 153,
                top: 297,
                width: 12,
                height: 12,
                child: AnimatedBuilder(
                  animation: gate,
                  builder: (context, _) => Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: -6 * gate.value,
                        top: -6 * gate.value,
                        child: Container(
                          width: 12 + 12 * gate.value,
                          height: 12 + 12 * gate.value,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: VipColors.gold.withValues(
                              alpha: 0.35 * (1 - gate.value),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          color: VipColors.gold,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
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

class _Room extends StatelessWidget {
  const _Room({
    required this.left,
    required this.top,
    required this.w,
    required this.h,
    required this.label,
    this.vip = false,
  });

  final double left;
  final double top;
  final double w;
  final double h;
  final String label;
  final bool vip;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: VipColors.surfaceCard,
          border: Border.all(color: VipColors.borderStrong),
          borderRadius: BorderRadius.circular(10),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: body(
            size: 12,
            weight: FontWeight.w700,
            color: VipColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.square,
    required this.text,
  });

  final Color color;
  final bool square;
  final String text;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 21.5,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: square ? 2 : 1),
            child: Container(
              width: 12,
              height: square ? 10 : 12,
              decoration: BoxDecoration(
                color: color,
                shape: square ? BoxShape.rectangle : BoxShape.circle,
                borderRadius: square ? BorderRadius.circular(2) : null,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(text, style: body(size: 12, color: VipColors.textSecondary)),
        ],
      ),
    );
  }
}
