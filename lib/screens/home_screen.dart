import 'package:flutter/material.dart';

import '../api/notifications.dart';
import '../app/locale.dart';
import '../app/persona.dart';
import '../app/session_refresh.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'book_fair_screen.dart';
import 'guest_chat_screen.dart';
import 'car_entry.dart';
import 'home_car_card.dart';
import 'my_trip_screen.dart';
import 'notifications_screen.dart';
import 'program_screen.dart';
import 'reader_screen.dart';
import 'service_team_screen.dart';
import 'session_details_screen.dart';
import 'stay_screen.dart';
import 'ticket_screen.dart';

// Spacing follows Figma frame "02 · الرئيسية · غامق" (390 wide):
// cards sit 16 from the screen edges, headings and the top row 20.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ProfileRefresh(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: _TopRow(),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeSlideIn(
                      child: SizedBox(
                        height: 18,
                        child: Text(
                          context.l10n.homeWelcome,
                          style: body(
                            size: 12,
                            weight: FontWeight.w800,
                            color: VipColors.goldText,
                          ),
                        ),
                      ),
                    ),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 80),
                      child: SizedBox(
                        height: 50,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.topStart,
                          child: Text(
                            Persona.fullName,
                            style: display(size: 30),
                          ),
                        ),
                      ),
                    ),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 160),
                      child: PressScale(
                        onTap: () => _go(context, const ServiceTeamScreen()),
                        child: VipChip(
                          label: Persona.isVip
                              ? context.l10n.homeGuestOfHonour
                              : context.l10n.homeConferenceGuest,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                delay: const Duration(milliseconds: 240),
                child: const _NextSessionHero(),
              ),
              const SizedBox(height: 18),
              FadeSlideIn(
                delay: const Duration(milliseconds: 320),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: SizedBox(
                    height: 32,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.homeYourDay,
                          style: display(size: 18),
                        ),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            context.l10n.homeDaySummary,
                            style: body(size: 11, color: VipColors.textMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              FadeSlideIn(
                delay: const Duration(milliseconds: 400),
                child: PressScale(
                  onTap: () => _go(context, const ProgramScreen()),
                  child: const _DayRail(),
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                delay: const Duration(milliseconds: 460),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: SizedBox(
                    height: 24,
                    child: Text(
                      context.l10n.homeAtYourService,
                      style: body(
                        size: 13,
                        weight: FontWeight.w800,
                        color: VipColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              const _ServicesGrid(),
              const SizedBox(height: 12),
              FadeSlideIn(
                delay: const Duration(milliseconds: 620),
                child: _ManuscriptBanner(
                  onTap: () => _go(
                    context,
                    ReaderScreen(title: context.l10n.homeManuscriptTitle),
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

class _TopRow extends StatelessWidget {
  const _TopRow();

  @override
  Widget build(BuildContext context) {
    // RTL: Awqaf logo on the far right, then the Council logo; chat then bell on the left.
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          Image.asset(
            'assets/images/logo_awqaf.png',
            width: 50,
            height: 48,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 4),
          Image.asset(
            councilLogo,
            width: 52,
            height: 46.5,
            fit: BoxFit.contain,
          ),
          const Spacer(),
          _IconBubble(
            icon: 'chat',
            badge: true,
            onTap: () => _go(context, const GuestChatScreen()),
          ),
          const SizedBox(width: 8),
          ValueListenableBuilder<int>(
            valueListenable: NotificationService.unread,
            builder: (context, unread, _) => _IconBubble(
              icon: 'bell',
              badge: unread > 0,
              onTap: () => _go(context, const NotificationsScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconBubble extends StatelessWidget {
  const _IconBubble({required this.icon, this.badge = false, this.onTap});

  final String icon;
  final bool badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: VipColors.surfaceCard,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: VipColors.borderDefault),
              ),
              alignment: Alignment.center,
              child: VipIcon(icon, size: 20),
            ),
            if (badge)
              const PositionedDirectional(end: 10, top: 9, child: _PulseDot()),
          ],
        ),
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Figma badge: 12px orange rounded square with a 2px card-colored border.
    return ScaleTransition(
      scale: Tween(
        begin: 0.85,
        end: 1.1,
      ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: VipColors.orange,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: VipColors.surfaceCard, width: 2),
        ),
      ),
    );
  }
}

class _NextSessionHero extends StatefulWidget {
  const _NextSessionHero();

  @override
  State<_NextSessionHero> createState() => _NextSessionHeroState();
}

class _NextSessionHeroState extends State<_NextSessionHero> {
  // Progress of the countdown ring: 45 of 60 minutes remaining.
  static const double _progress = 45 / 60;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'ticket-card',
      child: Material(
        color: Colors.transparent,
        child: PressScale(
          onTap: () => _go(context, const SessionDetailsScreen()),
          child: Container(
            height: 180,
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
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
            ),
            child: Stack(
              children: [
                const PositionedDirectional(
                  end: -22,
                  top: -8,
                  child: LatticeBackground(size: 192, opacity: 0.8),
                ),
                // Countdown ring animates from 0 to 45/60 on entry.
                PositionedDirectional(
                  end: 20,
                  top: 28,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: _progress),
                    duration: const Duration(milliseconds: 1400),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => SizedBox(
                      width: 120,
                      height: 120,
                      child: CustomPaint(
                        painter: RingPainter(
                          progress: value,
                          color: VipColors.gold,
                          track: AppTheme.isLight
                              ? VipColors.goldA(0.16)
                              : VipColors.borderStrong,
                        ),
                        child: Center(
                          child: TweenAnimationBuilder<int>(
                            tween: IntTween(begin: 0, end: 45),
                            duration: const Duration(milliseconds: 1400),
                            curve: Curves.easeOutCubic,
                            builder: (context, v, _) => Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  localDigits(v),
                                  style: display(
                                    size: 40,
                                    color: VipColors.goldText,
                                  ),
                                ),
                                Text(
                                  context.l10n.homeMinutes,
                                  style: body(
                                    size: 11,
                                    weight: FontWeight.w700,
                                    color: VipColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 20,
                  top: 18,
                  child: GoldChip(label: context.l10n.homeNextEvent),
                ),
                PositionedDirectional(
                  start: 20,
                  top: 50,
                  child: Text(
                    context.l10n.homeNextTime,
                    style: body(size: 11, color: VipColors.textTertiary),
                  ),
                ),
                PositionedDirectional(
                  start: 20,
                  top: 68,
                  child: Text(
                    context.l10n.homeOpeningSession,
                    style: display(size: 22),
                  ),
                ),
                // Kept clear of the 120px ring (left 20) on screens narrower
                // than Figma's 390: shrinks slightly instead of overlapping.
                PositionedDirectional(
                  start: 20,
                  end: 148,
                  top: 104,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      context.l10n.homeSeatInfo,
                      style: body(
                        size: 12,
                        weight: FontWeight.w700,
                        color: VipColors.goldAccent,
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 20,
                  top: 130,
                  child: PressScale(
                    onTap: () => _go(context, const TicketScreen()),
                    child: Container(
                      width: 128,
                      height: 34,
                      padding: const EdgeInsetsDirectional.only(
                        start: 14,
                        end: 18,
                      ),
                      decoration: BoxDecoration(
                        color: VipColors.action,
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Row(
                        children: [
                          // Takes all the room beside the icon and shrinks
                          // only if a longer label would not fit the 128 pill.
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  context.l10n.homeEntryTicket,
                                  style: body(
                                    size: 12,
                                    weight: FontWeight.w800,
                                    color: VipColors.onAction,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const VipIcon('qr_small', size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _go(BuildContext context, Widget page) =>
    Navigator.of(context).push(vipRoute(page));

/// Figma "day rail": 64 tall; stop centers 29 in from each edge, times on
/// top (y 0), nodes centred on the line (y 29), labels below (y 44).
class _DayRail extends StatelessWidget {
  const _DayRail();

  static const double _inset = 29;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stops = [
      (localDigits('09:00'), l10n.homeRailOpening),
      (localDigits('11:00'), l10n.homeRailYourTalk),
      (localDigits('1:30'), l10n.homeRailWorkshop),
      (localDigits('4:30'), l10n.homeRailBookFair),
    ];
    return SizedBox(
      height: 64,
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final line = w - 2 * _inset;
          final step = line / (stops.length - 1);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: _inset,
                width: line,
                top: 28,
                child: Container(height: 2, color: VipColors.borderStrong),
              ),
              // The gold progress segment grows in from the first stop (start side).
              Positioned(
                left: _inset,
                width: line,
                top: 28,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 30),
                    duration: const Duration(milliseconds: 1100),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, _) =>
                        Container(height: 2, width: v, color: VipColors.gold),
                  ),
                ),
              ),
              for (var i = 0; i < stops.length; i++)
                // Stop i is centred (i * step) in from the start-side inset.
                PositionedDirectional(
                  start: _inset + i * step - 42,
                  top: 0,
                  width: 84,
                  height: 64,
                  child: _Stop(
                    index: i,
                    time: stops[i].$1,
                    label: stops[i].$2,
                    delay: Duration(milliseconds: 500 + i * 120),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop({
    required this.index,
    required this.time,
    required this.label,
    required this.delay,
  });

  final int index; // 0 = done, 1 = current (your talk), 2+ = upcoming
  final String time;
  final String label;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final Widget node = switch (index) {
      0 => Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: VipColors.goldA(0.35),
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              color: VipColors.gold,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
      1 => Container(
        width: 20,
        height: 20,
        decoration: const BoxDecoration(
          color: VipColors.orange,
          shape: BoxShape.circle,
        ),
        child: const _HeartbeatIcon(),
      ),
      _ => Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: VipColors.bgBase,
          shape: BoxShape.circle,
          border: Border.all(color: VipColors.borderStrong),
        ),
      ),
    };
    return FadeSlideIn(
      delay: delay,
      offset: const Offset(0, 0.3),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Text(
              time,
              textAlign: TextAlign.center,
              style: body(
                size: 11,
                weight: FontWeight.w700,
                color: index == 0
                    ? VipColors.goldAccent
                    : VipColors.textSecondary,
              ),
            ),
          ),
          Positioned(
            top: 19,
            left: 32,
            width: 20,
            height: 20,
            child: Center(child: node),
          ),
          Positioned(
            top: 44,
            left: -10,
            right: -10,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              style: body(
                size: 11,
                weight: index < 2 ? FontWeight.w800 : FontWeight.w400,
                color: switch (index) {
                  0 => VipColors.textPrimary,
                  1 => VipColors.orange,
                  _ => VipColors.textTertiary,
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeartbeatIcon extends StatefulWidget {
  const _HeartbeatIcon();

  @override
  State<_HeartbeatIcon> createState() => _HeartbeatIconState();
}

class _HeartbeatIconState extends State<_HeartbeatIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Expanding ring to mark the live session.
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: 20 + 14 * _c.value,
            height: 20 + 14 * _c.value,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: VipColors.orange.withValues(alpha: 1 - _c.value),
              ),
            ),
          ),
          const VipIcon('mic', size: 12),
        ],
      ),
    );
  }
}

/// Figma services block: car tile 173×152 on the right, trip tile 177×72 and
/// two 84×72 tiles (gap 9) on the left; 8 between the columns, 8 between rows.
class _ServicesGrid extends StatelessWidget {
  const _ServicesGrid();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 152,
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final carW = ((w - 8) * 173 / 350).roundToDouble();
          final tripW = w - 8 - carW;
          final smallW = (tripW - 9) / 2;
          return Stack(
            children: [
              PositionedDirectional(
                start: 0,
                top: 0,
                width: carW,
                height: 152,
                child: FadeSlideIn(
                  delay: const Duration(milliseconds: 520),
                  // A VIP has a car for the whole stay; a regular guest
                  // sees the approved request, or a way to ask for one.
                  child: Persona.isVip
                      ? _CarTile(onTap: () => _go(context, carEntryScreen()))
                      : const GuestCarTile(),
                ),
              ),
              PositionedDirectional(
                end: 0,
                top: 0,
                width: tripW,
                height: 72,
                child: FadeSlideIn(
                  delay: const Duration(milliseconds: 580),
                  child: _TripTile(
                    onTap: () => _go(context, const MyTripScreen()),
                  ),
                ),
              ),
              PositionedDirectional(
                end: 0,
                top: 80,
                width: smallW,
                height: 72,
                child: FadeSlideIn(
                  delay: const Duration(milliseconds: 640),
                  child: _SmallTile(
                    icon: 'book',
                    label: context.l10n.homeFair,
                    onTap: () => _go(context, const BookFairScreen()),
                  ),
                ),
              ),
              PositionedDirectional(
                end: smallW + 9,
                top: 80,
                width: smallW,
                height: 72,
                child: FadeSlideIn(
                  delay: const Duration(milliseconds: 700),
                  child: _SmallTile(
                    icon: 'hotel',
                    label: context.l10n.homeStay,
                    onTap: () => _go(context, const StayScreen()),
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

class _CarTile extends StatelessWidget {
  const _CarTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: VipCard(
        radius: 22,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(21),
          child: Stack(
            children: [
              const PositionedDirectional(
                end: -24,
                top: 60,
                child: VipIcon('car_big', size: 120),
              ),
              PositionedDirectional(
                start: 16,
                top: 14,
                child: Text(
                  context.l10n.homeMyCar,
                  style: body(size: 15, weight: FontWeight.w800),
                ),
              ),
              PositionedDirectional(
                start: 16,
                top: 40,
                child: GoldChip(
                  label: context.l10n.homeCarWaiting,
                  color: VipColors.successTint,
                  textColor: VipColors.success,
                ),
              ),
              PositionedDirectional(
                start: 16,
                top: 102,
                child: Container(
                  width: 120,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: VipColors.plateBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: VipColors.borderStrong),
                  ),
                  child: Text(
                    Persona.plate,
                    style: body(
                      size: 14,
                      weight: FontWeight.w800,
                      color: VipColors.ink,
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

class _TripTile extends StatelessWidget {
  const _TripTile({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: VipCard(
        radius: 20,
        child: Stack(
          children: [
            PositionedDirectional(
              end: 12,
              top: 14,
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: VipColors.goldFill(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const VipIcon('plane', size: 20),
              ),
            ),
            PositionedDirectional(
              start: 14,
              top: 14,
              child: Text(
                context.l10n.homeMyTrip,
                style: body(size: 14, weight: FontWeight.w800),
              ),
            ),
            PositionedDirectional(
              start: 14,
              top: 38,
              child: Text(
                '${Persona.flightNo} · ${Persona.flightArrive}',
                style: body(size: 11, color: VipColors.textTertiary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallTile extends StatelessWidget {
  const _SmallTile({required this.icon, required this.label, this.onTap});

  final String icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: VipCard(
        radius: 20,
        child: Stack(
          children: [
            PositionedDirectional(
              start: 14,
              top: 10,
              child: VipIcon(icon, size: 20),
            ),
            PositionedDirectional(
              start: 14,
              top: 42,
              child: Text(
                label,
                style: body(size: 12, weight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManuscriptBanner extends StatelessWidget {
  const _ManuscriptBanner({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 72,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: VipColors.goldFill(0.08),
          border: Border.all(color: VipColors.goldA(0.35)),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Stack(
          children: [
            const PositionedDirectional(
              end: -10,
              top: -8,
              child: VipIcon('gears', width: 100, height: 83.3),
            ),
            PositionedDirectional(
              start: 16,
              top: 10,
              child: Text(
                context.l10n.homeManuscriptEyebrow,
                style: body(
                  size: 10,
                  weight: FontWeight.w800,
                  color: VipColors.goldText,
                ),
              ),
            ),
            PositionedDirectional(
              start: 16,
              top: 24,
              child: Text(
                context.l10n.homeManuscriptAuthor,
                style: display(size: 15),
              ),
            ),
            PositionedDirectional(
              start: 16,
              top: 48,
              child: Text(
                context.l10n.homeManuscriptTitle,
                style: body(size: 10, color: VipColors.textTertiary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
