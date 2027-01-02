import 'package:flutter/widgets.dart';

import '../api/car_requests.dart';
import '../api/guest_calendar.dart';
import '../api/program.dart';
import '../api/seats.dart';
import '../api/session.dart';
import '../api/stay.dart';
import '../api/travel.dart';
import 'cairo_time.dart';
import 'formats.dart';
import 'locale.dart';
import 'theme.dart';

/// Where the calendar's appointments come from. Each loads by itself, so one
/// that fails does not take the others with it.
enum AgendaSource { program, trip, stay, cars, appointments }

/// Loads everything the calendar shows and remembers what failed.
class Agenda {
  Agenda._();

  /// The guest's car requests, as last loaded.
  static final cars = ValueNotifier<List<CarRequest>?>(null);

  /// The sources whose last load failed. What they had before still shows.
  static final failed = ValueNotifier<Set<AgendaSource>>(const {});

  /// When each source last loaded, in Cairo time.
  static final _updated = <AgendaSource, DateTime>{};

  static int _session = 0;
  static int _carLoads = 0;

  /// Anything here changing changes the calendar.
  static final Listenable changes = Listenable.merge([
    ProgramService.current,
    TravelService.current,
    StayService.current,
    GuestCalendarService.current,
    cars,
    failed,
  ]);

  static bool isLoaded(AgendaSource s) => switch (s) {
    AgendaSource.program => ProgramService.current.value != null,
    AgendaSource.trip => TravelService.current.value != null,
    AgendaSource.stay => StayService.current.value != null,
    // A VIP guest has a permanent car and sends no requests.
    AgendaSource.cars => Session.isVip || cars.value != null,
    AgendaSource.appointments => GuestCalendarService.current.value != null,
  };

  /// Every source has answered or failed at least once.
  static bool get isSettled =>
      AgendaSource.values.every((s) => isLoaded(s) || failed.value.contains(s));

  /// How old what still shows of the [failed] sources is, or null when they
  /// never loaded.
  static DateTime? get staleSince {
    DateTime? oldest;
    for (final s in failed.value) {
      final at = _updated[s];
      if (at != null && (oldest == null || at.isBefore(oldest))) oldest = at;
    }
    return oldest;
  }

  /// Never throws: [failed] says what went wrong.
  static Future<void> refresh([
    Set<AgendaSource> only = const {...AgendaSource.values},
  ]) async {
    final session = _session;
    await Future.wait([
      for (final s in only)
        _load(s).then(
          (_) => _done(session, s, true),
          onError: (_) => _done(session, s, false),
        ),
    ]);
  }

  static void _done(int session, AgendaSource s, bool ok) {
    // The guest signed out meanwhile.
    if (session != _session) return;
    final now = {...failed.value};
    if (ok ? now.remove(s) : now.add(s)) failed.value = now;
    if (ok) _updated[s] = cairoNow();
  }

  static Future<void> _load(AgendaSource s) => switch (s) {
    AgendaSource.program => ProgramService.refresh(),
    AgendaSource.trip => TravelService.refresh(),
    AgendaSource.stay => StayService.refresh(),
    AgendaSource.cars => _loadCars(),
    AgendaSource.appointments => GuestCalendarService.refresh(),
  };

  static Future<void> _loadCars() async {
    if (Session.isVip) return;
    final load = ++_carLoads;
    final list = await CarRequestService.instance.myRequests();
    if (load == _carLoads) cars.value = list;
  }

  /// At sign-out: nothing of this guest stays for the next one.
  static void clear() {
    _session++;
    _carLoads++;
    _updated.clear();
    cars.value = null;
    failed.value = const {};
    ProgramService.clear();
    TravelService.clear();
    StayService.clear();
    SeatService.clear();
    GuestCalendarService.clear();
  }

  /// All appointments as last loaded, in order.
  static List<AgendaItem> items() => agendaItems(
    program: ProgramService.current.value ?? const [],
    travel: TravelService.current.value?.travel,
    stay: StayService.current.value?.stay,
    cars: Session.isVip ? const [] : cars.value ?? const [],
    appointments: GuestCalendarService.current.value?.appointments ?? const [],
  );
}

enum AgendaKind {
  session,
  visit,
  flight,
  hotel,
  car,
  appointment;

  String get icon => switch (this) {
    session => 'cal',
    visit => 'b_map',
    flight => 'plane',
    hotel => 'hotel',
    car => 'b_car',
    appointment => 'b_user',
  };

  Color get color => switch (this) {
    session => VipColors.goldText,
    visit => VipColors.orange,
    flight =>
      AppTheme.isLight ? const Color(0xFF2B6CB0) : const Color(0xFF7DB4EC),
    hotel =>
      AppTheme.isLight ? const Color(0xFF7A4FA3) : const Color(0xFFC3A2E8),
    car => VipColors.success,
    appointment =>
      AppTheme.isLight ? const Color(0xFF0E7C86) : const Color(0xFF5CC8D0),
  };
}

/// What the guest chooses to see on the calendar. The hotel and the
/// appointments staff made are only in [all].
enum AgendaFilter {
  all,
  transport,
  program,
  mine;

  bool shows(AgendaItem i) => switch (this) {
    all => true,
    transport => i.kind == AgendaKind.flight || i.kind == AgendaKind.car,
    program => i.event != null,
    mine => i.event?.mine != null,
  };
}

/// One line of a day in the calendar.
@immutable
class AgendaItem {
  const AgendaItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.start,
    this.end,
    this.place = '',
    this.allDay = false,
    this.personal = true,
    this.event,
    this.car,
    this.appointment,
    this.from,
    this.to,
    this.conflicts = const [],
  });

  /// Stays the same when the item is loaded again.
  final String id;
  final AgendaKind kind;
  final String title;

  /// What the guest reads on a clock at the place it starts: Cairo, or the
  /// airport of a flight that takes off abroad.
  final DateTime start;

  /// Null when it is a moment, or not known.
  final DateTime? end;
  final String place;

  /// A date with no time, such as hotel check-in.
  final bool allDay;

  /// About this guest, not only on the general program.
  final bool personal;

  final ProgramEvent? event;
  final CarRequest? car;
  final Appointment? appointment;

  /// The Cairo time it really takes up, to find what overlaps.
  final DateTime? from;
  final DateTime? to;

  /// Titles of the guest's other appointments at the same time.
  final List<String> conflicts;

  DateTime get day => dateOnly(start);

  /// Its [start] is on the clock of an airport abroad.
  bool get isAbroad => kind == AgendaKind.flight && from == null;

  /// Ends on a later day; midnight itself still belongs to the evening.
  bool get endsLater {
    final e = end;
    return e != null &&
        dateOnly(e.subtract(const Duration(microseconds: 1))).isAfter(day);
  }

  /// A closed trip is over whatever its planned time was.
  bool get _closed => car?.status == CarRequestStatus.closed;

  bool isRunning(DateTime now) {
    if (_closed) return false;
    final a = from;
    final b = to;
    return a != null && b != null && !now.isBefore(a) && now.isBefore(b);
  }

  bool isPast(DateTime now) => _closed
      ? true
      : allDay
      ? dateOnly(now).isAfter(day)
      : !now.isBefore(to ?? from ?? end ?? start) && !isRunning(now);

  AgendaItem _with(List<String> conflicts) => AgendaItem(
    id: id,
    kind: kind,
    title: title,
    start: start,
    end: end,
    place: place,
    allDay: allDay,
    personal: personal,
    event: event,
    car: car,
    appointment: appointment,
    from: from,
    to: to,
    conflicts: conflicts,
  );
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// [n] calendar days after [day], whatever the clocks do in between.
DateTime addDays(DateTime day, int n) =>
    DateTime(day.year, day.month, day.day + n);

/// Whole calendar days from [a] to [b].
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

List<AgendaItem> agendaItems({
  List<ProgramEvent> program = const [],
  GuestTravel? travel,
  HotelStay? stay,
  List<CarRequest> cars = const [],
  List<Appointment> appointments = const [],
}) {
  final items = [
    for (final e in program)
      AgendaItem(
        id: 'event-${e.id}',
        kind: e.type.isVisit ? AgendaKind.visit : AgendaKind.session,
        title: e.title,
        start: e.start,
        end: e.end,
        place: e.venue,
        personal: e.mine != null,
        event: e,
        // The guest is busy from when the group leaves.
        from: switch (e.departure) {
          final d? when d.isBefore(e.start) => d,
          _ => e.start,
        },
        to: e.end,
      ),
    if (travel?.arrival case final way?) ..._arrival(way),
    if (travel?.departure case final way?) ...[
      AgendaItem(
        id: 'flight-out',
        kind: AgendaKind.flight,
        title: tr('المغادرة من القاهرة', 'Departure from Cairo'),
        start: way.first.departs,
        place: _route(way),
        from: toCairo(way.first.departsUtc),
        to: toCairo(way.last.arrivesUtc),
      ),
      ..._transit(way),
    ],
    if (stay != null) ...[
      AgendaItem(
        id: 'hotel-in',
        kind: AgendaKind.hotel,
        title: tr('الوصول إلى الفندق', 'Hotel check-in'),
        start: stay.checkIn,
        place: stay.hotel,
        allDay: true,
      ),
      AgendaItem(
        id: 'hotel-out',
        kind: AgendaKind.hotel,
        title: tr('مغادرة الفندق', 'Hotel check-out'),
        start: stay.checkOut,
        place: stay.hotel,
        allDay: true,
      ),
    ],
    for (final r in cars)
      // A request is an appointment only once it is approved. A closed one
      // was a trip only if it had a car: staff can also close it unanswered.
      if (r.status == CarRequestStatus.approved ||
          (r.status == CarRequestStatus.closed && r.car != null))
        _car(r),
    for (final a in appointments)
      AgendaItem(
        id: 'appointment-${a.id}',
        kind: AgendaKind.appointment,
        title: a.title,
        start: a.start,
        end: a.end,
        place: a.place,
        appointment: a,
        from: a.start,
        to: a.end,
      ),
  ];
  // Two public sessions side by side are a choice, not a clash: only what
  // concerns this guest counts. A car ride usually leads to one of them.
  bool counts(AgendaItem i) =>
      i.personal &&
      i.from != null &&
      i.to != null &&
      (i.kind != AgendaKind.car && i.kind != AgendaKind.hotel);
  final busy = items.where(counts).toList();
  return [
    for (final i in items)
      if (!counts(i))
        i
      else
        i._with([
          for (final o in busy)
            if (o.id != i.id &&
                i.from!.isBefore(o.to!) &&
                o.from!.isBefore(i.to!))
              o.title,
        ]),
  ]..sort(_order);
}

/// By day; in a day, dates without a time first, then by the clock.
int _order(AgendaItem a, AgendaItem b) {
  final day = a.day.compareTo(b.day);
  if (day != 0) return day;
  if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
  final time = a.start.compareTo(b.start);
  return time != 0 ? time : a.id.compareTo(b.id);
}

String _route(FlightWay way) =>
    '${formatAirport(way.first.from)} ${tr('←', '→')} '
    '${formatAirport(way.last.to)}';

/// The wait at each stop, on the clock of that airport.
List<AgendaItem> _transit(FlightWay way) => [
  for (var i = 1; i < way.legs.length; i++)
    AgendaItem(
      id: 'flight-${way.toCairo ? 'in' : 'out'}-stop-$i',
      kind: AgendaKind.flight,
      title: tr(
        'ترانزيت في ${formatAirport(way.legs[i].from)}',
        'Transit in ${formatAirport(way.legs[i].from)}',
      ),
      start: way.legs[i - 1].arrives,
      end: way.legs[i].departs,
      place: _clockOf(way.legs[i].from),
      to: toCairo(way.legs[i].departsUtc),
    ),
];

String _clockOf(Airport a) =>
    tr('بتوقيت ${formatAirport(a)}', '${formatAirport(a)} time');

/// The landing, on its Cairo day. A flight that left the day before, or that
/// stops on the way, also shows its take-off, on the clock of that airport.
List<AgendaItem> _arrival(FlightWay way) {
  final from = toCairo(way.first.departsUtc);
  final to = toCairo(way.last.arrivesUtc);
  final takeOff = way.daysLater != 0 || way.legs.length > 1;
  return [
    if (takeOff)
      AgendaItem(
        id: 'flight-in-off',
        kind: AgendaKind.flight,
        title: tr('الإقلاع إلى القاهرة', 'Take-off to Cairo'),
        start: way.first.departs,
        place: _clockOf(way.first.from),
        to: from,
      ),
    ..._transit(way),
    AgendaItem(
      id: 'flight-in',
      kind: AgendaKind.flight,
      title: tr('الوصول إلى القاهرة', 'Arrival in Cairo'),
      start: way.last.arrives,
      place: _route(way),
      from: from,
      to: to,
    ),
  ];
}

AgendaItem _car(CarRequest r) {
  DateTime at(DayTime t) =>
      DateTime(r.day.year, r.day.month, r.day.day, t.hour, t.minute);
  final start = at(r.start);
  var end = r.end == null ? null : at(r.end!);
  // Back after midnight.
  if (end != null && end.isBefore(start)) {
    end = end.add(const Duration(days: 1));
  }
  return AgendaItem(
    id: 'car-${r.id ?? r.number}',
    kind: AgendaKind.car,
    title: tr('سيارة إلى ${r.destination}', 'Car to ${r.destination}'),
    start: start,
    end: end,
    car: r,
    from: start,
    to: end,
  );
}

/// The nearest day with an appointment: the next one after [day], or else the
/// last one before it.
DateTime? nearestDay(Iterable<AgendaItem> items, DateTime day) {
  DateTime? before;
  DateTime? after;
  for (final i in items) {
    if (i.day.isAfter(day)) {
      if (after == null || i.day.isBefore(after)) after = i.day;
    } else if (i.day.isBefore(day)) {
      if (before == null || i.day.isAfter(before)) before = i.day;
    }
  }
  return after ?? before;
}

/// Where the calendar opens: today, or the first day with something in it
/// while everything is still ahead.
DateTime openingDay(List<AgendaItem> items, DateTime now) {
  final today = dateOnly(now);
  if (items.isEmpty) return today;
  final first = items.first.day;
  return first.isAfter(today) ? first : today;
}
