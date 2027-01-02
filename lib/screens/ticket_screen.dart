import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../api/seats.dart';
import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/tilt.dart';
import '../app/widgets.dart';
import 'map_screen.dart';
import 'program_widgets.dart';

class TicketScreen extends StatefulWidget {
  const TicketScreen({super.key});

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen>
    with TickerProviderStateMixin {
  bool _added = false;
  bool _adding = false;

  late final AnimationController _scan = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  /// Brings the light onto the foil once the card has landed.
  late final AnimationController _shine = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  );
  bool _started = false;
  bool _seatFailed = false;

  @override
  void initState() {
    super.initState();
    _loadSeats();
  }

  Future<void> _loadSeats() async {
    if (_seatFailed) setState(() => _seatFailed = false);
    try {
      await SeatService.refresh();
    } catch (_) {
      if (mounted) setState(() => _seatFailed = true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _shine.value = 1;
    } else {
      _shine.forward();
    }
  }

  @override
  void dispose() {
    _shine.dispose();
    _scan.dispose();
    super.dispose();
  }

  Future<void> _addToWallet() async {
    if (_adding || _added) return;
    setState(() => _adding = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _adding = false;
      _added = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: VipHeaderBand(
        height: 66,
        child: Column(
          children: [
            VipTopBar(
              title: context.l10n.ticketTitle,
              accentBack: true,
              trailing: PressScale(
                onTap: () =>
                    Navigator.of(context).push(vipRoute(const MapScreen())),
                child: const VipIcon('pin_gold', size: 22),
              ),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                      child: Column(
                        children: [
                          Tilt(
                            builder: (context, tilt) => TiltTransform(
                              tilt: tilt,
                              child: Hero(
                                tag: 'ticket-card',
                                flightShuttleBuilder: _cardToTicket,
                                child: Material(
                                  color: Colors.transparent,
                                  child: TweenAnimationBuilder<double>(
                                    tween: Tween(begin: 0.9, end: 1),
                                    duration: const Duration(milliseconds: 600),
                                    curve: Curves.easeOutBack,
                                    builder: (context, s, child) =>
                                        Transform.scale(scale: s, child: child),
                                    child: _TicketCard(
                                      scan: _scan,
                                      tilt: tilt,
                                      shine: _shine,
                                      onRetrySeat: _seatFailed
                                          ? _loadSeats
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const _OtherSeats(),
                          const SizedBox(height: 40),
                          const _Organizer(),
                          const Spacer(),
                          const SizedBox(height: 24),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            transitionBuilder: (child, anim) => FadeTransition(
                              opacity: anim,
                              child: SlideTransition(
                                position: Tween(
                                  begin: const Offset(0, 0.25),
                                  end: Offset.zero,
                                ).animate(anim),
                                child: child,
                              ),
                            ),
                            child: _added
                                ? _AddedState(key: const ValueKey('added'))
                                : KeyedSubtree(
                                    key: const ValueKey('btn'),
                                    child: GoldButton(
                                      label: _adding
                                          ? context.l10n.ticketAdding
                                          : context.l10n.ticketAddToWallet,
                                      icon: _adding ? null : 'wallet',
                                      onTap: _addToWallet,
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            context.l10n.ticketOffline,
                            style: body(
                              size: 12,
                              color: VipColors.textTertiary,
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

/// Home's card turns into the ticket on the way, not at once.
Widget _cardToTicket(
  BuildContext context,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext from,
  BuildContext to,
) {
  final push = direction == HeroFlightDirection.push;
  final card = ((push ? from : to).widget as Hero).child;
  final ticket = ((push ? to : from).widget as Hero).child;
  // 0 is Home's card both ways.
  Animation<double> part(double a, double b) =>
      CurvedAnimation(parent: animation, curve: Interval(a, b));
  return Stack(
    fit: StackFit.expand,
    children: [
      FadeTransition(opacity: part(0, .15), child: ticket),
      FadeTransition(
        opacity: ReverseAnimation(part(.15, .42)),
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: 0,
          maxHeight: double.infinity,
          child: card,
        ),
      ),
    ],
  );
}

/// The ticket follows the mode: navy in dark, white in light.
class _TicketCard extends StatelessWidget {
  const _TicketCard({
    required this.scan,
    required this.tilt,
    required this.shine,
    required this.onRetrySeat,
  });

  /// Set when the seat could not load.
  final VoidCallback? onRetrySeat;

  final Animation<double> scan;
  final Animation<Offset> tilt;
  final Animation<double> shine;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 450.5,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: VipColors.surfaceCard,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: VipColors.goldA(0.55)),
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
          // Under everything, so it never crosses the QR code.
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: FoilPainter(tilt: tilt, enter: shine),
              ),
            ),
          ),
          // Hero flight animates the card's height; lay out at full size and let the card clip.
          OverflowBox(
            alignment: Alignment.topCenter,
            minHeight: 448.5,
            maxHeight: 448.5,
            child: Column(
              children: [
                const SizedBox(height: 19),
                VipChip(
                  label: Persona.isVip
                      ? context.l10n.homeGuestOfHonour
                      : context.l10n.homeConferenceGuest,
                  solid: true,
                  height: 26,
                  hPad: 12,
                  textSize: 12,
                ),
                const SizedBox(height: 9.75),
                SizedBox(
                  height: 36,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      Persona.fullName,
                      style: display(
                        size: 26,
                        height: 1.3,
                        color: VipColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 30.75,
                  child: Text(
                    '${Persona.roleShort} · ${Persona.country}',
                    style: body(size: 13, color: VipColors.textTertiary),
                  ),
                ),
                // QR panel with a light sweep that scans back and forth.
                Container(
                  width: 316,
                  height: 224,
                  decoration: BoxDecoration(
                    color: VipColors.qrBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      QrImageView(
                        data: Persona.invitation,
                        size: 196,
                        backgroundColor: VipColors.qrBg,
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: VipColors.ink,
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: VipColors.ink,
                        ),
                      ),
                      AnimatedBuilder(
                        animation: scan,
                        builder: (context, _) => Positioned(
                          top: 14 + (196 - 2) * scan.value,
                          child: Container(
                            width: 196,
                            height: 2,
                            decoration: BoxDecoration(
                              color: VipColors.gold,
                              boxShadow: [
                                BoxShadow(
                                  color: VipColors.gold.withValues(alpha: 0.7),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10.25),
                SizedBox(
                  height: 29.25,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topCenter,
                      child: Text(
                        context.l10n.ticketShowAtGate(Persona.invitation),
                        style: body(size: 12, color: VipColors.textTertiary),
                      ),
                    ),
                  ),
                ),
                // Seat info row separated by a dashed rule.
                Container(
                  height: 62.5,
                  child: Stack(
                    children: [
                      const Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        child: _DashedRule(),
                      ),
                      _SeatRow(onRetry: onRetrySeat),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: FoilPainter(tilt: tilt, enter: shine, edge: true),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The hall, the row and the seat, or that there is none yet.
class _SeatRow extends StatelessWidget {
  const _SeatRow({required this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ValueListenableBuilder(
      valueListenable: SeatService.current,
      builder: (context, seats, _) {
        final seat = seats?.firstOrNull;
        if (seat == null && (seats != null || onRetry != null)) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: seats == null ? onRetry : null,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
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
            ),
          );
        }
        // Hall at the start side, seat at the end; halls have long names.
        return Row(
          children: [
            _SeatCell(
              label: l.ticketHall,
              value: seat?.hall ?? '',
              flex: 2,
              accent: true,
            ),
            _SeatCell(
              label: l.ticketRow,
              value: localDigits(seat?.row ?? ''),
              divider: true,
            ),
            _SeatCell(
              label: l.ticketSeat,
              value: localDigits(seat?.seat ?? ''),
            ),
          ],
        );
      },
    );
  }
}

class _SeatCell extends StatelessWidget {
  const _SeatCell({
    required this.label,
    required this.value,
    this.flex = 1,
    this.divider = false,
    this.accent = false,
  });

  final String label;

  /// Empty while it loads.
  final String value;
  final int flex;
  final bool divider;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Container(
        decoration: BoxDecoration(
          border: divider
              ? Border.symmetric(
                  vertical: BorderSide(color: VipColors.borderSubtle),
                )
              : null,
        ),
        alignment: Alignment.topCenter,
        padding: const EdgeInsets.fromLTRB(8, 14.25, 8, 0),
        child: Column(
          children: [
            SizedBox(
              height: 15.25,
              child: Text(
                label,
                style: body(size: 11, color: VipColors.textTertiary),
              ),
            ),
            SizedBox(
              height: 26,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value.isEmpty ? '—' : value,
                  style: body(
                    size: 16,
                    weight: FontWeight.w800,
                    color: accent
                        ? VipColors.goldAccent
                        : VipColors.textPrimary,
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

/// The ticket names one seat; a guest with seats in more halls has the others
/// under it.
class _OtherSeats extends StatelessWidget {
  const _OtherSeats();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ValueListenableBuilder(
      valueListenable: SeatService.current,
      builder: (context, seats, _) {
        final others = (seats ?? const <HallSeat>[]).skip(1);
        if (others.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.ticketOtherSeats,
                style: body(
                  size: 13,
                  weight: FontWeight.w800,
                  color: VipColors.textSecondary,
                ),
              ),
              for (final s in others) ...[
                const SizedBox(height: 8),
                VipCard(
                  radius: 16,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ServerText(
                        s.hall.isEmpty ? '—' : s.hall,
                        maxLines: 2,
                        style: body(size: 14, weight: FontWeight.w800),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${l.ticketRow} ${localDigits(s.row)} · '
                        '${l.ticketSeat} ${localDigits(s.seat)}',
                        style: body(size: 12, color: VipColors.goldAccent),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Organizer extends StatelessWidget {
  const _Organizer();

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(
      delay: const Duration(milliseconds: 300),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/logo_awqaf.png',
                width: 72,
                height: 70,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 14),
              Image.asset(
                councilLogo,
                width: 64,
                height: 57.29,
                fit: BoxFit.contain,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.ticketOrganizedBy,
            style: body(
              size: 12,
              weight: FontWeight.w700,
              color: VipColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.ticketCouncil,
            style: body(size: 11, color: VipColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _AddedState extends StatefulWidget {
  const _AddedState({super.key});

  @override
  State<_AddedState> createState() => _AddedStateState();
}

class _AddedStateState extends State<_AddedState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: VipColors.successTint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: VipColors.success.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ScaleTransition(
            scale: CurvedAnimation(parent: _c, curve: Curves.elasticOut),
            child: Icon(
              Icons.check_circle_rounded,
              color: VipColors.success,
              size: 22,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            context.l10n.ticketAdded,
            style: body(
              size: 15,
              weight: FontWeight.w800,
              color: VipColors.success,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedRule extends StatelessWidget {
  const _DashedRule();

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: 1, child: CustomPaint(painter: _DashPainter()));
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
