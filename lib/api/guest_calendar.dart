import 'package:flutter/foundation.dart';

import '../app/cairo_time.dart';
import 'api_client.dart';

// What only the server's calendar knows (/api/calendar/me): appointments
// staff made for this guest, the seats, and where the guest is now. The rest
// of the calendar comes from its own endpoints, which say more.

/// An appointment staff made for this guest. Times are Cairo times.
@immutable
class Appointment {
  const Appointment({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.place = '',
    this.description = '',
  });

  /// Null when it is not an appointment, or has no time.
  static Appointment? fromJson(Map<String, dynamic> j) {
    final id = int.tryParse('${j['sourceRecordId']}');
    final start = parseUtc(j['start']);
    final end = parseUtc(j['end']);
    if (j['category'] != 'appointment' || id == null || start == null) {
      return null;
    }
    return Appointment(
      id: id,
      title: _text(j['title']),
      start: toCairo(start),
      end: toCairo(end == null || end.isBefore(start) ? start : end),
      place: _text(j['location']),
      description: _text(j['description']),
    );
  }

  final int id;
  final String title;
  final DateTime start;
  final DateTime end;
  final String place;
  final String description;
}

/// The guest's seat at one event of the program.
@immutable
class MySeat {
  const MySeat({required this.eventId, this.row = '', this.seat = ''});

  /// Null for an event without a seat.
  static MySeat? fromJson(Map<String, dynamic> j) {
    final d = j['details'];
    if (d is! Map) return null;
    final id = int.tryParse('${d['programEventId']}');
    final seat = _text(d['seatNumber']);
    if (id == null || seat.isEmpty) return null;
    return MySeat(eventId: id, row: _text(d['seatRow']), seat: seat);
  }

  final int eventId;
  final String row;
  final String seat;
}

/// Where the operations room last had the guest.
@immutable
class GuestStatus {
  const GuestStatus({required this.code, this.name = '', this.nameEn = ''});

  static GuestStatus? fromJson(Object? j) {
    if (j is! Map) return null;
    final code = _text(j['statusCode']);
    if (code.isEmpty) return null;
    return GuestStatus(
      code: code,
      name: _text(j['statusName']),
      nameEn: _text(j['statusNameEn']),
    );
  }

  /// Such as `ArrivedAtAirport`.
  final String code;
  final String name;
  final String nameEn;
}

@immutable
class GuestCalendar {
  const GuestCalendar({
    this.appointments = const [],
    this.seats = const {},
    this.status,
  });

  final List<Appointment> appointments;

  /// By the id of the event.
  final Map<int, MySeat> seats;
  final GuestStatus? status;
}

String _text(Object? v) => v is String ? v.trim() : '';

abstract class GuestCalendarService {
  /// Tests put a fake here.
  static GuestCalendarService instance = ApiGuestCalendarService();

  /// As last loaded; null before the first load.
  static final current = ValueNotifier<GuestCalendar?>(null);

  static int _loads = 0;

  Future<GuestCalendar> load();

  /// Loads [current] again. A late answer never replaces a newer one, nor
  /// shows to the next guest who signs in.
  static Future<void> refresh() async {
    final load = ++_loads;
    final calendar = await instance.load();
    if (load == _loads) current.value = calendar;
  }

  static void clear() {
    _loads++;
    current.value = null;
  }
}

class ApiGuestCalendarService implements GuestCalendarService {
  /// A wrong check-out date can make the stay months long: the server answers
  /// one day at a time, so the days are not followed without end.
  static const _mostDays = 31;
  static const _atOnce = 4;

  @override
  Future<GuestCalendar> load() async {
    final Map<String, dynamic> first;
    try {
      first = await ApiClient.get('/api/calendar/me');
    } on ApiException catch (e) {
      // A server without the calendar yet, or a guest who has none.
      if (e.statusCode == 404 || e.statusCode == 403) {
        return const GuestCalendar();
      }
      rethrow;
    }
    final answers = [first];
    final days = _days(first);
    for (var i = 0; i < days.length; i += _atOnce) {
      answers.addAll(
        await Future.wait([
          for (final d in days.skip(i).take(_atOnce))
            ApiClient.get('/api/calendar/me?date=$d'),
        ]),
      );
    }
    // One that goes past midnight is on both days.
    final appointments = <int, Appointment>{};
    final seats = <int, MySeat>{};
    for (final a in answers) {
      final events = a['events'];
      if (events is! List) continue;
      for (final e in events.whereType<Map<String, dynamic>>()) {
        if (Appointment.fromJson(e) case final x?) appointments[x.id] = x;
        if (MySeat.fromJson(e) case final s?) seats[s.eventId] = s;
      }
    }
    final context = first['context'];
    return GuestCalendar(
      appointments: appointments.values.toList(),
      seats: seats,
      status: GuestStatus.fromJson(
        context is Map ? context['operationalStatus'] : null,
      ),
    );
  }

  /// The other days with something in them: from today on, then the latest of
  /// those before.
  static List<String> _days(Map<String, dynamic> first) {
    final list = first['participationDays'];
    if (list is! List) return const [];
    final days = {...list.whereType<String>()}..remove(first['selectedDate']);
    final today = cairoNow().toIso8601String().substring(0, 10);
    final sorted = days.toList()..sort();
    return [
      ...sorted.where((d) => d.compareTo(today) >= 0),
      ...sorted.reversed.where((d) => d.compareTo(today) < 0),
    ].take(_mostDays).toList();
  }
}
