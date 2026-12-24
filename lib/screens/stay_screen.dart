import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/stay.dart';
import '../app/dial.dart';
import '../app/fold.dart';
import '../app/formats.dart';
import '../app/locale.dart';
import '../app/person_photo.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'car_entry.dart';

/// Figma "09 · الإقامة · غامق" (node 5:46).
///
/// The hotel, room and dates the operations room set, and the conference's
/// person at the hotel (/api/accommodations/me).
class StayScreen extends StatefulWidget {
  const StayScreen({super.key});

  @override
  State<StayScreen> createState() => _StayScreenState();
}

class _StayScreenState extends State<StayScreen> {
  static const _step = Duration(milliseconds: 60);

  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    try {
      await StayService.refresh();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _openMap(Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!opened && mounted) {
      showVipToast(context, context.l10n.reqDetMapFailed, icon: 'pin');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Spacing follows the Figma frame: content 16 from the edges, headings 20;
    // the top bar covers y 0–62 so content starting at y=Y sits Y−62 below it.
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const VipTopBar(),
            Expanded(
              child: RefreshIndicator(
                color: VipColors.gold,
                onRefresh: _load,
                child: ValueListenableBuilder(
                  valueListenable: StayService.current,
                  builder: (context, answer, _) => CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: _content(answer),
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
    );
  }

  List<Widget> _content(StayAnswer? answer) {
    final l = context.l10n;
    final stay = answer?.stay;
    return [
      // y 64 eyebrow, y 82 title, key card at y 140.
      FadeSlideIn(
        child: _Inset(
          child: SizedBox(
            height: 18,
            child: Text(
              l.stayEyebrow,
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
            height: 50,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                stay == null ? l.homeStay : Persona.hotel,
                style: display(size: 30),
              ),
            ),
          ),
        ),
      ),
      if (stay != null && stay.address.isNotEmpty)
        _Inset(
          child: Text(
            stay.address,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: AppLocale.isAr ? TextAlign.right : TextAlign.left,
            style: body(size: 12, color: VipColors.textTertiary),
          ),
        ),
      const SizedBox(height: 10),
      if (_failed && answer != null) ...[
        _Message(
          title: l.stayLoadFailed,
          action: l.myReqRetry,
          onAction: _load,
        ),
        const SizedBox(height: 10),
      ],
      if (answer == null)
        SizedBox(
          height: 300,
          child: Center(
            child: _failed
                ? _Message(
                    title: l.stayLoadFailed,
                    action: l.myReqRetry,
                    onAction: _load,
                  )
                : const CircularProgressIndicator(color: VipColors.gold),
          ),
        )
      else if (stay == null)
        FadeSlideIn(
          delay: _step * 2,
          child: VipCard(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
            child: _Message(title: l.stayNoneTitle, text: l.stayNoneText),
          ),
        )
      else
        ..._stay(stay),
    ];
  }

  List<Widget> _stay(HotelStay stay) {
    final l = context.l10n;
    String at(DateTime d) => '${formatDay(d)} · ${formatClock(d)}';
    final recorded = [
      if (stay.arrivedAt case final d?) l.stayArrivedAt(at(d)),
      if (stay.leftAt case final d? when stay.status == StayStatus.checkedOut)
        l.stayLeftAt(at(d)),
    ];
    return [
      FadeSlideIn(
        delay: _step * 2,
        child: _KeyCard(stay: stay),
      ),
      for (final line in recorded) ...[
        const SizedBox(height: 8),
        Text(
          line,
          textAlign: TextAlign.center,
          style: body(size: 11, color: VipColors.textMuted),
        ),
      ],
      if (stay.supervisor.isNotEmpty) ...[
        const SizedBox(height: 20),
        _heading(l.staySupervisor),
        FadeSlideIn(
          delay: _step * 4,
          child: _Supervisor(stay: stay),
        ),
      ],
      const SizedBox(height: 20),
      _heading(l.stayHotelServices),
      FadeSlideIn(
        delay: _step * 5,
        child: Row(
          children: [
            if (stay.hotelPhone.isNotEmpty) ...[
              Expanded(
                child: _Service(
                  icon: 'phone',
                  title: l.stayCallHotel,
                  sub: formatPhone(stay.hotelPhone),
                  onTap: () => callHotel(context, stay.hotelPhone, stay.hotel),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: _Service(
                icon: 'b_car',
                title: l.stayCar,
                sub: Persona.hasCar
                    ? Persona.plate
                    : Persona.isVip
                    ? Persona.carModel
                    : l.homeRequestCar,
                onTap: () =>
                    Navigator.of(context).push(vipRoute(carEntryScreen())),
              ),
            ),
          ],
        ),
      ),
      const Spacer(),
      if (stay.mapUri case final uri?) ...[
        const SizedBox(height: 24),
        FadeSlideIn(
          delay: _step * 7,
          child: _OutlineButton(
            label: l.stayMapButton,
            icon: 'b_map',
            onTap: () => _openMap(uri),
          ),
        ),
      ],
    ];
  }

  Widget _heading(String text) => FadeSlideIn(
    delay: _step * 3,
    child: _Inset(
      child: SizedBox(
        height: 24,
        child: Text(
          text,
          style: body(
            size: 13,
            weight: FontWeight.w800,
            color: VipColors.textSecondary,
          ),
        ),
      ),
    ),
  );
}

/// A line or two in the middle, with a way to try again.
class _Message extends StatelessWidget {
  const _Message({required this.title, this.text, this.action, this.onAction});

  final String title;
  final String? text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (text != null) ...[
        const VipIcon('hotel', size: 32),
        const SizedBox(height: 12),
      ],
      Text(
        title,
        textAlign: TextAlign.center,
        style: body(size: 15, weight: FontWeight.w800),
      ),
      if (text != null) ...[
        const SizedBox(height: 6),
        Text(
          text!,
          textAlign: TextAlign.center,
          style: body(size: 12, color: VipColors.textTertiary, height: 1.6),
        ),
      ],
      if (action != null)
        TextButton(
          onPressed: onAction,
          child: Text(
            action!,
            style: body(
              size: 13,
              weight: FontWeight.w800,
              color: VipColors.goldText,
            ),
          ),
        ),
    ],
  );
}

/// Headings sit 20 from the screen edge (4 more than the 16 content inset).
class _Inset extends StatelessWidget {
  const _Inset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: child);
}

/// Room key card (Figma 358×220). It turns over from its back to the room
/// number, the chip is read and its waves go green; a tap turns it over
/// again. A soft light keeps passing over it.
class _KeyCard extends StatefulWidget {
  const _KeyCard({required this.stay});

  final HotelStay stay;

  @override
  State<_KeyCard> createState() => _KeyCardState();
}

class _KeyCardState extends State<_KeyCard> with TickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );
  late final AnimationController _read = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  late final Animation<double> _turn = CurvedAnimation(
    parent: _flip,
    curve: Curves.easeInOutCubic,
  );
  Timer? _wait;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _flip.addStatusListener((s) {
      if (s == AnimationStatus.completed) _read.forward(from: 0);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _flip.value = 1;
      _read.value = 1;
      return;
    }
    _sweep.repeat();
    _wait = Timer(const Duration(milliseconds: 750), _flip.forward);
  }

  void _toggle() {
    _wait?.cancel();
    final back = _flip.isCompleted || _flip.status == AnimationStatus.forward;
    if (MediaQuery.disableAnimationsOf(context)) {
      _flip.value = back ? 0 : 1;
      _read.value = 1;
    } else {
      back ? _flip.reverse() : _flip.forward();
    }
  }

  @override
  void dispose() {
    _wait?.cancel();
    _read.dispose();
    _flip.dispose();
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggle,
      child: FlipCard(
        animation: _turn,
        front: _front(context),
        back: _KeyCardBack(stay: widget.stay),
      ),
    );
  }

  Widget _front(BuildContext context) {
    final l = context.l10n;
    final stay = widget.stay;
    final room = localDigits(stay.room);
    final checkedIn = stay.status == StayStatus.checkedIn;
    // Positions are inside the 1px border (Figma values minus 1).
    return Container(
      height: 220,
      clipBehavior: Clip.antiAlias,
      decoration: _keyCardDecoration,
      child: Stack(
        children: [
          const PositionedDirectional(
            end: 149,
            top: -81,
            child: LatticeBackground(size: 280, opacity: 0.6),
          ),
          // Key-card read sweep: from the start side to the end side.
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _sweep,
                builder: (context, _) {
                  final t = Curves.easeInOut.transform(
                    (_sweep.value / 0.45).clamp(0.0, 1.0),
                  );
                  final x = 1.6 - t * 3.2;
                  return Transform.flip(
                    flipX: Directionality.of(context) == TextDirection.ltr,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(x - 0.5, -1),
                          end: Alignment(x + 0.5, 1),
                          colors: [
                            Colors.transparent,
                            VipColors.goldA(0.07),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          PositionedDirectional(
            start: 15,
            top: 19,
            child: Text(
              context.l10n.stayYourRoom,
              style: body(
                size: 12,
                weight: FontWeight.w800,
                color: VipColors.textTertiary,
              ),
            ),
          ),
          PositionedDirectional(
            start: 15,
            top: 35,
            end: 110,
            height: 77,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: room.isEmpty
                  ? Text(
                      l.stayRoomLater,
                      style: body(
                        size: 16,
                        weight: FontWeight.w800,
                        color: VipColors.goldText,
                      ),
                    )
                  : Row(
                      // A room number reads left to right even in Arabic.
                      textDirection: TextDirection.ltr,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final (i, c) in room.characters.indexed)
                          FadeSlideIn(
                            delay: Duration(milliseconds: 260 + i * 90),
                            offset: const Offset(0, 0.25),
                            child: Text(
                              c,
                              style: display(
                                size: 64,
                                color: VipColors.goldText,
                                height: 1.2,
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
          PositionedDirectional(
            start: 15,
            end: 15,
            top: 115,
            child: Text(
              _roomType(stay),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(
                size: 12,
                weight: FontWeight.w700,
                color: VipColors.textSecondary,
              ),
            ),
          ),
          PositionedDirectional(
            end: 15,
            top: 19,
            child: GoldChip(
              label: switch (stay.status) {
                StayStatus.awaiting => l.stayAwaiting,
                StayStatus.checkedIn => l.stayInHotel,
                StayStatus.checkedOut => l.stayLeft,
              },
              color: checkedIn ? VipColors.successTint : null,
              textColor: checkedIn ? VipColors.success : null,
            ),
          ),
          PositionedDirectional(
            end: 15,
            top: 72,
            child: ExcludeSemantics(
              child: AnimatedBuilder(
                animation: _read,
                builder: (context, _) => CustomPaint(
                  size: const Size(84, 38),
                  painter: _ChipPainter(
                    read: _read.value,
                    rtl: Directionality.of(context) == TextDirection.rtl,
                    lit: checkedIn ? VipColors.success : VipColors.gold,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 15,
            right: 15,
            top: 149,
            child: SizedBox(
              height: 1,
              child: ColoredBox(color: VipColors.borderSubtle),
            ),
          ),
          _Fact(
            start: 15,
            label: context.l10n.stayCheckInLabel,
            value: formatDay(stay.checkIn),
          ),
          _Fact(
            start: 135,
            label: context.l10n.stayCheckOutLabel,
            value: formatDay(stay.checkOut),
          ),
          _Fact(
            start: 255,
            label: context.l10n.stayNights,
            value: localDigits(stay.nights),
          ),
        ],
      ),
    );
  }
}

String _roomType(HotelStay stay) => AppLocale.isAr || stay.roomTypeEn.isEmpty
    ? stay.roomTypeAr
    : stay.roomTypeEn;

BoxDecoration get _keyCardDecoration => BoxDecoration(
  color: VipColors.surfaceHighlight,
  borderRadius: BorderRadius.circular(26),
  border: Border.all(color: VipColors.goldA(0.35)),
  boxShadow: [
    BoxShadow(
      color: VipColors.shadow,
      blurRadius: 24,
      spreadRadius: -6,
      offset: const Offset(0, 8),
    ),
  ],
);

/// The back of the key card: magnetic stripe, the hotel and both logos.
class _KeyCardBack extends StatelessWidget {
  const _KeyCardBack({required this.stay});

  final HotelStay stay;

  @override
  Widget build(BuildContext context) => Container(
    height: 220,
    clipBehavior: Clip.antiAlias,
    decoration: _keyCardDecoration,
    child: Stack(
      children: [
        const PositionedDirectional(
          end: -60,
          top: 20,
          child: LatticeMotif(size: 240, lightOpacity: .5, darkOpacity: .5),
        ),
        Positioned(
          top: 26,
          left: 0,
          right: 0,
          height: 44,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  VipColors.ink,
                  Color.lerp(VipColors.ink, Colors.white, .16)!,
                  VipColors.ink,
                ],
              ),
            ),
          ),
        ),
        PositionedDirectional(
          start: 20,
          end: 20,
          top: 104,
          child: Text(
            Persona.hotel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: display(size: 24, color: VipColors.goldText),
          ),
        ),
        PositionedDirectional(
          start: 20,
          top: 146,
          child: Text(
            _roomType(stay),
            style: body(size: 11, color: VipColors.textTertiary),
          ),
        ),
        PositionedDirectional(
          end: 18,
          bottom: 18,
          child: Row(
            children: [
              Image.asset(awqafLogo, width: 46, height: 44),
              const SizedBox(width: 8),
              Image.asset(councilLogo, width: 46, height: 42),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Gold chip with contactless waves beside it. As it is read the waves run
/// out from the chip one after the other and stay lit.
class _ChipPainter extends CustomPainter {
  _ChipPainter({required this.read, required this.rtl, required this.lit});

  final double read;
  final bool rtl;
  final Color lit;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn with the chip at the right; mirrored for Arabic, so the chip is
    // on the outside edge of the card in both languages.
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final chip = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width - 48, 0, 48, size.height),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      chip,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEAD9A0), Color(0xFFCDB163), Color(0xFFA98A3C)],
        ).createShader(chip.outerRect),
    );
    final cut = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0xFF7A5C12).withValues(alpha: .7);
    final r = chip.outerRect;
    final core = Rect.fromCenter(center: r.center, width: 16, height: 18);
    canvas
      ..drawRRect(RRect.fromRectAndRadius(core, const Radius.circular(4)), cut)
      ..drawLine(Offset(r.left, r.center.dy), core.centerLeft, cut)
      ..drawLine(core.centerRight, Offset(r.right, r.center.dy), cut);
    for (final y in [core.top, core.bottom]) {
      canvas
        ..drawLine(Offset(r.left, y), Offset(core.left + 2, y), cut)
        ..drawLine(Offset(core.right - 2, y), Offset(r.right, y), cut);
    }
    final from = Offset(r.left - 4, r.center.dy);
    for (var i = 0; i < 3; i++) {
      final on = Interval(.15 + i * .2, .4 + i * .2).transform(read);
      canvas.drawArc(
        Rect.fromCircle(center: from, radius: 8.0 + i * 7),
        math.pi * .72,
        math.pi * .56,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2.4 + 1.2 * math.sin(on * math.pi)
          ..color = Color.lerp(VipColors.goldA(.35), lit, on)!,
      );
    }
  }

  @override
  bool shouldRepaint(_ChipPainter old) =>
      old.read != read || old.rtl != rtl || old.lit != lit;
}

/// Label at y 163 and value at y 179 inside the key card.
class _Fact extends StatelessWidget {
  const _Fact({required this.start, required this.label, required this.value});

  /// Distance from the start edge (the right in Arabic, as in Figma).
  final double start;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return PositionedDirectional(
      start: start,
      top: 163,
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

/// Hotel service tile (Figma 173×82).
class _Service extends StatelessWidget {
  const _Service({
    required this.icon,
    required this.title,
    required this.sub,
    this.onTap,
  });

  final String icon;
  final String title;
  final String sub;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: SizedBox(
        height: 82,
        child: VipCard(
          radius: 20,
          child: Stack(
            children: [
              PositionedDirectional(
                start: 15,
                top: 13,
                child: _IconDot(icon: icon),
              ),
              PositionedDirectional(
                start: 63,
                end: 8,
                top: 15,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 13, weight: FontWeight.w800),
                ),
              ),
              PositionedDirectional(
                start: 15,
                end: 8,
                top: 55,
                child: Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 11, color: VipColors.textTertiary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconDot extends StatelessWidget {
  const _IconDot({required this.icon});

  final String icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: VipColors.goldFill(0.12),
        shape: BoxShape.circle,
      ),
      child: VipIcon(icon, size: 20),
    );
  }
}

/// The conference's person at the hotel, with a gold call button.
class _Supervisor extends StatelessWidget {
  const _Supervisor({required this.stay});

  final HotelStay stay;

  @override
  Widget build(BuildContext context) => VipCard(
    radius: 18,
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        PersonPhoto(url: null, name: stay.supervisor, size: 48),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stay.supervisor,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: body(size: 14, weight: FontWeight.w800),
              ),
              if (stay.supervisorPhone.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  formatPhone(stay.supervisorPhone),
                  style: body(size: 12, color: VipColors.textSecondary),
                ),
              ],
            ],
          ),
        ),
        if (stay.supervisorPhone.isNotEmpty)
          PressScale(
            scale: 0.9,
            onTap: () =>
                callHotel(context, stay.supervisorPhone, stay.supervisor),
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: VipColors.action,
                shape: BoxShape.circle,
              ),
              child: VipIcon('phone', size: 20, color: VipColors.onAction),
            ),
          ),
      ],
    ),
  );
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
