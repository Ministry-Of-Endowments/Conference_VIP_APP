import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../api/stay.dart';
import '../api/travel.dart';
import '../app/dial.dart';
import '../app/fold.dart';
import '../app/formats.dart';
import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'car_entry.dart';
import 'companion_screen.dart';
import 'stay_screen.dart';
import 'trip_widgets.dart';

/// Figma "14 · رحلتي · غامق" (node 12:352).
///
/// The guest's flights to Cairo and back as the flight office entered them,
/// and who meets them (/api/guest-travel/me).
class MyTripScreen extends StatefulWidget {
  const MyTripScreen({super.key});

  @override
  State<MyTripScreen> createState() => _MyTripScreenState();
}

class _MyTripScreenState extends State<MyTripScreen> {
  static const _step = Duration(milliseconds: 60);

  bool _failed = false;
  bool _opening = false;

  /// The way the guest picked; else the one that matters now.
  bool? _toCairo;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    try {
      await TravelService.refresh();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _openTicket(bool? toCairo) async {
    if (_opening) return;
    _opening = true;
    try {
      await openFlightTicket(
        context,
        () => TravelService.instance.ticket(toCairo: toCairo),
      );
    } finally {
      _opening = false;
    }
  }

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
                  child: RefreshIndicator(
                    color: VipColors.gold,
                    onRefresh: _load,
                    child: ValueListenableBuilder(
                      valueListenable: TravelService.current,
                      builder: (context, trip, _) => CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  FadeSlideIn(
                                    child: TripInset(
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
                                    child: TripInset(
                                      child: SizedBox(
                                        height: 58,
                                        child: Text(
                                          context.l10n.tripTitle,
                                          style: display(size: 30),
                                        ),
                                      ),
                                    ),
                                  ),
                                  ..._content(trip),
                                ],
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
          ],
        ),
      ),
    );
  }

  List<Widget> _content(GuestTrip? trip) {
    final l = context.l10n;
    if (trip == null) {
      return [
        SizedBox(
          height: 300,
          child: Center(
            child: _failed
                ? TripMessage(
                    title: l.tripLoadFailed,
                    action: l.myReqRetry,
                    onAction: _load,
                  )
                : const CircularProgressIndicator(color: VipColors.gold),
          ),
        ),
      ];
    }
    final travel = trip.travel;
    final companions = trip.companions;
    final next = travel?.next(DateTime.now().toUtc());
    final toCairo = _toCairo ?? next?.toCairo ?? true;
    final way = toCairo ? travel?.arrival : travel?.departure;
    // The other way is entered, this one is not.
    final missing = next != null && way == null;
    final booking = next == null
        ? travel?.booking
        // The server repeats the only ticket there is on a way with none.
        : missing && !travel!.hasTwoTickets
        ? null
        : travel?.bookingFor(toCairo: toCairo);
    return [
      if (next != null) ...[
        _WaySwitch(
          toCairo: toCairo,
          onChanged: (v) => setState(() => _toCairo = v),
        ),
        const SizedBox(height: 14),
      ],
      // y 140 boarding pass (300 tall).
      FadeSlideIn(
        key: ValueKey(missing),
        delay: _step * 2,
        child: way == null
            ? VipCard(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 36,
                  ),
                  child: TripMessage(
                    title: missing ? l.tripWayNoneTitle : l.tripNoneTitle,
                    text: missing ? l.tripWayNoneText : l.tripNoneText,
                  ),
                ),
              )
            // The other way is another pass: it unfolds too.
            : _BoardingPass(
                key: ValueKey(way.toCairo),
                way: way,
                pnr: travel!.bookingFor(toCairo: way.toCairo).pnr,
              ),
      ),
      if (way != null) ...[
        const SizedBox(height: 8),
        Text(
          l.tripLocalTimes,
          textAlign: TextAlign.center,
          style: body(size: 10, color: VipColors.textMuted),
        ),
      ],
      if (way != null && way.legs.length > 1) ...[
        const SizedBox(height: 14),
        _heading(l.tripLegs),
        for (final (i, leg) in way.legs.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          LegRow(leg: leg),
        ],
      ],
      if (trip.officers.isNotEmpty && (way != null || toCairo)) ...[
        const SizedBox(height: 20),
        _heading(l.tripReception),
        for (final (i, officer) in trip.officers.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          FadeSlideIn(
            delay: _step * 3,
            child: OfficerCard(officer: officer),
          ),
        ],
      ],
      if (companions.isNotEmpty) ...[
        const SizedBox(height: 20),
        _heading(l.compTitle),
        for (final (i, c) in companions.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          FadeSlideIn(
            delay: _step * 3,
            child: CompanionRow(
              companion: c,
              toCairo: toCairo,
              guestWay: way,
              onTap: () =>
                  Navigator.of(context)
                      .push(vipRoute(CompanionScreen(companion: c))),
            ),
          ),
        ],
      ],
      if (toCairo) ...[
        const SizedBox(height: 20),
        _heading(l.tripOnArrival),
        _ArrivalTimeline(
          delay: _step * 4,
          way: way,
          officer: trip.officers.firstOrNull,
          onCar: () => Navigator.of(context).push(vipRoute(carEntryScreen())),
          onHotel: () =>
              Navigator.of(context).push(vipRoute(const StayScreen())),
        ),
      ],
      const Spacer(),
      if (booking?.ticketId != null) ...[
        const SizedBox(height: 24),
        FadeSlideIn(
          delay: _step * 8,
          child: TripButton(
            label: next == null || !travel!.hasTwoTickets
                ? l.tripTicket
                : toCairo
                ? l.compArrivalTicket
                : l.compReturnTicket,
            icon: 'b_download',
            onTap: () => _openTicket(next == null ? null : toCairo),
          ),
        ),
      ],
    ];
  }

  Widget _heading(String text) => TripHeading(text, delay: _step * 3);
}

/// To Cairo, or back.
class _WaySwitch extends StatelessWidget {
  const _WaySwitch({required this.toCairo, required this.onChanged});

  final bool toCairo;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget side(bool value, String label) {
      final on = value == toCairo;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          child: PressScale(
            onTap: () => onChanged(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? VipColors.action : VipColors.action.withAlpha(0),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                label,
                style: body(
                  size: 13,
                  weight: FontWeight.w800,
                  color: on ? VipColors.onAction : VipColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: VipColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: VipColors.borderSubtle),
      ),
      child: Row(
        children: [
          side(true, l.tripArrivalFlight),
          side(false, l.tripReturnFlight),
        ],
      ),
    );
  }
}

/// Boarding pass (Figma 358×300). It arrives folded and opens panel by panel;
/// a tap folds it and opens it again. Then the plane flies along the dashed
/// arc from the departure city to its resting spot at the top, and a soft
/// scan line sweeps the barcode.
class _BoardingPass extends StatefulWidget {
  const _BoardingPass({super.key, required this.way, required this.pnr});

  final FlightWay way;
  final String pnr;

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

  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
    reverseDuration: const Duration(milliseconds: 1100),
  );
  Timer? _wait;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _open.value = 1;
      _fly.value = 1;
      _scan.stop();
      return;
    }
    // Folded long enough to be seen, then the plane as the last panel falls.
    _wait = Timer(const Duration(milliseconds: 550), () {
      _open.forward();
      _wait = Timer(const Duration(milliseconds: 1000), _fly.forward);
    });
  }

  void _toggle() {
    _wait?.cancel();
    final folding =
        _open.isCompleted || _open.status == AnimationStatus.forward;
    if (MediaQuery.disableAnimationsOf(context)) {
      _open.value = folding ? 0 : 1;
      return;
    }
    if (folding) {
      _open.reverse();
      // The plane rests at the top, also when folded half way through.
      _fly.forward();
    } else {
      _open.forward();
      _fly.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _wait?.cancel();
    _open.dispose();
    _fly.dispose();
    _scan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggle,
      // Only the shadow: it follows the height as the pass opens.
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: VipColors.shadow,
              blurRadius: 24,
              spreadRadius: -6,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: FoldingCard(
          animation: _open,
          height: 300,
          // The perforation, and above the barcode.
          folds: const (130, 242),
          back: _PassBack(way: widget.way),
          child: _pass(context),
        ),
      ),
    );
  }

  Widget _pass(BuildContext context) {
    // Positions are inside the 1px border (Figma values minus 1).
    return Container(
      height: 300,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: VipColors.surfaceHighlight,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: VipColors.goldA(0.35)),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final l10n = context.l10n;
          final way = widget.way;
          final cx = box.maxWidth / 2;
          // Three columns of facts (114 apart in Figma).
          final column = (box.maxWidth - 30) / 3;
          // As on a printed ticket, the route runs from left to right in
          // both languages: departure on the left, arrival on the right.
          final rtl = Directionality.of(context) == TextDirection.rtl;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              PositionedDirectional(
                start: 15,
                top: 17,
                end: 110,
                child: Text(
                  formatFlight(way.first),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
                  label: way.toCairo
                      ? l10n.tripArrivalFlight
                      : l10n.tripReturnFlight,
                ),
              ),
              Positioned(
                left: 15,
                top: 47,
                child: Text(
                  way.first.from.code,
                  style: display(size: 40, height: 1.2),
                ),
              ),
              Positioned(
                left: 15,
                top: 97,
                right: cx + 8,
                child: Text(
                  formatAirport(way.first.from),
                  textAlign: TextAlign.left,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 12, color: VipColors.textTertiary),
                ),
              ),
              Positioned(
                right: 15,
                top: 47,
                child: Text(
                  way.last.to.code,
                  style: display(
                    size: 40,
                    color: VipColors.goldText,
                    height: 1.2,
                  ),
                ),
              ),
              Positioned(
                right: 15,
                top: 97,
                left: cx + 8,
                child: Text(
                  formatAirport(way.last.to),
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
                  final x = cx - 71 * t;
                  final y = 51 + 24.25 * t * t;
                  final tilt = -math.atan2(48.5 * t, 71) * 0.6;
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
                    flipX: true,
                    child: const VipIcon('b_plane', size: 16),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 75,
                child: Text(
                  formatDuration(way.duration),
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
              for (final (i, (label, value)) in [
                // Each time stands under its own airport.
                (l10n.tripDeparture, formatClock(way.first.departs)),
                (l10n.tripDate, formatDay(way.first.departs)),
                (
                  l10n.tripArrival,
                  way.daysLater > 0
                      ? '${formatClock(way.last.arrives)} '
                            '(+${formatDays(way.daysLater)})'
                      : formatClock(way.last.arrives),
                ),
                (l10n.tripPnr, widget.pnr.isEmpty ? '—' : widget.pnr),
                (
                  l10n.tripTerminal,
                  way.terminal.isEmpty ? '—' : formatTerminal(way.terminal),
                ),
                (
                  l10n.tripStops,
                  way.stops.isEmpty
                      ? l10n.tripDirect
                      : way.stops.map((a) => a.code).join(', '),
                ),
              ].indexed)
                _Fact(
                  // The first row follows the route, the second the language.
                  column: i < 3 || !rtl ? i % 3 : 2 - i % 3,
                  top: i < 3 ? 147 : 199,
                  width: column,
                  label: label,
                  value: value,
                ),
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

/// The folded pass: flight and route on its outside.
class _PassBack extends StatelessWidget {
  const _PassBack({required this.way});

  final FlightWay way;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      const Positioned.fill(
        child: Center(
          child: LatticeMotif(size: 150, lightOpacity: .5, darkOpacity: .5),
        ),
      ),
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            // Departure on the left, as on the open pass.
            textDirection: TextDirection.ltr,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(way.first.from.code, style: display(size: 24)),
              const SizedBox(width: 14),
              Transform.flip(
                flipX: true,
                child: VipIcon('b_plane', size: 20, color: VipColors.goldText),
              ),
              const SizedBox(width: 14),
              Text(way.last.to.code, style: display(size: 24)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            formatFlight(way.first),
            style: body(
              size: 12,
              weight: FontWeight.w700,
              color: VipColors.goldText,
            ),
          ),
        ],
      ),
    ],
  );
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
    required this.column,
    required this.top,
    required this.width,
    required this.label,
    required this.value,
  });

  /// 0 on the left, 1 in the middle, 2 on the right.
  final int column;
  final double top;
  final double width;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 15 + width * column,
      top: top,
      width: width,
      child: Column(
        // The outer columns line up with the airports above them.
        crossAxisAlignment: switch ((column, Directionality.of(context))) {
          (1, _) => CrossAxisAlignment.center,
          (0, TextDirection.ltr) ||
          (2, TextDirection.rtl) => CrossAxisAlignment.start,
          _ => CrossAxisAlignment.end,
        },
        children: [
          SizedBox(
            height: 16,
            child: Text(
              label,
              style: body(size: 10, color: VipColors.textTertiary),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: body(size: 13, weight: FontWeight.w800)),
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
    required this.way,
    required this.officer,
    required this.onCar,
    required this.onHotel,
  });

  final Duration delay;

  /// Null until the flight is entered.
  final FlightWay? way;
  final ReceptionOfficer? officer;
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
              title: Persona.isVip
                  ? context.l10n.tripStepVip
                  : context.l10n.tripStepReception,
              sub: [
                if (widget.way case final way? when way.terminal.isNotEmpty)
                  formatTerminal(way.terminal),
                widget.officer?.name ?? context.l10n.tripStepReceptionSub,
              ].join(' · '),
              time: switch (widget.way) {
                final way? => formatClock(way.last.arrives),
                null => '',
              },
              onTap: switch (widget.officer) {
                final officer? => () => callReception(context, officer.phone),
                null => null,
              },
            ),
          ),
          FadeSlideIn(
            delay: d + step,
            child: _Step(
              top: 68,
              icon: 'b_car_sm',
              title: context.l10n.tripStepCar,
              sub: Persona.hasCar
                  ? context.l10n.tripStepCarSub(Persona.plate, Persona.driver)
                  : Persona.isVip
                  ? Persona.carModel
                  : context.l10n.homeRequestCar,
              onTap: widget.onCar,
            ),
          ),
          FadeSlideIn(
            delay: d + step * 2,
            child: ValueListenableBuilder(
              valueListenable: StayService.current,
              builder: (context, _, _) => _Step(
                top: 136,
                icon: 'b_hotel_sm',
                title: context.l10n.tripStepCheckIn,
                sub: Persona.hotel.isEmpty
                    ? context.l10n.stayNoneTitle
                    : Persona.hotel,
                onTap: widget.onHotel,
              ),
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
    this.time = '',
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
