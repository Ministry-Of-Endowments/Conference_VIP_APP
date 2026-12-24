import 'package:flutter/material.dart';

import '../api/notifications.dart';
import '../api/session.dart';
import '../api/travel.dart';
import '../app/cairo_time.dart';
import '../app/car_art.dart';
import '../app/dial.dart';
import '../app/formats.dart';
import '../app/gears.dart';
import '../app/locale.dart';
import '../app/opens_to.dart';
import '../app/persona.dart';
import '../app/schedule.dart';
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
  const HomeScreen({super.key, this.now = cairoNow});

  /// The clock, so tests can fix the time.
  final DateTime Function() now;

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
                        child: LiveClock(
                          now: now,
                          select: _welcomeDay,
                          builder: (context, t) => Text(
                            switch (_welcomeDay(t)) {
                              < 0 => context.l10n.homeWelcomeSoon,
                              0 => context.l10n.homeWelcome,
                              1 => context.l10n.homeWelcomeDay2,
                              _ => context.l10n.homeWelcomeAfter,
                            },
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
                      child: OpensTo(
                        page: () => const ServiceTeamScreen(),
                        color: VipColors.bgBase,
                        radius: 12,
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
                child: _NextSessionHero(now: now),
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
                          child: LiveClock(
                            now: now,
                            select: _welcomeDay,
                            builder: (context, t) => Text(
                              _daySummary(context.l10n, t),
                              style: body(size: 11, color: VipColors.textMuted),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              FadeSlideIn(
                delay: const Duration(milliseconds: 400),
                child: OpensTo(
                  page: () => const ProgramScreen(),
                  color: VipColors.bgBase,
                  child: _DayRail(now: now),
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
                child: const _ManuscriptBanner(),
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
            page: () => const GuestChatScreen(),
          ),
          const SizedBox(width: 8),
          ValueListenableBuilder<int>(
            valueListenable: NotificationService.unread,
            builder: (context, unread, _) => _IconBubble(
              icon: 'bell',
              badge: unread > 0,
              page: () => const NotificationsScreen(),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconBubble extends StatelessWidget {
  const _IconBubble({
    required this.icon,
    this.badge = false,
    required this.page,
  });

  final String icon;
  final bool badge;
  final Widget Function() page;

  @override
  Widget build(BuildContext context) {
    return OpensTo(
      page: page,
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

/// Days since the conference began; negative before it.
int _welcomeDay(DateTime t) => DateTime.utc(
  t.year,
  t.month,
  t.day,
).difference(DateTime.utc(2027, 1, 26)).inDays;

/// The next event with a live countdown to it. Once it starts it says so for
/// a while, then moves on to the one after.
class _NextSessionHero extends StatefulWidget {
  const _NextSessionHero({required this.now});

  final DateTime Function() now;

  @override
  State<_NextSessionHero> createState() => _NextSessionHeroState();
}

class _NextSessionHeroState extends State<_NextSessionHero> {
  /// The ring fills once. Kept here because the hero flight to the ticket
  /// builds the card again.
  final _filled = ValueNotifier(false);

  @override
  void dispose() {
    _filled.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'ticket-card',
      child: Material(
        color: Colors.transparent,
        child: OpensTo(
          page: () => const SessionDetailsScreen(),
          radius: 26,
          color: VipColors.surfaceHighlight,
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
                PositionedDirectional(
                  end: 20,
                  top: 28,
                  child: _Countdown(now: widget.now, filled: _filled),
                ),
                PositionedDirectional(
                  start: 20,
                  end: 148,
                  top: 18,
                  height: 108,
                  child: LiveClock(
                    now: widget.now,
                    select: (t) {
                      final e = ConferenceEvent.featuredAt(t);
                      return (e, e?.isRunning(t));
                    },
                    builder: (context, t) {
                      final event = ConferenceEvent.featuredAt(t);
                      return AnimatedSwitcher(
                        duration: _motion(context, 450),
                        layoutBuilder: (current, previous) => Stack(
                          fit: StackFit.expand,
                          children: [...previous, ?current],
                        ),
                        child: _EventLines(
                          key: ValueKey((event, event?.isRunning(t))),
                          event: event,
                          running: event?.isRunning(t) ?? false,
                        ),
                      );
                    },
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

/// No time at all when the phone asks for reduced motion.
Duration _motion(BuildContext context, int ms) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: ms);

/// The main card's words, in Figma's places: chip at 0, time at 32, title at
/// 50 and place at 86. All shrink instead of running under the ring.
class _EventLines extends StatelessWidget {
  const _EventLines({super.key, required this.event, required this.running});

  /// Null once the conference is over.
  final ConferenceEvent? event;
  final bool running;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final e = event;
    Widget line(double top, Widget child) => PositionedDirectional(
      start: 0,
      end: 0,
      top: top,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: child,
      ),
    );
    return Stack(
      children: [
        line(
          0,
          running
              ? GoldChip(
                  label: l.programNow,
                  color: VipColors.successTint,
                  textColor: VipColors.success,
                )
              : GoldChip(
                  label: e == null ? l.homeConferenceOver : l.homeNextEvent,
                ),
        ),
        if (e != null)
          line(
            32,
            Text(
              '${e.clock} ${e.period(l)} · ${formatDay(e.start)}',
              style: body(size: 11, color: VipColors.textTertiary),
            ),
          ),
        line(
          50,
          Text(e?.title(l) ?? l.homeOverTitle, style: display(size: 22)),
        ),
        line(
          86,
          Text(
            // The guest's seat is in the main hall.
            switch (e) {
              null => l.homeWelcomeAfter,
              _ when e.place(l) == l.programMainHall => l.homeSeatInfo,
              _ => e.place(l),
            },
            style: body(
              size: 12,
              weight: FontWeight.w700,
              color: VipColors.goldAccent,
            ),
          ),
        ),
      ],
    );
  }
}

/// What the ring shows at one moment.
@immutable
class HomeCountdown {
  const HomeCountdown._(this.unit, this.value, this.rest, this.ring);

  /// Counts in the largest unit left; [rest] ticks below it, and the ring
  /// empties over 30 days, 24 hours, 60 minutes, then 60 seconds.
  factory HomeCountdown.of(Duration left) {
    String two(int v) => '$v'.padLeft(2, '0');
    final s = left.inSeconds;
    final h = two(left.inHours % 24);
    final m = two(left.inMinutes % 60);
    final sec = two(s % 60);
    if (left.inDays > 0) {
      return HomeCountdown._(
        'd',
        left.inDays,
        '$h:$m:$sec',
        (s / (30 * 86400)).clamp(0, 1).toDouble(),
      );
    }
    if (left.inHours > 0) {
      return HomeCountdown._('h', left.inHours, '$m:$sec', s / 86400);
    }
    if (left.inMinutes > 0) {
      return HomeCountdown._('m', left.inMinutes, ':$sec', s / 3600);
    }
    return HomeCountdown._('s', s, '', s / 60);
  }

  final String unit;
  final int value;
  final String rest;
  final double ring;

  String label(AppLocalizations l) => switch (unit) {
    'd' => l.homeCountDays(value),
    'h' => l.homeCountHours(value),
    'm' => l.homeCountMinutes(value),
    _ => l.homeCountSeconds(value),
  };
}

/// The 120 ring with the time left to the next event.
class _Countdown extends StatelessWidget {
  const _Countdown({required this.now, required this.filled});

  final DateTime Function() now;
  final ValueNotifier<bool> filled;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return LiveClock(
      now: now,
      select: LiveClock.bySecond,
      builder: (context, t) {
        final event = ConferenceEvent.featuredAt(t);
        final running = event?.isRunning(t) ?? false;
        final count = event == null || running
            ? null
            : HomeCountdown.of(event.start.difference(t));
        final color = running ? VipColors.success : VipColors.gold;
        return SizedBox(
          width: 120,
          height: 120,
          // Fills on entry, then follows the time.
          child: TweenAnimationBuilder<double>(
            tween: Tween(
              begin: filled.value ? count?.ring ?? 1 : 0,
              end: count?.ring ?? 1,
            ),
            onEnd: () => filled.value = true,
            duration: _motion(context, 1100),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) => CustomPaint(
              painter: RingPainter(
                progress: value,
                color: color,
                track: AppTheme.isLight
                    ? VipColors.goldA(0.16)
                    : VipColors.borderStrong,
              ),
              child: child,
            ),
            child: Center(
              child: count == null
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (running) ...[
                          Text(
                            l.homeNow,
                            style: display(size: 30, color: color),
                          ),
                          Text(
                            l.homeStarted,
                            style: body(
                              size: 11,
                              weight: FontWeight.w700,
                              color: VipColors.textSecondary,
                            ),
                          ),
                        ] else
                          VipIcon('check', size: 40, color: color),
                      ],
                    )
                  : _CountdownText(count: count),
            ),
          ),
        );
      },
    );
  }
}

class _CountdownText extends StatelessWidget {
  const _CountdownText({required this.count});

  final HomeCountdown count;

  @override
  Widget build(BuildContext context) {
    final label = count.label(context.l10n);
    return Semantics(
      label: '${localDigits(count.value)} $label',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The old number drops out as the new one comes down.
          ClipRect(
            child: AnimatedSwitcher(
              duration: _motion(context, 420),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween(
                    begin: Offset(
                      0,
                      child.key == ValueKey((count.unit, count.value))
                          ? -0.6
                          : 0.6,
                    ),
                    end: Offset.zero,
                  ).animate(a),
                  child: child,
                ),
              ),
              child: Text(
                localDigits(count.value),
                key: ValueKey((count.unit, count.value)),
                style: display(size: 36, color: VipColors.goldText),
              ),
            ),
          ),
          Text(
            label,
            style: body(
              size: 11,
              weight: FontWeight.w700,
              color: VipColors.textSecondary,
            ),
          ),
          if (count.rest.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              localDigits(count.rest),
              textDirection: TextDirection.ltr,
              style: body(
                size: 11,
                weight: FontWeight.w700,
                color: VipColors.goldAccent,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

void _go(BuildContext context, Widget page) =>
    Navigator.of(context).push(vipRoute(page));

/// Names the day the rail shows unless it is today.
String _daySummary(AppLocalizations l, DateTime t) {
  final day = ConferenceEvent.dayAt(t);
  if (day != _welcomeDay(t)) {
    final date = ConferenceEvent.onDay(day).first.start;
    return '${formatDay(date)} · ${l.homeDayEvents}';
  }
  return day == 0 ? l.homeDaySummary : l.homeDayEvents;
}

/// Figma "day rail": 64 tall; stop centers 29 in from each edge, times on
/// top (y 0), nodes centred on the line (y 29), labels below (y 44). The gold
/// line follows the time of day from stop to stop.
class _DayRail extends StatelessWidget {
  const _DayRail({required this.now});

  final DateTime Function() now;

  static const double _inset = 29;

  @override
  Widget build(BuildContext context) => LiveClock(
    now: now,
    select: LiveClock.byMinute,
    builder: (context, t) {
      final day = ConferenceEvent.dayAt(t);
      final stops = ConferenceEvent.onDay(day, breaks: false);
      return SizedBox(
        height: 64,
        child: LayoutBuilder(
          builder: (context, c) {
            final line = c.maxWidth - 2 * _inset;
            final step = line / (stops.length - 1);
            final past = dayProgress(stops, t);
            // Between two stops during the day, a dot marks the time.
            final moving = past > 0 && past < stops.length - 1;
            return TweenAnimationBuilder<double>(
              key: ValueKey(day),
              tween: Tween(begin: 0, end: past * step),
              duration: _motion(context, 1100),
              curve: Curves.easeOutCubic,
              builder: (context, x, _) => Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: _inset,
                    width: line,
                    top: 28,
                    child: Container(height: 2, color: VipColors.borderStrong),
                  ),
                  PositionedDirectional(
                    start: _inset,
                    top: 28,
                    child: Container(
                      height: 2,
                      width: x,
                      color: VipColors.gold,
                    ),
                  ),
                  if (moving)
                    PositionedDirectional(
                      start: _inset + x - 8,
                      top: 21,
                      child: const _NowDot(),
                    ),
                  for (final (i, e) in stops.indexed)
                    // Stop i is centred (i * step) in from the start inset.
                    // Keyed: the dot above comes and goes, and must not shift
                    // one stop's state onto the next.
                    PositionedDirectional(
                      key: ValueKey(e),
                      start: _inset + i * step - 42,
                      top: 0,
                      width: 84,
                      height: 64,
                      child: _Stop(
                        event: e,
                        // A stop lights up as the line gets to it.
                        reached: !t.isBefore(e.start) && x >= i * step - 1,
                        running: e.isRunning(t),
                        delay: Duration(milliseconds: 500 + i * 120),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}

/// How far the day has come at [t], counted in stops: 1.5 is half way from
/// the second to the third.
double dayProgress(List<ConferenceEvent> stops, DateTime t) {
  if (!t.isAfter(stops.first.start)) return 0;
  for (var i = 1; i < stops.length; i++) {
    final from = stops[i - 1].start;
    final to = stops[i].start;
    if (t.isBefore(to)) {
      return i -
          1 +
          t.difference(from).inSeconds / to.difference(from).inSeconds;
    }
  }
  return stops.length - 1;
}

/// The time now on the rail: a gold dot in a soft halo that breathes.
class _NowDot extends StatefulWidget {
  const _NowDot();

  @override
  State<_NowDot> createState() => _NowDotState();
}

class _NowDotState extends State<_NowDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 0.5;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 16,
    height: 16,
    child: Stack(
      alignment: Alignment.center,
      children: [
        ScaleTransition(
          scale: Tween(
            begin: 0.55,
            end: 1.0,
          ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
          child: Container(
            decoration: BoxDecoration(
              color: VipColors.goldA(0.35),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Container(
          width: 7,
          height: 7,
          decoration: const BoxDecoration(
            color: VipColors.gold,
            shape: BoxShape.circle,
          ),
        ),
      ],
    ),
  );
}

String _railLabel(AppLocalizations l, ConferenceEvent e) => switch (e) {
  ConferenceEvent.opening => l.homeRailOpening,
  ConferenceEvent.session1 => l.homeRailYourTalk,
  ConferenceEvent.workshop => l.homeRailWorkshop,
  ConferenceEvent.bookFair => l.homeRailBookFair,
  ConferenceEvent.session3 => l.homeRailSession3,
  ConferenceEvent.session4 => l.homeRailSession4,
  ConferenceEvent.closing => l.homeRailClosing,
  ConferenceEvent.honoring => l.homeRailHonoring,
  _ => e.title(l),
};

/// One event on the rail. Hollow while it is to come, gold once it starts,
/// with a halo while it runs. The guest's own talk is orange until it is over.
class _Stop extends StatelessWidget {
  const _Stop({
    required this.event,
    required this.reached,
    required this.running,
    required this.delay,
  });

  final ConferenceEvent event;
  final bool reached;
  final bool running;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final live = reached && running;
    final talk = event.isTalk && (!reached || running);
    final size = talk ? 20.0 : 12.0;
    final motion = _motion(context, 450);
    final Widget node = Stack(
      alignment: Alignment.center,
      children: [
        AnimatedScale(
          scale: live && !talk ? 1 : 0,
          duration: motion,
          curve: Curves.easeOutBack,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: VipColors.goldA(0.35),
              shape: BoxShape.circle,
            ),
          ),
        ),
        AnimatedContainer(
          duration: motion,
          curve: Curves.easeOutCubic,
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: talk
                ? VipColors.orange
                : (reached ? VipColors.gold : VipColors.bgBase),
            shape: BoxShape.circle,
            border: Border.all(
              color: talk
                  ? VipColors.orange
                  : (reached ? VipColors.gold : VipColors.borderStrong),
            ),
          ),
        ),
        if (talk) const _HeartbeatIcon(),
      ],
    );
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
              event.clock,
              textAlign: TextAlign.center,
              style: body(
                size: 11,
                weight: FontWeight.w700,
                color: live ? VipColors.goldAccent : VipColors.textSecondary,
              ),
            ),
          ),
          Positioned(top: 19, left: 32, width: 20, height: 20, child: node),
          Positioned(
            top: 44,
            left: -10,
            right: -10,
            child: Text(
              _railLabel(context.l10n, event),
              textAlign: TextAlign.center,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              style: body(
                size: 11,
                weight: live || talk ? FontWeight.w800 : FontWeight.w400,
                color: talk
                    ? VipColors.orange
                    : (live ? VipColors.textPrimary : VipColors.textTertiary),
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
                      ? const _CarTile()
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
                  child: const _TripTile(),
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
                    page: () => const BookFairScreen(),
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
                    page: () => const StayScreen(),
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

/// A VIP's car for the whole stay: the car, its plate and driver, and a
/// button that calls the driver (Mini-SRS 4.6).
class _CarTile extends StatelessWidget {
  const _CarTile();

  @override
  Widget build(BuildContext context) {
    final car = Session.profile?.assignedCar;
    final canCall = Persona.driverPhone.isNotEmpty;
    return OpensTo(
      page: carEntryScreen,
      showsPlate: car != null,
      child: VipCard(
        radius: 22,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(21),
          child: Stack(
            children: [
              PositionedDirectional(
                start: 16,
                end: canCall ? 56 : 16,
                top: 14,
                child: Text(
                  context.l10n.homeMyCar,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 15, weight: FontWeight.w800),
                ),
              ),
              PositionedDirectional(
                start: 16,
                end: canCall ? 56 : 16,
                top: 38,
                child: Text(
                  car == null ? Persona.carModel : Persona.driver,
                  maxLines: car == null ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 11, color: VipColors.textTertiary),
                ),
              ),
              PositionedDirectional(
                end: 10,
                top: 66,
                child: car == null
                    ? const VipIcon('car_big', size: 90)
                    : CarArt(car: car, width: 90),
              ),
              if (car != null)
                PositionedDirectional(
                  start: 16,
                  top: 102,
                  child: CarPlateHero(Persona.plate, width: 132),
                ),
              if (canCall)
                PositionedDirectional(
                  end: 12,
                  top: 12,
                  child: Semantics(
                    button: true,
                    label: context.l10n.homeCallDriver,
                    child: PressScale(
                      key: const ValueKey('home-call-driver'),
                      scale: 0.9,
                      onTap: () => callDriver(context),
                      child: Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: VipColors.action,
                          shape: BoxShape.circle,
                        ),
                        child: VipIcon(
                          'phone',
                          size: 18,
                          color: VipColors.onAction,
                        ),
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
  const _TripTile();

  @override
  Widget build(BuildContext context) {
    return OpensTo(
      page: () => const MyTripScreen(),
      radius: 20,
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
              child: ValueListenableBuilder(
                valueListenable: TravelService.current,
                builder: (context, trip, _) => Text(
                  _tripLine(context.l10n, trip),
                  style: body(size: 11, color: VipColors.textTertiary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The next flight and when it lands in Cairo, or leaves it.
String _tripLine(AppLocalizations l, GuestTrip? trip) {
  if (trip == null) return l.tripEyebrow;
  final way = trip.travel?.next(DateTime.now().toUtc());
  if (way == null) return l.tripNotSet;
  return way.toCairo
      ? '${way.last.number} · ${formatClock(way.last.arrives)}'
      : '${way.first.number} · ${formatClock(way.first.departs)}';
}

class _SmallTile extends StatelessWidget {
  const _SmallTile({
    required this.icon,
    required this.label,
    required this.page,
  });

  final String icon;
  final String label;
  final Widget Function() page;

  @override
  Widget build(BuildContext context) {
    return OpensTo(
      page: page,
      radius: 20,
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
  const _ManuscriptBanner();

  @override
  Widget build(BuildContext context) {
    return OpensTo(
      page: () => ReaderScreen(title: context.l10n.homeManuscriptTitle),
      radius: 18,
      color: VipColors.bgBase,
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
              child: TurningGears(),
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
