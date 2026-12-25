import 'dart:async';

import 'package:flutter/material.dart';

import '../api/program.dart';
import '../api/seating.dart';
import '../app/agenda.dart';
import '../app/cairo_time.dart';
import '../app/formats.dart';
import '../app/locale.dart';
import '../app/persona.dart';
import '../app/schedule.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'car_entry.dart';
import 'program_widgets.dart';
import 'support_widgets.dart';

/// One event of the program: when, where, the guest's own part and who
/// speaks. It opens from the calendar or from a notification, loads the
/// program again, and says so when the event is no longer on it.
class ProgramEventScreen extends StatefulWidget {
  const ProgramEventScreen(this.event, {super.key, this.now = cairoNow});

  final ProgramRef event;

  /// The clock, so tests can fix the time.
  final DateTime Function() now;

  @override
  State<ProgramEventScreen> createState() => _ProgramEventScreenState();
}

class _ProgramEventScreenState extends State<ProgramEventScreen> {
  static final _changes = Listenable.merge([
    Agenda.changes,
    SeatingService.current,
  ]);

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loading = true;
    _refresh();
  }

  Future<void> _load() {
    setState(() => _loading = true);
    return _refresh();
  }

  Future<void> _refresh() async {
    // The seat comes when it comes; the event does not wait for it.
    unawaited(SeatingService.refresh());
    await Agenda.refresh(const {AgendaSource.program});
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            VipTopBar(title: l.calEventTitle),
            Expanded(
              child: RefreshIndicator(
                color: VipColors.gold,
                onRefresh: _load,
                child: ListenableBuilder(
                  listenable: _changes,
                  builder: (context, _) => LiveClock(
                    now: widget.now,
                    select: LiveClock.byMinute,
                    builder: (context, now) => ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        16,
                        2,
                        16,
                        24 + MediaQuery.paddingOf(context).bottom,
                      ),
                      children: _content(l, now),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(AppLocalizations l, DateTime now) {
    final events = ProgramService.current.value;
    final event = events == null ? null : widget.event.find(events);
    if (event != null) return _event(l, event, now);
    // An old copy may not have it yet: only a fresh one can say it is gone.
    if (_loading) {
      return const [
        SizedBox(
          height: 320,
          child: Center(
            child: CircularProgressIndicator(color: VipColors.gold),
          ),
        ),
      ];
    }
    return [
      if (Agenda.failed.value.contains(AgendaSource.program))
        EmptyState(
          icon: 'cal',
          title: l.calEventFailed,
          action: l.myReqRetry,
          onAction: _load,
        )
      else
        EmptyState(
          icon: 'cal',
          title: l.calGone,
          text: l.calGoneText,
          action: l.calBack,
          onAction: () => Navigator.of(context).maybePop(),
        ),
    ];
  }

  List<Widget> _event(AppLocalizations l, ProgramEvent e, DateTime now) {
    final item = Agenda.items().firstWhere((i) => i.event?.id == e.id);
    final past = item.isPast(now);
    final mine = e.mine;
    final people = [
      // The chair may be only a name, not a guest.
      if (e.chair.isNotEmpty &&
          !e.people.any((p) => p.role == ProgramRole.chair))
        ProgramPart(id: -1, role: ProgramRole.chair, name: e.chair),
      ...e.people,
    ];
    final parts = [
      _Hero(event: e, item: item, now: now),
      if (item.conflicts.isNotEmpty)
        _Banner(
          icon: 'alert',
          color: VipColors.danger,
          title: l.calConflictWith(item.conflicts.join(tr('، ', ', '))),
        ),
      if (mine != null)
        _Banner(
          icon: 'b_user',
          color: VipColors.orange,
          title: '${l.calYourPart} · ${roleLabel(l, mine.role)}',
          text: mine.paper,
        ),
      if (e.description.isNotEmpty)
        _Section(
          title: l.calAbout,
          child: ServerText(
            e.description,
            style: body(size: 13, color: VipColors.textSecondary, height: 1.8),
          ),
        ),
      if (people.isNotEmpty)
        _Section(
          title: l.calSpeakers,
          child: Column(
            children: [
              for (final (i, p) in people.indexed) ...[
                if (i > 0) const SizedBox(height: 14),
                _Person(p),
              ],
            ],
          ),
        ),
      if (!past)
        GoldButton(
          label: Persona.isVip ? l.homeMyCar : l.homeRequestCar,
          onTap: () => Navigator.of(context).push(vipRoute(carEntryScreen())),
        ),
    ];
    return [
      for (final (i, part) in parts.indexed) ...[
        if (i > 0) const SizedBox(height: 14),
        FadeSlideIn(
          delay: Duration(milliseconds: 60 * i),
          child: part,
        ),
      ],
    ];
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.event, required this.item, required this.now});

  final ProgramEvent event;
  final AgendaItem item;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final color = item.kind.color;
    final type = typeLabel(l, event);
    final times = event.end.isAfter(event.start)
        ? '${formatClock(event.start)} – ${formatClock(event.end)}'
        : formatClock(event.start);
    return VipCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (type.isNotEmpty)
                GoldChip(
                  label: type,
                  color: color.withValues(alpha: .14),
                  textColor: color,
                ),
              if (item.isRunning(now))
                GoldChip(
                  label: l.programNow,
                  color: VipColors.gold,
                  textColor: VipColors.ink,
                )
              else if (item.isPast(now))
                GoldChip(
                  label: l.calEnded,
                  color: VipColors.surfaceHighlight,
                  textColor: VipColors.textTertiary,
                ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ServerText(
              event.title,
              style: display(size: 24, height: 1.4),
            ),
          ),
          const SizedBox(height: 18),
          if (event.departure case final d?) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: color.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  VipIcon('b_car', size: 18, color: color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l.calLeaves(
                        dateOnly(d) == item.day
                            ? formatClock(d)
                            : '${formatDay(d)} · ${formatClock(d)}',
                      ),
                      style: body(
                        size: 14,
                        weight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          _Line(icon: 'cal', title: formatDay(event.start)),
          const SizedBox(height: 12),
          _Line(
            icon: 'b_clock',
            title: times,
            sub: item.endsLater ? l.calEndsNextDay : l.calCairoTime,
          ),
          const SizedBox(height: 12),
          _Line(
            icon: 'pin_gold',
            title: event.venue.isEmpty ? l.calPlaceLater : event.venue,
            muted: event.venue.isEmpty,
          ),
          if (SeatingService.of(event.id) case final s?) ...[
            const SizedBox(height: 12),
            _Line(
              icon: 'b_star',
              title: s.row.isEmpty
                  ? l.calSeat(localDigits(s.seat))
                  : l.calRowSeat(localDigits(s.row), localDigits(s.seat)),
              sub: l.calYourSeat,
            ),
          ],
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.icon,
    required this.title,
    this.sub,
    this.muted = false,
  });

  final String icon;
  final String title;
  final String? sub;
  final bool muted;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: VipColors.goldFill(.1),
          borderRadius: BorderRadius.circular(11),
        ),
        child: VipIcon(icon, size: 18),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ServerText(
              title,
              style: body(
                size: 14,
                weight: muted ? FontWeight.w400 : FontWeight.w700,
                color: muted ? VipColors.textMuted : null,
              ),
            ),
            if (sub != null) ...[
              const SizedBox(height: 3),
              Text(sub!, style: body(size: 11, color: VipColors.textMuted)),
            ],
          ],
        ),
      ),
    ],
  );
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.icon,
    required this.color,
    required this.title,
    this.text = '',
  });

  final String icon;
  final Color color;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Color.alphaBlend(
        color.withValues(alpha: .1),
        VipColors.surfaceCard,
      ),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: color.withValues(alpha: .5)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VipIcon(icon, size: 18, color: color),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: body(size: 13, weight: FontWeight.w800, height: 1.5),
              ),
              if (text.isNotEmpty) ...[
                const SizedBox(height: 4),
                ServerText(
                  text,
                  style: body(
                    size: 12,
                    color: VipColors.textSecondary,
                    height: 1.6,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
        child: Text(
          title,
          style: body(
            size: 13,
            weight: FontWeight.w800,
            color: VipColors.textSecondary,
          ),
        ),
      ),
      VipCard(radius: 18, padding: const EdgeInsets.all(16), child: child),
    ],
  );
}

class _Person extends StatelessWidget {
  const _Person(this.part);

  final ProgramPart part;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: VipColors.goldFill(.12),
          shape: BoxShape.circle,
        ),
        child: const VipIcon('b_user', size: 17),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ServerText(
              part.name,
              style: body(size: 13, weight: FontWeight.w800, height: 1.4),
            ),
            const SizedBox(height: 3),
            ServerText(
              [
                roleLabel(context.l10n, part.role),
                if (part.paper.isNotEmpty) part.paper,
              ].join(' · '),
              style: body(size: 11, color: VipColors.textTertiary, height: 1.6),
            ),
          ],
        ),
      ),
    ],
  );
}
