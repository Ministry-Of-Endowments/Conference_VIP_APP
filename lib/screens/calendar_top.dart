import 'package:flutter/material.dart';

import '../api/car_requests.dart';
import '../api/guest_calendar.dart';
import '../api/session.dart';
import '../api/stay.dart';
import '../api/travel.dart';
import '../app/agenda.dart';
import '../app/formats.dart';
import '../app/locale.dart';
import '../app/opens_to.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'my_car_screen.dart';
import 'my_trip_screen.dart';
import 'program_widgets.dart';
import 'request_details_screen.dart';
import 'stay_screen.dart';

// What stays above the guest's calendar: where they are now, the hotel, who
// receives them and their car, then the filters.

class CalendarContext extends StatelessWidget {
  const CalendarContext({super.key, required this.items, required this.now});

  final List<AgendaItem> items;
  final DateTime now;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The permanent car comes with the profile.
    listenable: Session.changes,
    builder: (context, _) {
      final cells = _cells(context.l10n);
      final status = GuestCalendarService.current.value?.status;
      return Column(
        children: [
          if (status != null) _Status(status),
          if (cells.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  for (final (i, c) in cells.indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(child: c),
                  ],
                ],
              ),
            ),
        ],
      );
    },
  );

  List<Widget> _cells(AppLocalizations l) {
    final hotel = StayService.current.value?.stay?.hotel ?? '';
    final officers =
        TravelService.current.value?.officers ?? const <ReceptionOfficer>[];
    // The one at the airport; a leader who accompanies the guest otherwise.
    final officer =
        officers.where((o) => !o.accompanying).firstOrNull ??
        officers.firstOrNull;
    final ride = items
        .where(
          (i) => i.car?.status == CarRequestStatus.approved && !i.isPast(now),
        )
        .firstOrNull;
    return [
      if (hotel.isNotEmpty)
        _Cell(
          id: 'hotel',
          icon: 'hotel',
          color: AgendaKind.hotel.color,
          label: l.calCtxHotel,
          value: hotel,
          page: () => const StayScreen(),
        ),
      if (officer != null && officer.name.isNotEmpty)
        _Cell(
          id: 'officer',
          icon: 'b_user',
          color: AgendaKind.flight.color,
          label: l.calCtxOfficer,
          value: officer.name,
          page: () => const MyTripScreen(),
        ),
      if (Persona.isVip && Persona.hasCar)
        _Cell(
          id: 'car',
          icon: 'b_car',
          color: AgendaKind.car.color,
          label: l.calCtxCar,
          value: Persona.plate,
          page: () => const MyCarScreen(),
        )
      else if (ride != null)
        _Cell(
          id: 'car',
          icon: 'b_car',
          color: AgendaKind.car.color,
          label: l.calCtxNextCar,
          value: '${formatDate(ride.day)} · ${formatClock(ride.start)}',
          fits: true,
          page: () => RequestDetailsScreen(request: ride.car!),
        ),
    ];
  }
}

/// Where the guest is, as the operations room has it: told, not an
/// appointment.
class _Status extends StatelessWidget {
  const _Status(this.status);

  final GuestStatus status;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      key: const ValueKey('context-status'),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 9),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: VipColors.success,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${l.calStatusNow}: ',
            style: body(size: 11, color: VipColors.textMuted),
          ),
          Expanded(
            child: ServerText(
              statusLabel(l, status),
              maxLines: 1,
              style: body(size: 12, weight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

/// The server's names are written for staff; these speak to the guest. A
/// status the app does not know keeps the server's name.
String statusLabel(AppLocalizations l, GuestStatus s) => switch (s.code) {
  'AwaitingArrival' => l.calStatusAwaiting,
  'ArrivedAtAirport' => l.calStatusAirport,
  'EnRouteToHotel' => l.calStatusToHotel,
  'CheckedIn' => l.calStatusHotel,
  'AtHall' => l.calStatusHall,
  'OnVisitOrRecreation' => l.calStatusVisit,
  'OnExternalErrand' => l.calStatusErrand,
  'CheckedOut' => l.calStatusCheckedOut,
  'LeftCountry' => l.calStatusLeft,
  _ =>
    AppLocale.isAr || s.nameEn.isEmpty
        ? (s.name.isEmpty ? s.nameEn : s.name)
        : s.nameEn,
};

class _Cell extends StatelessWidget {
  const _Cell({
    required this.id,
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.page,
    this.fits = false,
  });

  final String id;
  final String icon;
  final Color color;
  final String label;
  final String value;

  /// Shrinks instead of being cut: half a time says nothing.
  final bool fits;
  final Widget Function() page;

  @override
  Widget build(BuildContext context) {
    final style = body(size: 11, weight: FontWeight.w800);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: OpensTo(
        radius: 14,
        page: page,
        child: Container(
          key: ValueKey('context-$id'),
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            color: VipColors.surfaceCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: VipColors.borderSubtle),
          ),
          child: Row(
            children: [
              VipIcon(icon, size: 16, color: color),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: body(size: 9, color: VipColors.textMuted),
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (fits)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(value, style: style),
                      )
                    else
                      ServerText(value, maxLines: 1, style: style),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CalendarFilters extends StatelessWidget {
  const CalendarFilters({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final AgendaFilter value;
  final ValueChanged<AgendaFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          for (final (i, f) in AgendaFilter.values.indexed) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: _chip(f, switch (f) {
                AgendaFilter.all => l.calFilterAll,
                AgendaFilter.transport => l.calFilterTransport,
                AgendaFilter.program => l.calFilterProgram,
                AgendaFilter.mine => l.calFilterMine,
              }),
            ),
          ],
        ],
      ),
    );
  }

  Widget _chip(AgendaFilter f, String label) {
    final on = f == value;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        key: ValueKey('filter-${f.name}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(f),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? VipColors.goldFill(.18) : VipColors.surfaceCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: on ? VipColors.goldA(.7) : VipColors.borderSubtle,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: body(
                size: 12,
                weight: FontWeight.w800,
                color: on ? VipColors.goldAccent : VipColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
