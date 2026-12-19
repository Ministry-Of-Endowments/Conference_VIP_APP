import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'my_requests_screen.dart';
import 'request_sent_screen.dart';

class CarRequestScreen extends StatefulWidget {
  const CarRequestScreen({super.key});

  @override
  State<CarRequestScreen> createState() => _CarRequestScreenState();
}

class _CarRequestScreenState extends State<CarRequestScreen> {
  bool _swapped = false;
  int _quickPlace = -1; // Figma shows no quick place selected
  int _when = 0; // 0 = now, 1 = 15 min, 2 = 30 min, 3 = 1 hour, 4 = later
  int _companions = 1; // accompanying guests (shown as "you" + 1)
  bool _sending = false;

  List<String> _places(AppLocalizations l) => [
    l.carReqPlaceVenue,
    l.carReqPlaceBookFair,
    l.carReqPlaceAirport,
  ];
  List<(String, String?)> _whenLabels(AppLocalizations l) => [
    (l.carReqNow, null),
    (localDigits(15), l.carReqMinutes),
    (localDigits(30), l.carReqMinutes),
    (localDigits(1), l.carReqHour),
    (l.carReqLater, null),
  ];

  Future<void> _confirm() async {
    if (_sending) return;
    setState(() => _sending = true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() => _sending = false);
    Navigator.of(context).push(vipRoute(const RequestSentScreen()));
  }

  @override
  Widget build(BuildContext context) {
    // Spacing follows Figma "07 · طلب سيارة · غامق": content 16 from the edges,
    // headings 20; vertical positions are the frame's y values.
    final l = context.l10n;
    final places = _places(l);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            VipTopBar(
              trailing: PressScale(
                onTap: () =>
                    Navigator.of(context)
                        .push(vipRoute(const MyRequestsScreen())),
                child: Container(
                  width: 90,
                  height: 32,
                  padding: const EdgeInsetsDirectional.only(start: 15, end: 13),
                  decoration: BoxDecoration(
                    color: VipColors.action,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VipColors.borderDefault),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            l.carReqMyRequests,
                            style: body(
                              size: 12,
                              weight: FontWeight.w800,
                              color: VipColors.onAction,
                            ),
                          ),
                        ),
                      ),
                      VipIcon('file', size: 18, color: VipColors.onAction),
                    ],
                  ),
                ),
              ),
            ),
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
                          _Heading(
                            child: FadeSlideIn(
                              child: SizedBox(
                                height: 18,
                                child: Text(
                                  l.carReqService,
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
                                  l.carReqWhereTo,
                                  style: display(size: 30),
                                ),
                              ),
                            ),
                          ),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 120),
                            child: _RouteCard(
                              swapped: _swapped,
                              onSwap: () =>
                                  setState(() => _swapped = !_swapped),
                            ),
                          ),
                          const SizedBox(height: 12),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 180),
                            // Shrinks a little on screens narrower than 390.
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Row(
                                children: [
                                  for (var i = 0; i < places.length; i++) ...[
                                    if (i > 0) const SizedBox(width: 8),
                                    _QuickPlace(
                                      label: places[i],
                                      selected: _quickPlace == i,
                                      onTap: () => setState(
                                        () => _quickPlace = _quickPlace == i
                                            ? -1
                                            : i,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _Heading(
                            child: FadeSlideIn(
                              delay: const Duration(milliseconds: 240),
                              child: SizedBox(
                                height: 30,
                                child: Text(
                                  l.carReqWhen,
                                  style: display(size: 18),
                                ),
                              ),
                            ),
                          ),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 280),
                            child: _WhenPicker(
                              labels: _whenLabels(l),
                              selected: _when,
                              onSelect: (i) => setState(() => _when = i),
                            ),
                          ),
                          const SizedBox(height: 20),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 320),
                            child: _Heading(
                              child: SizedBox(
                                height: 30,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l.carReqCompanions,
                                      style: display(size: 18),
                                    ),
                                    const Spacer(),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        l.carReqCompanionsExtra(
                                          localDigits(_companions),
                                        ),
                                        style: body(
                                          size: 12,
                                          weight: FontWeight.w700,
                                          color: VipColors.goldAccent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 360),
                            child: _CompanionStepper(
                              count: _companions,
                              onChanged: (v) => setState(() => _companions = v),
                            ),
                          ),
                          const SizedBox(height: 20),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 400),
                            child: Container(
                              height: 64,
                              padding: const EdgeInsetsDirectional.only(
                                start: 15,
                                end: 16,
                              ),
                              decoration: BoxDecoration(
                                color: VipColors.fieldBg,
                                border: Border.all(
                                  color: VipColors.borderDefault,
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  const VipIcon('edit', size: 18),
                                  const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      l.carReqNotes,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: body(
                                        size: 13,
                                        color: VipColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 440),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 6,
                                end: 8,
                              ), // text box 320 wide in Figma
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 1),
                                    child: VipIcon('info', size: 16),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      l.carReqInfo,
                                      style: body(
                                        size: 12,
                                        color: VipColors.textMuted,
                                        height: 1.55,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(height: 24),
                          GoldButton(
                            label: _sending ? l.carReqSending : l.carReqConfirm,
                            icon: _sending ? null : 'send',
                            onTap: _confirm,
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

/// Headings sit 20 from the screen edge (4 more than the 16 content inset).
class _Heading extends StatelessWidget {
  const _Heading({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: child);
}

class _RouteCard extends StatelessWidget {
  const _RouteCard({required this.swapped, required this.onSwap});

  final bool swapped;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final venue = l.carReqVenueGate;
    final hotel = l.carReqHotelEntrance(Persona.hotel);
    final from = swapped ? venue : hotel;
    final to = swapped ? hotel : venue;
    // Figma route card 358×150: dots 17 from the right, text 45, swap 15 from the left.
    return SizedBox(
      height: 150,
      child: VipCard(
        radius: 22,
        child: Stack(
          children: [
            const PositionedDirectional(
              start: 16,
              top: 34,
              child: VipIcon('from_dot', size: 12),
            ),
            PositionedDirectional(
              start: 21,
              top: 50,
              child: Container(
                width: 2,
                height: 56,
                color: VipColors.borderStrong,
              ),
            ),
            const PositionedDirectional(
              start: 16,
              top: 110,
              child: VipIcon('to_dot', size: 12),
            ),
            PositionedDirectional(
              start: 44,
              top: 20,
              child: _RoutePoint(label: l.carReqFrom, value: from),
            ),
            const PositionedDirectional(
              start: 38,
              top: 72,
              width: 250,
              child: _RouteLine(),
            ),
            PositionedDirectional(
              start: 44,
              top: 88,
              child: _RoutePoint(label: l.carReqTo, value: to),
            ),
            PositionedDirectional(
              end: 14,
              top: 51,
              child: PressScale(
                onTap: onSwap,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: VipColors.goldFill(0.12),
                    border: Border.all(color: VipColors.goldA(0.35)),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  alignment: Alignment.center,
                  child: AnimatedRotation(
                    turns: swapped ? 0.5 : 0,
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeInOutCubic,
                    child: const VipIcon('swap', size: 20),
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

class _RoutePoint extends StatelessWidget {
  const _RoutePoint({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    // Label at y+0, value 16 below (Figma 21 → 37).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 16,
          child: Text(
            label,
            style: body(size: 11, color: VipColors.textTertiary),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (c, a) => FadeTransition(opacity: a, child: c),
          child: Text(
            value,
            key: ValueKey(value),
            style: body(size: 14, weight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

class _RouteLine extends StatefulWidget {
  const _RouteLine();

  @override
  State<_RouteLine> createState() => _RouteLineState();
}

class _RouteLineState extends State<_RouteLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The rule draws in from the start edge (right in Arabic).
    return SizedBox(
      height: 1,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: Curves.easeOutCubic.transform(_c.value),
          child: Container(color: VipColors.borderSubtle),
        ),
      ),
    );
  }
}

class _QuickPlace extends StatelessWidget {
  const _QuickPlace({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Figma: 32 tall, text 15 from the start, pin 13 from the end.
    return PressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 32,
        padding: const EdgeInsetsDirectional.only(start: 15, end: 13),
        decoration: BoxDecoration(
          color: selected ? VipColors.goldFill(0.2) : VipColors.goldFill(0.08),
          border: Border.all(
            color: selected ? VipColors.gold : VipColors.borderDefault,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: body(
                size: 12,
                weight: FontWeight.w800,
                color: selected
                    ? VipColors.goldAccent
                    : VipColors.textSecondary,
              ),
            ),
            const SizedBox(width: 6),
            VipIcon('pin', size: 18, color: selected ? VipColors.gold : null),
          ],
        ),
      ),
    );
  }
}

class _WhenPicker extends StatelessWidget {
  const _WhenPicker({
    required this.labels,
    required this.selected,
    required this.onSelect,
  });

  final List<(String, String?)> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    // Figma: five 66×66 squares spread across the row (7 apart at 358 wide).
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < labels.length; i++)
          PressScale(
            onTap: () => onSelect(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                color: selected == i ? VipColors.action : VipColors.surfaceCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected == i
                      ? VipColors.action
                      : VipColors.borderSubtle,
                ),
              ),
              child: _WhenLabel(
                label: labels[i],
                selected: selected == i,
                later: i == labels.length - 1,
              ),
            ),
          ),
      ],
    );
  }
}

class _WhenLabel extends StatelessWidget {
  const _WhenLabel({
    required this.label,
    required this.selected,
    required this.later,
  });

  final (String, String?) label;
  final bool selected;
  final bool later;

  @override
  Widget build(BuildContext context) {
    final ink = selected ? VipColors.onAction : null;
    final sub = body(size: 10, color: ink ?? VipColors.textTertiary);
    if (label.$2 != null) {
      // Number at y 7 (22px heading face), unit at y 41.
      return Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 6,
            child: Text(
              label.$1,
              textAlign: TextAlign.center,
              style: display(
                size: 22,
                color: ink ?? VipColors.textPrimary,
                height: 1.25,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 40,
            child: Text(label.$2!, textAlign: TextAlign.center, style: sub),
          ),
        ],
      );
    }
    if (later) {
      return Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 10,
            child: Center(child: VipIcon('cal', size: 20, color: ink)),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 38,
            child: Text(
              label.$1,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: sub,
            ),
          ),
        ],
      );
    }
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label.$1,
          style: display(size: 18, color: ink ?? VipColors.textPrimary),
        ),
      ),
    );
  }
}

class _CompanionStepper extends StatelessWidget {
  const _CompanionStepper({required this.count, required this.onChanged});

  final int count;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    // Figma: one 60-tall row; seats 60×60, 10 apart, from the start (right);
    // − then + (44, 8 apart) from the end (left), 8 down.
    // On screens narrower than Figma's 390 the seats scale down slightly so
    // they keep 8px clear of the − / + buttons (2×44 + 8).
    return SizedBox(
      height: 60,
      child: Stack(
        children: [
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            end: 104, // keeps the seats clear of the buttons
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                children: [
                  _SeatChip(
                    filled: true,
                    label: context.l10n.carReqYou,
                    tone: _SeatTone.solid,
                  ),
                  for (var i = 0; i < 3; i++) ...[
                    const SizedBox(width: 10),
                    _SeatChip(
                      filled: i < count,
                      label: i < count ? '+${localDigits(1)}' : '—',
                      tone: i < count ? _SeatTone.gold : _SeatTone.plain,
                    ),
                  ],
                ],
              ),
            ),
          ),
          PositionedDirectional(
            end: 0,
            top: 8,
            // Always + on the right and − on the left, the usual order in
            // both languages.
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                _StepButton(
                  glyph: '+',
                  gold: true,
                  onTap: count < 3 ? () => onChanged(count + 1) : null,
                ),
                const SizedBox(width: 8),
                _StepButton(
                  glyph: '−',
                  onTap: count > 0 ? () => onChanged(count - 1) : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _SeatTone { solid, gold, plain }

class _SeatChip extends StatelessWidget {
  const _SeatChip({
    required this.filled,
    required this.label,
    required this.tone,
  });

  final bool filled;
  final String label;
  final _SeatTone tone;

  @override
  Widget build(BuildContext context) {
    final bg = switch (tone) {
      _SeatTone.solid => VipColors.action,
      _SeatTone.gold => VipColors.goldA(0.35),
      _SeatTone.plain => Colors.transparent,
    };
    // Icon at y 10, label at y 36 (Figma).
    final content = Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 10,
          child: Center(
            child: VipIcon(
              tone == _SeatTone.solid
                  ? 'seat_you'
                  : (filled ? 'seat_plus' : 'seat_empty'),
              size: 20,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 36,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: body(
              size: 10,
              weight: FontWeight.w800,
              color: tone == _SeatTone.solid
                  ? VipColors.onAction
                  : (filled ? VipColors.textPrimary : VipColors.textMuted),
            ),
          ),
        ),
      ],
    );
    return AnimatedScale(
      scale: filled ? 1 : 0.92,
      duration: const Duration(milliseconds: 260),
      curve: Curves.elasticOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: filled ? bg : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: filled
            ? content
            : CustomPaint(painter: _DashedRRect(), child: content),
      ),
    );
  }
}

/// Dashed 1px outline used by empty seats (Figma border-dashed, border/default).
class _DashedRRect extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = VipColors.borderDefault
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(18),
        ).deflate(0.5),
      );
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 6) {
        canvas.drawPath(m.extractPath(d, d + 3), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.glyph, this.onTap, this.gold = false});

  final String glyph;
  final VoidCallback? onTap;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: AnimatedOpacity(
        opacity: onTap == null ? 0.4 : 1,
        duration: const Duration(milliseconds: 200),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: gold ? VipColors.goldFill(0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: gold ? VipColors.goldA(0.35) : VipColors.borderStrong,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            glyph,
            style: body(
              size: 20,
              weight: FontWeight.w700,
              color: gold ? VipColors.goldAccent : VipColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
