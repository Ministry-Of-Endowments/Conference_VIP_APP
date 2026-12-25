import 'package:flutter/material.dart';

import '../api/program.dart';
import '../app/agenda.dart';
import '../app/formats.dart';
import '../app/locale.dart';
import '../app/schedule.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'agenda_widgets.dart';
import 'support_widgets.dart';

/// The conference's own program, the same for every guest, by day. The
/// guest's part in it is marked; flights, hotel and car are only on the
/// guest's calendar.
class ProgramView extends StatefulWidget {
  const ProgramView({
    super.key,
    required this.day,
    required this.onDay,
    required this.bottom,
    required this.now,
  });

  /// The day the guest picked, if any.
  final DateTime? day;
  final ValueChanged<DateTime> onDay;

  /// Room to leave under the content.
  final double bottom;
  final DateTime Function() now;

  @override
  State<ProgramView> createState() => _ProgramViewState();
}

/// The day to open: today or the next one with events, or else the last.
DateTime programDay(List<DateTime> days, DateTime now) {
  final today = dateOnly(now);
  return days.where((d) => !d.isBefore(today)).firstOrNull ?? days.last;
}

class _ProgramViewState extends State<ProgramView> {
  static const _only = {AgendaSource.program};

  bool _forward = true;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return RefreshIndicator(
      color: VipColors.gold,
      onRefresh: () => Agenda.refresh(_only),
      child: ListenableBuilder(
        listenable: Agenda.changes,
        builder: (context, _) => LiveClock(
          now: widget.now,
          select: LiveClock.byMinute,
          builder: (context, now) => ListView(
            key: const ValueKey('program'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              16,
              4,
              16,
              widget.bottom + MediaQuery.paddingOf(context).bottom,
            ),
            children: _content(l, now),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(AppLocalizations l, DateTime now) {
    final failed = Agenda.failed.value.contains(AgendaSource.program);
    final events = ProgramService.current.value;
    if (events == null) {
      return [
        if (failed)
          EmptyState(
            icon: 'cal',
            title: l.progLoadFailed,
            action: l.myReqRetry,
            onAction: () => Agenda.refresh(_only),
          )
        else
          const SizedBox(
            height: 320,
            child: Center(
              child: CircularProgressIndicator(color: VipColors.gold),
            ),
          ),
      ];
    }
    if (events.isEmpty) {
      return [
        EmptyState(
          icon: 'cal',
          title: l.calNoProgram,
          text: l.calNoProgramText,
        ),
      ];
    }
    final items = agendaItems(program: events);
    // In order: the items are.
    final days = {for (final i in items) i.day}.toList();
    // The picked day may have left the program meanwhile.
    final day = days.contains(widget.day) ? widget.day! : programDay(days, now);
    final tabs = [
      for (final d in days)
        _DayTab(
          key: ValueKey('tab-${d.year}-${d.month}-${d.day}'),
          day: d,
          title: [
            for (final i in items)
              if (i.day == d && i.event!.dayTitle.isNotEmpty) i.event!.dayTitle,
          ].firstOrNull,
          selected: d == day,
          onTap: () {
            setState(() => _forward = d.isAfter(day));
            widget.onDay(d);
          },
        ),
    ];
    return [
      if (failed) ...[
        const AgendaFailed(of: _only),
        const SizedBox(height: 14),
      ],
      if (tabs.length <= 2)
        Row(
          children: [
            for (final (i, tab) in tabs.indexed) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(child: tab),
            ],
          ],
        )
      else
        _DayStrip(tabs: tabs, selected: days.indexOf(day)),
      const SizedBox(height: 20),
      KeyedSubtree(
        key: ValueKey(day),
        child: AgendaTimeline(
          items: [
            for (final i in items)
              if (i.day == day) i,
          ],
          now: now,
          forward: _forward,
          showClashes: false,
        ),
      ),
    ];
  }
}

/// More days than fit side by side. It keeps the picked one in view.
class _DayStrip extends StatefulWidget {
  const _DayStrip({required this.tabs, required this.selected});

  final List<Widget> tabs;
  final int selected;

  @override
  State<_DayStrip> createState() => _DayStripState();
}

class _DayStripState extends State<_DayStrip> {
  final _selected = GlobalKey();

  @override
  void initState() {
    super.initState();
    _show(Duration.zero);
  }

  @override
  void didUpdateWidget(_DayStrip old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) {
      _show(const Duration(milliseconds: 320));
    }
  }

  void _show(Duration duration) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final tab = _selected.currentContext?.findRenderObject();
        if (tab == null || !mounted) return;
        // Only this strip moves, not the page around it.
        _scroll.position.ensureVisible(
          tab,
          alignment: .5,
          duration: duration,
          curve: Curves.easeOutCubic,
        );
      });

  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: _scroll,
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: Row(
      children: [
        for (final (i, tab) in widget.tabs.indexed) ...[
          if (i > 0) const SizedBox(width: 10),
          SizedBox(
            key: i == widget.selected ? _selected : null,
            width: 148,
            child: tab,
          ),
        ],
      ],
    ),
  );
}

/// Day tab 84 tall: the big date number at the end, day name and caption at
/// the start.
class _DayTab extends StatelessWidget {
  const _DayTab({
    super.key,
    required this.day,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final DateTime day;
  final String? title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const d = Duration(milliseconds: 320);
    final fg = selected ? VipColors.onAction : VipColors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      label: formatDay(day),
      excludeSemantics: true,
      onTap: onTap,
      child: PressScale(
        onTap: onTap,
        child: AnimatedContainer(
          duration: d,
          curve: Curves.easeOutCubic,
          height: 84,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            color: selected ? VipColors.action : VipColors.surfaceCard,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? VipColors.action : VipColors.borderSubtle,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatWeekday(day),
                      style: body(size: 13, weight: FontWeight.w800, color: fg),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      title ?? formatMonth(day),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: body(
                        size: 11,
                        color: selected
                            ? VipColors.onAction
                            : VipColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              MediaQuery.withNoTextScaling(
                child: Text(
                  localDigits(day.day),
                  style: display(size: 40, color: fg, height: 1.2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
