import 'dart:async';

import 'package:flutter/material.dart';

import '../api/guest_calendar.dart';
import '../api/program.dart';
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
/// speaks. It opens from the calendar or from a notification.
class ProgramEventScreen extends StatelessWidget {
  const ProgramEventScreen(this.event, {super.key, this.now = cairoNow});

  final ProgramRef event;

  /// The clock, so tests can fix the time.
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) => _DetailsPage(
    source: AgendaSource.program,
    now: now,
    find: () {
      final events = ProgramService.current.value;
      final e = events == null ? null : event.find(events);
      return e == null
          ? null
          : Agenda.items().firstWhere((i) => i.event?.id == e.id);
    },
    parts: _parts,
  );

  static List<Widget> _parts(
    AppLocalizations l,
    AgendaItem item,
    DateTime now,
  ) {
    final e = item.event!;
    final mine = e.mine;
    final people = [
      // The chair may be only a name, not a guest.
      if (e.chair.isNotEmpty &&
          !e.people.any((p) => p.role == ProgramRole.chair))
        ProgramPart(id: -1, role: ProgramRole.chair, name: e.chair),
      ...e.people,
    ];
    return [
      _Hero(
        item: item,
        now: now,
        type: typeLabel(l, e),
        departure: e.departure,
        seat: GuestCalendarService.current.value?.seats[e.id],
      ),
      ?_clash(l, item),
      if (mine != null)
        _Banner(
          icon: 'b_user',
          color: VipColors.orange,
          title: '${l.calYourPart} · ${roleLabel(l, mine.role)}',
          text: mine.paper,
        ),
      ?_about(l.calAbout, e.description),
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
    ];
  }
}

/// An appointment staff made for this guest.
class AppointmentScreen extends StatelessWidget {
  const AppointmentScreen(this.id, {super.key, this.now = cairoNow});

  final int id;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) => _DetailsPage(
    source: AgendaSource.appointments,
    now: now,
    find: () =>
        Agenda.items().where((i) => i.appointment?.id == id).firstOrNull,
    parts: (l, item, now) => [
      _Hero(item: item, now: now, type: l.calPrivate),
      ?_clash(l, item),
      ?_about(l.calAboutAppointment, item.appointment!.description),
    ],
  );
}

Widget? _clash(AppLocalizations l, AgendaItem item) => item.conflicts.isEmpty
    ? null
    : _Banner(
        icon: 'alert',
        color: VipColors.danger,
        title: l.calConflictWith(item.conflicts.join(tr('، ', ', '))),
      );

Widget? _about(String title, String text) => text.isEmpty
    ? null
    : _Section(
        title: title,
        child: ServerText(
          text,
          style: body(size: 13, color: VipColors.textSecondary, height: 1.8),
        ),
      );

/// Loads its [source] again as it opens, and says so when the item is no
/// longer there.
class _DetailsPage extends StatefulWidget {
  const _DetailsPage({
    required this.source,
    required this.now,
    required this.find,
    required this.parts,
  });

  final AgendaSource source;
  final DateTime Function() now;
  final AgendaItem? Function() find;
  final List<Widget> Function(AppLocalizations, AgendaItem, DateTime) parts;

  @override
  State<_DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<_DetailsPage> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    // The seat comes with the appointments, and the item does not wait for it.
    if (!Agenda.isLoaded(AgendaSource.appointments)) _loadSeat();
    _refresh();
  }

  void _loadSeat() {
    if (widget.source == AgendaSource.appointments) return;
    unawaited(Agenda.refresh(const {AgendaSource.appointments}));
  }

  Future<void> _load() {
    setState(() => _loading = true);
    _loadSeat();
    return _refresh();
  }

  Future<void> _refresh() async {
    await Agenda.refresh({widget.source});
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
                  listenable: Agenda.changes,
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
    final item = widget.find();
    if (item != null) {
      final parts = [
        ...widget.parts(l, item, now),
        if (!item.isPast(now))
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
      if (Agenda.failed.value.contains(widget.source))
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
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.item,
    required this.now,
    required this.type,
    this.departure,
    this.seat,
  });

  final AgendaItem item;
  final DateTime now;
  final String type;
  final DateTime? departure;
  final MySeat? seat;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final color = item.kind.color;
    final start = item.start;
    final end = item.end;
    final times = end != null && end.isAfter(start)
        ? '${formatClock(start)} – ${formatClock(end)}'
        : formatClock(start);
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
              item.title,
              style: display(size: 24, height: 1.4),
            ),
          ),
          const SizedBox(height: 18),
          if (departure case final d?) ...[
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
          _Line(icon: 'cal', title: formatDay(start)),
          const SizedBox(height: 12),
          _Line(
            icon: 'b_clock',
            title: times,
            sub: item.endsLater ? l.calEndsNextDay : l.calCairoTime,
          ),
          const SizedBox(height: 12),
          _Line(
            icon: 'pin_gold',
            title: item.place.isEmpty ? l.calPlaceLater : item.place,
            muted: item.place.isEmpty,
          ),
          if (seat case final s?) ...[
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
