import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/stay.dart';
import '../app/agenda.dart';
import '../app/formats.dart';
import '../app/locale.dart';
import '../app/schedule.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'agenda_widgets.dart';
import 'calendar_top.dart';
import 'program_widgets.dart';

/// The guest's calendar: a month with the days that have something marked, and
/// under it the picked day: the program with the guest's own part in it,
/// flights, hotel and car. Scrolling down folds the month to one week.
class CalendarView extends StatefulWidget {
  const CalendarView({super.key, required this.bottom, required this.now});

  /// Room to leave under the content.
  final double bottom;
  final DateTime Function() now;

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  final _scroll = ScrollController();

  /// The day the guest picked; until then the calendar chooses one.
  DateTime? _picked;

  AgendaFilter _filter = AgendaFilter.all;

  /// Which way the last change of day went, for the slide.
  bool _forward = true;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _pick(DateTime day, DateTime from) {
    if (day == from) return;
    HapticFeedback.selectionClick();
    setState(() {
      _forward = day.isAfter(from);
      _picked = day;
    });
  }

  bool get _folded => _scroll.hasClients && _scroll.offset > _foldBy / 2;
  double _foldBy = 0;

  /// One month on or back, or one week while the calendar is folded.
  void _page(int step, DateTime day, List<AgendaItem> items) {
    final DateTime to;
    if (_folded) {
      to = addDays(day, 7 * step);
    } else {
      final month = DateTime(day.year, day.month + step);
      final today = dateOnly(widget.now());
      bool inMonth(DateTime d) =>
          d.year == month.year && d.month == month.month;
      to = inMonth(today)
          ? today
          : items.map((i) => i.day).where(inMonth).firstOrNull ?? month;
    }
    if (_canPage(step, day, items)) _pick(to, day);
  }

  /// From the month of the first appointment to that of the last, and today's.
  bool _canPage(int step, DateTime day, List<AgendaItem> items) {
    final to = _folded
        ? addDays(day, 7 * step)
        : DateTime(day.year, day.month + step);
    final days = [dateOnly(widget.now()), for (final i in items) i.day];
    int index(DateTime d) => d.year * 12 + d.month;
    final target = index(to);
    return step > 0
        ? target <= days.map(index).reduce(math.max)
        : target >= days.map(index).reduce(math.min);
  }

  /// Never rests half folded.
  bool _settle(ScrollEndNotification n) {
    final at = _scroll.offset;
    if (n.depth != 0 || at <= 0 || at >= _foldBy) return false;
    final to = at > _foldBy / 2 ? _foldBy : 0.0;
    scheduleMicrotask(() {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(
        to,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    });
    return false;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Agenda.changes,
    builder: (context, _) => LiveClock(
      now: widget.now,
      select: LiveClock.byMinute,
      builder: (context, now) => Column(
        children: [
          CalendarContext(items: Agenda.items(), now: now),
          CalendarFilters(
            value: _filter,
            onChanged: (f) {
              if (f == _filter) return;
              HapticFeedback.selectionClick();
              setState(() => _filter = f);
            },
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, size) =>
                  _calendar(context, now, size.maxHeight),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _calendar(BuildContext context, DateTime now, double height) {
    final all = Agenda.items();
    // A filter never moves the day, nor the months one can go to.
    final day = _picked ?? openingDay(all, now);
    final items = all.where(_filter.shows).toList();
    final stay = StayService.current.value?.stay;
    final rows = MonthGrid.weeksOf(context, day);
    _foldBy = (rows - 1) * MonthGrid.rowHeight;
    return NotificationListener<ScrollEndNotification>(
      onNotification: _settle,
      child: RefreshIndicator(
        color: VipColors.gold,
        onRefresh: Agenda.refresh,
        child: CustomScrollView(
          key: const ValueKey('calendar'),
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // A month of six weeks grows out of one of five.
            TweenAnimationBuilder<double>(
              tween: Tween(end: rows.toDouble()),
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              builder: (context, shown, _) => SliverPersistentHeader(
                pinned: true,
                delegate: _MonthHeader(
                  rows: shown,
                  day: day,
                  today: dateOnly(now),
                  items: items,
                  stay: stay == null ? null : (stay.checkIn, stay.checkOut),
                  forward: _forward,
                  onPick: (d) => _pick(d, day),
                  onPage: (step) => _page(step, day, all),
                  canPage: (step) => _canPage(step, day, all),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: ConstrainedBox(
                // Enough to fold the month over a day with little in it.
                constraints: BoxConstraints(
                  minHeight: math.max(0, height - _MonthHeader.folded),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    widget.bottom + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _day(context, now, day, items, stay),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _day(
    BuildContext context,
    DateTime now,
    DateTime day,
    List<AgendaItem> all,
    HotelStay? stay,
  ) {
    final l = context.l10n;
    final items = [
      for (final i in all)
        if (i.day == day) i,
    ];
    final dayTitle = [
      for (final i in items)
        if (i.event case final e? when e.dayTitle.isNotEmpty) e.dayTitle,
    ].firstOrNull;
    final night = stay == null ? 0 : daysBetween(stay.checkIn, day) + 1;
    return [
      if (Agenda.failed.value.isNotEmpty) ...[
        const AgendaFailed(),
        const SizedBox(height: 14),
      ],
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(formatDay(day), style: display(size: 21)),
                ),
                if (dayTitle != null)
                  ServerText(
                    dayTitle,
                    maxLines: 1,
                    style: body(size: 11, color: VipColors.textTertiary),
                  ),
              ],
            ),
          ),
        ],
      ),
      if (stay != null && night >= 1 && night <= stay.nights) ...[
        const SizedBox(height: 10),
        Row(
          children: [
            VipIcon('hotel', size: 15, color: AgendaKind.hotel.color),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                l.calNight(
                  stay.hotel,
                  localDigits(night),
                  localDigits(stay.nights),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: body(size: 11, color: VipColors.textSecondary),
              ),
            ),
          ],
        ),
      ],
      const SizedBox(height: 16),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: const Interval(.5, 1, curve: Curves.easeInCubic),
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          children: [
            // The day that leaves takes no room and no taps.
            for (final p in previous)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(child: p),
              ),
            ?current,
          ],
        ),
        child: KeyedSubtree(
          key: ValueKey((day, _filter, items.isEmpty)),
          child: items.isEmpty
              ? _empty(context, day, all)
              : AgendaTimeline(items: items, now: now, forward: _forward),
        ),
      ),
    ];
  }

  Widget _empty(BuildContext context, DateTime day, List<AgendaItem> all) {
    final l = context.l10n;
    if (!Agenda.isSettled) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator(color: VipColors.gold)),
      );
    }
    // With a part missing, the day may only look empty: the notice above says
    // so, and has the way to try again.
    if (!AgendaSource.values.every(Agenda.isLoaded)) return const SizedBox();
    final near = nearestDay(all, day);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: VipColors.goldFill(0.08),
              shape: BoxShape.circle,
              border: Border.all(color: VipColors.goldA(0.45)),
            ),
            child: const VipIcon('cal', size: 24),
          ),
          const SizedBox(height: 14),
          Text(
            switch (_filter) {
              AgendaFilter.all => l.calNoneDay,
              AgendaFilter.transport => l.calNoneTransport,
              AgendaFilter.program => l.calNoneProgram,
              AgendaFilter.mine => l.calNoneMine,
            },
            textAlign: TextAlign.center,
            style: body(size: 14, weight: FontWeight.w800),
          ),
          if (near != null) ...[
            const SizedBox(height: 14),
            PressScale(
              onTap: () => _pick(near, day),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: VipColors.goldFill(0.12),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Text(
                  l.calNearest(formatDay(near)),
                  style: body(
                    size: 13,
                    weight: FontWeight.w800,
                    color: VipColors.goldAccent,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The pinned month. It folds up to the week of the picked day.
class _MonthHeader extends SliverPersistentHeaderDelegate {
  _MonthHeader({
    required this.rows,
    required this.day,
    required this.today,
    required this.items,
    required this.stay,
    required this.forward,
    required this.onPick,
    required this.onPage,
    required this.canPage,
  });

  static const _titleHeight = 50.0;
  static const _namesHeight = 24.0;

  /// Its border, the room under the weeks and the gap below the card.
  static const _rest = 18.0;
  static const _around = _titleHeight + _namesHeight + _rest;
  static const folded = _around + MonthGrid.rowHeight;

  final double rows;
  final DateTime day;
  final DateTime today;
  final List<AgendaItem> items;
  final (DateTime, DateTime)? stay;
  final bool forward;
  final ValueChanged<DateTime> onPick;
  final ValueChanged<int> onPage;
  final bool Function(int step) canPage;

  @override
  double get minExtent => folded;

  @override
  double get maxExtent => _around + rows * MonthGrid.rowHeight;

  @override
  bool shouldRebuild(_MonthHeader old) => true;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) {
    final l = context.l10n;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final range = maxExtent - minExtent;
    final fold = range <= 0 ? 0.0 : (shrink / range).clamp(0.0, 1.0);
    final week = fold > .5;
    final weeks = rows - (rows - 1) * fold;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: ColoredBox(
        color: VipColors.bgBase.withValues(alpha: fold > 0 ? 1 : 0),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: GestureDetector(
            // The next page comes from the end side.
            onHorizontalDragEnd: (d) {
              final v = d.primaryVelocity ?? 0;
              if (v.abs() > 120) onPage((v > 0) == rtl ? 1 : -1);
            },
            child: VipCard(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                children: [
                  SizedBox(
                    height: _titleHeight,
                    child: Row(
                      children: [
                        const SizedBox(width: 8),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 240),
                            child: Align(
                              key: ValueKey((day.year, day.month)),
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                formatMonth(day),
                                style: display(
                                  size: 19,
                                  color: VipColors.goldText,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (day != today)
                          PressScale(
                            onTap: () => onPick(today),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                l.calToday,
                                style: body(
                                  size: 12,
                                  weight: FontWeight.w800,
                                  color: VipColors.goldAccent,
                                ),
                              ),
                            ),
                          ),
                        _Arrow(
                          label: week ? l.calPrevWeek : l.calPrevMonth,
                          forward: false,
                          onTap: canPage(-1) ? () => onPage(-1) : null,
                        ),
                        _Arrow(
                          label: week ? l.calNextWeek : l.calNextMonth,
                          forward: true,
                          onTap: canPage(1) ? () => onPage(1) : null,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: _namesHeight,
                    child: Row(
                      children: [
                        for (final name in MonthGrid.dayNames(context))
                          Expanded(
                            child: Center(
                              child: ExcludeSemantics(
                                child: Text(
                                  name,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.visible,
                                  style: body(
                                    size: 10,
                                    color: VipColors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: weeks * MonthGrid.rowHeight,
                    child: ClipRect(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        layoutBuilder: (current, previous) => Stack(
                          fit: StackFit.expand,
                          children: [...previous, ?current],
                        ),
                        transitionBuilder: (child, a) {
                          final comes =
                              child.key == ValueKey((day.year, day.month));
                          final fromLeft = (forward == rtl) == comes;
                          return FadeTransition(
                            opacity: a,
                            child: SlideTransition(
                              position: Tween(
                                begin: Offset(fromLeft ? -.25 : .25, 0),
                                end: Offset.zero,
                              ).animate(a),
                              child: child,
                            ),
                          );
                        },
                        child: MonthGrid(
                          key: ValueKey((day.year, day.month)),
                          day: day,
                          today: today,
                          items: items,
                          stay: stay,
                          fold: fold,
                          onPick: onPick,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.label, required this.forward, this.onTap});

  final String label;
  final bool forward;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // The chevron is drawn pointing to the end side; VipIcon mirrors it.
    const icon = VipIcon('b_chev', size: 16);
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: PressScale(
        onTap: onTap,
        child: AnimatedOpacity(
          opacity: onTap == null ? .25 : 1,
          duration: const Duration(milliseconds: 200),
          child: SizedBox.square(
            dimension: 40,
            child: Center(
              child: forward ? icon : Transform.flip(flipX: true, child: icon),
            ),
          ),
        ),
      ),
    );
  }
}

/// The weeks of the month of [day], with the days around it that fill them.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.day,
    required this.today,
    required this.items,
    required this.onPick,
    this.stay,
    this.fold = 0,
  });

  static const rowHeight = 50.0;

  final DateTime day;
  final DateTime today;
  final List<AgendaItem> items;
  final (DateTime, DateTime)? stay;

  /// 0 shows every week, 1 only the week of [day].
  final double fold;
  final ValueChanged<DateTime> onPick;

  /// Saturday in Arabic, Sunday in English.
  static int _firstWeekday(BuildContext context) =>
      MaterialLocalizations.of(context).firstDayOfWeekIndex;

  static int _before(BuildContext context, DateTime month) =>
      (DateTime(month.year, month.month).weekday % 7 -
          _firstWeekday(context) +
          7) %
      7;

  static int weeksOf(BuildContext context, DateTime month) {
    final days = DateTime(month.year, month.month + 1, 0).day;
    return ((_before(context, month) + days) / 7).ceil();
  }

  static List<String> dayNames(BuildContext context) {
    const ar = ['أحد', 'اثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت'];
    const en = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final first = _firstWeekday(context);
    final names = AppLocale.isAr ? ar : en;
    return [for (var i = 0; i < 7; i++) names[(first + i) % 7]];
  }

  @override
  Widget build(BuildContext context) {
    final before = _before(context, day);
    final start = DateTime(day.year, day.month, 1 - before);
    final weeks = weeksOf(context, day);
    final row = (before + day.day - 1) ~/ 7;
    final byDay = <DateTime, List<AgendaItem>>{};
    for (final i in items) {
      byDay.putIfAbsent(i.day, () => []).add(i);
    }
    return OverflowBox(
      alignment: Alignment.topCenter,
      minHeight: 0,
      maxHeight: weeks * rowHeight,
      child: Transform.translate(
        offset: Offset(0, -row * rowHeight * fold),
        child: Column(
          children: [
            for (var w = 0; w < weeks; w++)
              // Weeks that fold away take no taps and no reader focus.
              ExcludeSemantics(
                excluding: fold > .5 && w != row,
                child: Opacity(
                  opacity: w == row ? 1 : 1 - fold,
                  child: SizedBox(
                    height: rowHeight,
                    child: Row(
                      children: [
                        for (var d = 0; d < 7; d++)
                          Expanded(
                            child: _cell(
                              context,
                              addDays(start, w * 7 + d),
                              byDay,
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

  Widget _cell(
    BuildContext context,
    DateTime d,
    Map<DateTime, List<AgendaItem>> byDay,
  ) {
    final here = byDay[d] ?? const <AgendaItem>[];
    final kinds = {for (final i in here) i.kind};
    final selected = d == day;
    final isToday = d == today;
    final inMonth = d.month == day.month;
    final count = here.length;
    return Semantics(
      button: true,
      selected: selected,
      label: [
        formatDay(d),
        if (isToday) context.l10n.calToday,
        if (count > 0) context.l10n.calCount(count, localDigits(count)),
      ].join('، '),
      excludeSemantics: true,
      onTap: () => onPick(d),
      child: GestureDetector(
        key: ValueKey('day-${d.year}-${d.month}-${d.day}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => onPick(d),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            if (stay case (final a, final b)
                when !d.isBefore(a) && !d.isAfter(b) && a != b)
              Positioned.fill(
                top: 3,
                bottom: rowHeight - 37,
                child: LayoutBuilder(
                  builder: (context, box) {
                    // From the middle of the first day to that of the last.
                    const round = Radius.circular(17);
                    final cut = box.maxWidth / 2 - 17;
                    return Container(
                      margin: EdgeInsetsDirectional.only(
                        start: d == a ? cut : 0,
                        end: d == b ? cut : 0,
                      ),
                      decoration: BoxDecoration(
                        color: AgendaKind.hotel.color.withValues(
                          alpha: AppTheme.isLight ? .12 : .16,
                        ),
                        borderRadius: BorderRadiusDirectional.horizontal(
                          start: d == a ? round : Radius.zero,
                          end: d == b ? round : Radius.zero,
                        ),
                      ),
                    );
                  },
                ),
              ),
            Positioned(
              top: 3,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutBack,
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? VipColors.action
                      : VipColors.action.withValues(alpha: 0),
                  border: Border.all(
                    color: isToday
                        ? VipColors.gold
                        : VipColors.gold.withValues(alpha: 0),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  localDigits(d.day),
                  style: body(
                    size: 14,
                    height: 1,
                    weight: count > 0 || isToday
                        ? FontWeight.w800
                        : FontWeight.w400,
                    color: selected
                        ? VipColors.onAction
                        : !inMonth
                        ? VipColors.textMuted.withValues(alpha: .5)
                        : count > 0
                        ? VipColors.textPrimary
                        : VipColors.textMuted,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final k in AgendaKind.values)
                    if (kinds.contains(k))
                      Container(
                        width: 5,
                        height: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: k.color.withValues(alpha: inMonth ? 1 : .5),
                          shape: BoxShape.circle,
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
