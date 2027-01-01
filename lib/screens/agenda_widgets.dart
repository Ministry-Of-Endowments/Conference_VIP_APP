import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../api/program.dart';
import '../app/agenda.dart';
import '../app/formats.dart';
import '../app/locale.dart';
import '../app/opens_to.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'my_trip_screen.dart';
import 'program_event_screen.dart';
import 'program_widgets.dart';
import 'request_details_screen.dart';
import 'request_status.dart';
import 'stay_screen.dart';

// Shared by the guest's calendar and the conference program.

class AgendaNotice extends StatelessWidget {
  const AgendaNotice({
    super.key,
    required this.icon,
    required this.title,
    this.text,
    this.action,
  });

  final String icon;
  final String title;
  final String? text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => VipCard(
    radius: 18,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Row(
      children: [
        VipIcon(icon, size: 18),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: body(size: 12, weight: FontWeight.w800)),
              if (text != null) ...[
                const SizedBox(height: 4),
                Text(
                  text!,
                  style: body(size: 11, color: VipColors.textTertiary),
                ),
              ],
            ],
          ),
        ),
        ?action,
      ],
    ),
  );
}

/// What could not load, how old what shows of it is, and a way to load only
/// that again.
class AgendaFailed extends StatefulWidget {
  const AgendaFailed({super.key, this.of = const {...AgendaSource.values}});

  /// The sources the screen shows.
  final Set<AgendaSource> of;

  @override
  State<AgendaFailed> createState() => _AgendaFailedState();
}

class _AgendaFailedState extends State<AgendaFailed> {
  bool _loading = false;

  Future<void> _retry() async {
    if (_loading) return;
    setState(() => _loading = true);
    await Agenda.refresh(Agenda.failed.value.intersection(widget.of));
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final at = Agenda.staleSince;
    return AgendaNotice(
      icon: 'alert',
      title: l.calLoadFailed(
        [
          for (final s in AgendaSource.values)
            if (widget.of.contains(s) && Agenda.failed.value.contains(s))
              switch (s) {
                AgendaSource.program => l.calSourceProgram,
                AgendaSource.trip => l.calSourceTrip,
                AgendaSource.stay => l.calSourceStay,
                AgendaSource.cars => l.calSourceCars,
                AgendaSource.appointments => l.calSourceAppointments,
              },
        ].join(tr('، ', ', ')),
      ),
      text: at == null ? null : l.calUpdatedAt(formatClock(at)),
      action: SizedBox(
        width: 92,
        child: Center(
          child: _loading
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: VipColors.gold,
                  ),
                )
              : PressScale(
                  onTap: _retry,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l.myReqRetry,
                      style: body(
                        size: 12,
                        weight: FontWeight.w800,
                        color: VipColors.goldAccent,
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// The appointments of one day along a rail.
class AgendaTimeline extends StatelessWidget {
  const AgendaTimeline({
    super.key,
    required this.items,
    required this.now,
    required this.forward,
    this.showClashes = true,
  });

  final List<AgendaItem> items;
  final DateTime now;
  final bool forward;

  /// Off on the conference's own program: a clash is about the guest's day.
  final bool showClashes;

  @override
  Widget build(BuildContext context) {
    final side = (Directionality.of(context) == TextDirection.rtl) == forward
        ? -1.0
        : 1.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++)
          FadeSlideIn(
            key: ValueKey(items[i].id),
            delay: Duration(milliseconds: 40 + math.min(i, 6) * 55),
            offset: Offset(.06 * side, 0),
            duration: const Duration(milliseconds: 420),
            child: _Entry(
              item: items[i],
              now: now,
              clash: showClashes && items[i].conflicts.isNotEmpty,
            ),
          ),
        if (!items.any((i) => i.isAbroad)) ...[
          const SizedBox(height: 6),
          Text(
            context.l10n.calTimes,
            textAlign: TextAlign.center,
            style: body(size: 10, color: VipColors.textMuted),
          ),
        ],
      ],
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({required this.item, required this.now, required this.clash});

  final AgendaItem item;
  final DateTime now;
  final bool clash;

  @override
  Widget build(BuildContext context) {
    final running = item.isRunning(now);
    final color = item.kind.color;
    final [clock, period] = formatClock(item.start).split(' ');
    return Opacity(
      opacity: item.isPast(now) ? .5 : 1,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 52,
              child: item.allDay
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              clock,
                              style: display(
                                size: 18,
                                height: 1.2,
                                color: running
                                    ? VipColors.goldText
                                    : VipColors.textSecondary,
                              ),
                            ),
                          ),
                          Text(
                            period,
                            style: body(size: 10, color: VipColors.textMuted),
                          ),
                        ],
                      ),
                    ),
            ),
            SizedBox(
              width: 24,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Positioned.fill(
                    child: Center(
                      child: Container(
                        width: 2,
                        color: VipColors.borderDefault,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 18,
                    child: running
                        ? NowNode(color: color)
                        : Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: item.personal ? color : VipColors.bgBase,
                              shape: BoxShape.circle,
                              border: Border.all(color: color, width: 1.5),
                            ),
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OpensTo(
                  radius: 18,
                  page: () => switch (item.kind) {
                    AgendaKind.session || AgendaKind.visit =>
                      ProgramEventScreen(ProgramRef(item.event!.id)),
                    AgendaKind.flight => const MyTripScreen(),
                    AgendaKind.hotel => const StayScreen(),
                    AgendaKind.car => RequestDetailsScreen(request: item.car!),
                    AgendaKind.appointment => AppointmentScreen(
                      item.appointment!.id,
                    ),
                  },
                  child: _card(context, running),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context, bool running) {
    final l = context.l10n;
    final event = item.event;
    final mine = event?.mine;
    final end = item.end;
    final place =
        (event != null || item.appointment != null) && item.place.isEmpty
        ? l.calPlaceLater
        : item.place;
    final chips = [
      if (running)
        GoldChip(
          label: l.programNow,
          color: VipColors.gold,
          textColor: VipColors.ink,
        ),
      if (mine != null)
        GoldChip(
          label: roleLabel(l, mine.role),
          color: VipColors.orange,
          textColor: Colors.white,
        ),
      if (event?.departure case final d?)
        GoldChip(
          label: l.calLeaves(formatClock(d)),
          color: AgendaKind.visit.color.withValues(alpha: .14),
          textColor: AgendaKind.visit.color,
        ),
      if (item.appointment != null)
        GoldChip(
          label: l.calPrivate,
          color: item.kind.color.withValues(alpha: .14),
          textColor: item.kind.color,
        ),
      if (item.car case final r?) RequestStatusBadge(status: r.status),
      if (item.endsLater) GoldChip(label: l.calEndsNextDay),
      if (clash)
        GoldChip(
          label: l.calConflict,
          color: VipColors.danger.withValues(alpha: .14),
          textColor: VipColors.danger,
        ),
    ];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: running ? VipColors.surfaceHighlight : VipColors.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: clash
              ? VipColors.danger.withValues(alpha: .5)
              : mine != null
              ? VipColors.orange.withValues(alpha: .7)
              : running
              ? VipColors.goldA(.45)
              : VipColors.borderSubtle,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ServerText(
                  item.title,
                  maxLines: 2,
                  style: body(size: 14, weight: FontWeight.w800, height: 1.4),
                ),
                if (place.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  ServerText(
                    place,
                    maxLines: 1,
                    style: body(size: 11, color: VipColors.textTertiary),
                  ),
                ],
                if (end != null && end.isAfter(item.start)) ...[
                  const SizedBox(height: 5),
                  Text(
                    l.calUntil(formatClock(end)),
                    style: body(size: 11, color: VipColors.textMuted),
                  ),
                ],
                if (chips.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(spacing: 6, runSpacing: 6, children: chips),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: item.kind.color.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(11),
            ),
            child: VipIcon(item.kind.icon, size: 17, color: item.kind.color),
          ),
        ],
      ),
    );
  }
}
