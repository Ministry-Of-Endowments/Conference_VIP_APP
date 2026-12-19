import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'session_details_screen.dart';

/// Figma "03 · البرنامج" (day 1) and "44 · البرنامج · اليوم الثاني" (day 2).
/// One screen with a day switcher; the timeline cross-fades between days.
class ProgramScreen extends StatefulWidget {
  const ProgramScreen({super.key, this.showBack = true});

  /// The program is also a tab in the shell, where there is no back button.
  final bool showBack;

  @override
  State<ProgramScreen> createState() => _ProgramScreenState();
}

enum _Kind { now, talk, normal }

class _Session {
  const _Session(
    this.time,
    this.period,
    this.title,
    this.place, {
    this.kind = _Kind.normal,
    this.isBreak = false,
  });

  final String time;
  final String period;
  final String title;
  final String place;
  final _Kind kind;
  final bool isBreak;
}

List<_Session> _day1(AppLocalizations l) => [
  _Session(
    localDigits('09:00'),
    l.programAm,
    l.programOpeningSession,
    l.programMainHall,
    kind: _Kind.now,
  ),
  _Session(
    localDigits('11:00'),
    l.programAm,
    l.programScientificSession1,
    l.programIncludesYourTalk,
    kind: _Kind.talk,
  ),
  _Session(
    localDigits('1:00'),
    l.programPm,
    l.programLunchBreak,
    l.programNileHall,
    isBreak: true,
  ),
  _Session(
    localDigits('1:30'),
    l.programPm,
    l.programWorkshopDevices,
    l.programHallB,
  ),
  _Session(
    localDigits('4:30'),
    l.programPm,
    l.programBookFairVisit,
    l.programEgyptExhibitionCenter,
  ),
];

List<_Session> _day2(AppLocalizations l) => [
  _Session(
    localDigits('09:30'),
    l.programAm,
    l.programScientificSession3,
    l.programMainHall,
  ),
  _Session(
    localDigits('11:30'),
    l.programAm,
    l.programScientificSession4,
    l.programMainHall,
  ),
  _Session(
    localDigits('1:00'),
    l.programPm,
    l.programLunchBreak,
    l.programNileHall,
    isBreak: true,
  ),
  _Session(
    localDigits('2:00'),
    l.programPm,
    l.programClosingSession,
    l.programMainHall,
  ),
  _Session(
    localDigits('3:30'),
    l.programPm,
    l.programHonoringCeremony,
    l.programMainHall,
  ),
];

class _ProgramScreenState extends State<ProgramScreen> {
  int _day = 0;

  void _open(_Session s) {
    if (s.isBreak) {
      showVipToast(context, '${s.title} · ${s.place}', icon: 'utensils');
      return;
    }
    Navigator.of(context).push(vipRoute(const SessionDetailsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final sessions = _day == 0 ? _day1(context.l10n) : _day2(context.l10n);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Scaffold(
      body: Stack(
        children: [
          // Figma lattice 340 at (-150, -140).
          const PositionedDirectional(
            end: -150,
            top: -140,
            child: IgnorePointer(
              child: LatticeBackground(size: 340, opacity: 0.6),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                widget.showBack
                    ? VipTopBar(title: context.l10n.programTitle)
                    : SizedBox(
                        height: 62,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Center(
                            child: Text(
                              context.l10n.programTitle,
                              style: body(size: 14, weight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ),
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            16,
                            2,
                            16,
                            widget.showBack ? 24 : 120,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              FadeSlideIn(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _DayTab(
                                        number: localDigits(26),
                                        name: context.l10n.programDay1Name,
                                        sub: context.l10n.programDay1Sub,
                                        selected: _day == 0,
                                        onTap: () => setState(() => _day = 0),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _DayTab(
                                        number: localDigits(27),
                                        name: context.l10n.programDay2Name,
                                        sub: context.l10n.programDay2Sub,
                                        selected: _day == 1,
                                        onTap: () => setState(() => _day = 1),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 380),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                layoutBuilder: (current, previous) => Stack(
                                  alignment: Alignment.topCenter,
                                  children: [...previous, ?current],
                                ),
                                transitionBuilder: (child, anim) {
                                  // Day 2 slides in from the end side (where
                                  // its tab is), day 1 from the start side.
                                  final fromEnd =
                                      child.key == const ValueKey(1);
                                  final fromLeft = fromEnd == rtl;
                                  return FadeTransition(
                                    opacity: anim,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: Offset(
                                          fromLeft ? -0.08 : 0.08,
                                          0,
                                        ),
                                        end: Offset.zero,
                                      ).animate(anim),
                                      child: child,
                                    ),
                                  );
                                },
                                child: _Timeline(
                                  key: ValueKey(_day),
                                  sessions: sessions,
                                  onOpen: _open,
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
        ],
      ),
    );
  }
}

/// Day tab 84 tall: big date number 23 from the left, day name and caption
/// 15 from the right (values inside the 1px border).
class _DayTab extends StatelessWidget {
  const _DayTab({
    required this.number,
    required this.name,
    required this.sub,
    required this.selected,
    required this.onTap,
  });

  final String number;
  final String name;
  final String sub;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const d = Duration(milliseconds: 320);
    final fg = selected ? VipColors.onAction : VipColors.textPrimary;
    return PressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: d,
        curve: Curves.easeOutCubic,
        height: 84,
        decoration: BoxDecoration(
          color: selected ? VipColors.action : VipColors.surfaceCard,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? VipColors.action : VipColors.borderSubtle,
          ),
          boxShadow: [
            if (selected)
              BoxShadow(
                color: VipColors.action.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              end: 23,
              top: 7,
              child: AnimatedDefaultTextStyle(
                duration: d,
                style: display(size: 44, color: fg),
                child: Text(number),
              ),
            ),
            PositionedDirectional(
              start: 15,
              top: 17,
              child: AnimatedDefaultTextStyle(
                duration: d,
                style: body(size: 13, weight: FontWeight.w800, color: fg),
                child: Text(name),
              ),
            ),
            PositionedDirectional(
              start: 15,
              top: 43,
              child: AnimatedDefaultTextStyle(
                duration: d,
                style: body(
                  size: 11,
                  color: selected ? VipColors.onAction : VipColors.textTertiary,
                ),
                child: Text(sub),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma timeline (358 wide): times flush right, rail 84 from the right,
/// session cards fill the rest with a 104 right inset.
class _Timeline extends StatefulWidget {
  const _Timeline({super.key, required this.sessions, required this.onOpen});

  final List<_Session> sessions;
  final ValueChanged<_Session> onOpen;

  @override
  State<_Timeline> createState() => _TimelineState();
}

class _TimelineState extends State<_Timeline>
    with SingleTickerProviderStateMixin {
  // The rail draws downwards when the day appears.
  late final AnimationController _rail = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void dispose() {
    _rail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PositionedDirectional(
          start: 84,
          top: 10,
          bottom: 0,
          width: 2,
          child: AnimatedBuilder(
            animation: _rail,
            builder: (context, _) => Align(
              alignment: Alignment.topCenter,
              child: FractionallySizedBox(
                heightFactor: Curves.easeOutCubic.transform(_rail.value),
                child: Container(color: VipColors.borderDefault),
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < widget.sessions.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              FadeSlideIn(
                delay: Duration(milliseconds: 60 + i * 60),
                child: _Entry(
                  session: widget.sessions[i],
                  onTap: () => widget.onOpen(widget.sessions[i]),
                ),
              ),
            ],
            // Rail runs on 54 past the last card (Figma rail ends at 530).
            const SizedBox(height: 54),
          ],
        ),
      ],
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({required this.session, required this.onTap});

  final _Session session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tall = session.kind != _Kind.normal;
    final timeColor = switch (session.kind) {
      _Kind.now => VipColors.goldText,
      _Kind.talk => VipColors.orange,
      _Kind.normal => VipColors.textSecondary,
    };
    return SizedBox(
      height: tall ? 106 : 72,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            start: 0,
            top: 6,
            child: Text(
              session.time,
              style: display(size: tall ? 22 : 18, color: timeColor),
            ),
          ),
          PositionedDirectional(
            start: 0,
            top: tall ? 36 : 30,
            child: Text(
              session.period,
              style: body(size: 10, color: VipColors.textMuted),
            ),
          ),
          switch (session.kind) {
            _Kind.now => const PositionedDirectional(
              start: 77,
              top: 8,
              child: _NowNode(),
            ),
            _Kind.talk => PositionedDirectional(
              start: 75,
              top: 6,
              child: Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: VipColors.orange,
                  shape: BoxShape.circle,
                ),
                child: const VipIcon('mic', size: 12),
              ),
            ),
            _Kind.normal => PositionedDirectional(
              start: 79,
              top: 10,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: VipColors.bgBase,
                  shape: BoxShape.circle,
                  border: Border.all(color: VipColors.borderStrong),
                ),
              ),
            ),
          },
          PositionedDirectional(
            end: 0,
            start: 104,
            top: 0,
            bottom: 0,
            child: PressScale(
              onTap: onTap,
              child: _SessionCard(session: session),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gold node with a soft halo that breathes for the session running now.
class _NowNode extends StatefulWidget {
  const _NowNode();

  @override
  State<_NowNode> createState() => _NowNodeState();
}

class _NowNodeState extends State<_NowNode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 16,
      height: 16,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final t = Curves.easeInOut.transform(_c.value);
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Transform.scale(
                scale: 1 + 0.45 * t,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: VipColors.goldA(0.35 * (1 - 0.6 * t)),
                  ),
                ),
              ),
              child!,
            ],
          );
        },
        child: Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: VipColors.gold,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session});

  final _Session session;

  @override
  Widget build(BuildContext context) {
    final kind = session.kind;
    final tall = kind != _Kind.normal;
    final (bg, border) = switch (kind) {
      _Kind.now => (VipColors.surfaceHighlight, VipColors.goldA(0.35)),
      _Kind.talk => (VipColors.goldA(0.08), VipColors.orange),
      _Kind.normal => (VipColors.surfaceCard, VipColors.borderSubtle),
    };
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: kind == _Kind.talk ? VipColors.tintBase : bg,
        borderRadius: BorderRadius.circular(tall ? 22 : 18),
        border: Border.all(color: border),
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
          if (kind == _Kind.talk) Positioned.fill(child: ColoredBox(color: bg)),
          if (tall)
            const PositionedDirectional(
              end: -51,
              top: -31,
              child: IgnorePointer(
                child: LatticeBackground(size: 140, opacity: 0.5),
              ),
            ),
          PositionedDirectional(
            start: 15,
            end: 15,
            top: 13,
            child: Text(
              session.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 14, weight: FontWeight.w800),
            ),
          ),
          PositionedDirectional(
            start: 15,
            end: 15,
            top: tall ? 57 : 43,
            child: Text(
              session.place,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(
                size: 11,
                color: kind == _Kind.talk
                    ? VipColors.orange
                    : VipColors.textTertiary,
              ),
            ),
          ),
          if (kind == _Kind.now)
            PositionedDirectional(
              end: 15,
              top: 71,
              child: GoldChip(
                label: context.l10n.programNow,
                color: VipColors.gold,
                textColor: VipColors.ink,
              ),
            ),
          if (kind == _Kind.talk)
            PositionedDirectional(
              end: 15,
              top: 71,
              child: GoldChip(
                label: context.l10n.programYourTalk,
                color: VipColors.orange,
                textColor: Colors.white,
              ),
            ),
        ],
      ),
    );
  }
}
