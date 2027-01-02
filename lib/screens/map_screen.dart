import 'package:flutter/material.dart';

import '../api/seats.dart';
import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'seat_widgets.dart';

/// A sketch of the venue, with the guest's own seat written under it. The
/// server does not say where a seat or a gate is, so the sketch marks neither.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with LoadsSeats<MapScreen> {
  int _tab = 0;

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
                                        ? const _FloorPlan(
                                            key: ValueKey('plan'),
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
                                child: _MySeats(
                                  onRetry: seatFailed ? loadSeats : null,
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
  const _FloorPlan({super.key});

  static const double _w = 332;
  static const double _h = 330;

  @override
  Widget build(BuildContext context) {
    // The floor plan is a physical place: it keeps the same layout in both
    // languages; only its labels are translated.
    final l = context.l10n;
    return FittedBox(
      // Whole on a narrow phone too.
      fit: BoxFit.scaleDown,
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
              // Main hall with seat grid (10 x 5).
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
                            child: Container(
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
              _Room(left: 17, top: 207, w: 130, h: 100, label: l.mapVipHall),
              _Room(left: 167, top: 207, w: 144, h: 100, label: l.mapLounge),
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
  });

  final double left;
  final double top;
  final double w;
  final double h;
  final String label;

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

/// The guest's seats, or that there is none yet.
class _MySeats extends StatelessWidget {
  const _MySeats({required this.onRetry});

  /// Set when they could not load.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ValueListenableBuilder(
      valueListenable: SeatService.current,
      builder: (context, seats, _) {
        // Still loading.
        if (seats == null && onRetry == null) return const SizedBox.shrink();
        if (seats == null || seats.isEmpty) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: seats == null ? onRetry : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                seats == null ? l.ticketSeatFailed : l.ticketSeatNone,
                textAlign: TextAlign.center,
                style: body(
                  size: 13,
                  weight: FontWeight.w700,
                  color: VipColors.textSecondary,
                ),
              ),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                l.mapYourSeat,
                style: body(
                  size: 13,
                  weight: FontWeight.w800,
                  color: VipColors.textSecondary,
                ),
              ),
            ),
            for (final s in seats) ...[const SizedBox(height: 8), SeatCard(s)],
          ],
        );
      },
    );
  }
}
