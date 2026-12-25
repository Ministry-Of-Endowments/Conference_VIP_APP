import 'package:flutter/foundation.dart';

import '../app/cairo_time.dart';
import 'api_client.dart';

// The published conference program (/api/program/events) and the guest's own
// parts in it (/api/program/me/participations). The guest only reads them.

enum ProgramType {
  opening('Opening'),
  scientific('Scientific'),
  workshop('Workshop'),
  closing('Closing'),
  visit('Visit'),
  bookFair('BookFairSeminar'),
  fieldVisit('FieldVisit'),
  entertainment('EntertainmentVisit'),
  meeting('Meeting'),
  other('');

  const ProgramType(this.code);

  final String code;

  /// Away from the conference halls: the guest travels to it.
  bool get isVisit =>
      this == visit ||
      this == bookFair ||
      this == fieldVisit ||
      this == entertainment;

  static ProgramType of(Object? code) =>
      values.firstWhere((t) => t.code == code, orElse: () => other);
}

enum ProgramRole {
  chair('Chair'),
  speaker('Speaker'),
  researcher('Researcher'),
  participant('Participant');

  const ProgramRole(this.code);

  final String code;

  static ProgramRole of(Object? code) =>
      values.firstWhere((r) => r.code == code, orElse: () => participant);
}

/// Someone's part in an event.
@immutable
class ProgramPart {
  const ProgramPart({
    required this.id,
    required this.role,
    this.name = '',
    this.paper = '',
  });

  factory ProgramPart.fromJson(Map<String, dynamic> j) => ProgramPart(
    id: (j['id'] as num).toInt(),
    role: ProgramRole.of(j['role']),
    name: _text(j['guestName']),
    paper: _text(j['paperTitle']),
  );

  final int id;
  final ProgramRole role;
  final String name;

  /// The title of the paper, or empty.
  final String paper;
}

/// One event of the program. All times are Cairo times.
@immutable
class ProgramEvent {
  const ProgramEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.type = ProgramType.other,
    this.typeName = '',
    this.dayTitle = '',
    this.venue = '',
    this.description = '',
    this.chair = '',
    this.departure,
    this.people = const [],
    this.mine,
    this.isPrivate = false,
  });

  /// Null when a part the calendar cannot do without is missing.
  static ProgramEvent? fromJson(
    Map<String, dynamic> j, [
    Map<int, ProgramPart> mine = const {},
  ]) {
    final id = j['id'];
    final start = parseUtc(j['startsAt']);
    final end = parseUtc(j['endsAt']);
    final departure = parseUtc(j['departureAt']);
    if (id is! num || start == null || j['isPublished'] == false) return null;
    final parts = j['participations'];
    final part = mine[id.toInt()];
    final private = j['isPrivate'] == true;
    if (private && part == null) return null;
    return ProgramEvent(
      id: id.toInt(),
      type: ProgramType.of(j['eventTypeCode']),
      typeName: _text(j['eventTypeName']),
      title: _text(j['title']),
      dayTitle: _text(j['dayTitle']),
      venue: _text(j['venueName']),
      description: _text(j['description']),
      start: toCairo(start),
      end: toCairo(end == null || end.isBefore(start) ? start : end),
      chair: _text(j['chairName']),
      departure: departure == null ? null : toCairo(departure),
      mine: part,
      isPrivate: private,
      people: [
        if (parts is List)
          for (final p in parts.whereType<Map<String, dynamic>>())
            // Who only attends is nobody else's business.
            if (p['id'] is num &&
                p['id'] != part?.id &&
                ProgramRole.of(p['role']) != ProgramRole.participant &&
                _text(p['guestName']).isNotEmpty)
              ProgramPart.fromJson(p),
      ],
    );
  }

  final int id;
  final ProgramType type;

  /// As the server names it, in Arabic.
  final String typeName;
  final String title;
  final String dayTitle;

  /// Empty until a place is set.
  final String venue;
  final String description;
  final DateTime start;
  final DateTime end;
  final String chair;

  /// When the group leaves for a visit.
  final DateTime? departure;

  /// Who else speaks or chairs, without the guest.
  final List<ProgramPart> people;

  /// The guest's own part, or null when the guest has none.
  final ProgramPart? mine;

  /// An appointment for its own guests: on their calendar, not on the
  /// conference's program.
  final bool isPrivate;
}

String _text(Object? v) => v is String ? v.trim() : '';

/// The event a notification is about: the event itself, or the guest's part
/// in it.
@immutable
class ProgramRef {
  const ProgramRef(this.id, {this.isPart = false});

  static ProgramRef? of(String entityName, Object? entityId) {
    final id = int.tryParse('$entityId');
    if (id == null) return null;
    return switch (entityName) {
      'ProgramEvent' => ProgramRef(id),
      'ProgramParticipation' => ProgramRef(id, isPart: true),
      _ => null,
    };
  }

  final int id;
  final bool isPart;

  ProgramEvent? find(Iterable<ProgramEvent> events) {
    for (final e in events) {
      if ((isPart ? e.mine?.id : e.id) == id) return e;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is ProgramRef && other.id == id && other.isPart == isPart;

  @override
  int get hashCode => Object.hash(id, isPart);
}

abstract class ProgramService {
  /// Tests put a fake here.
  static ProgramService instance = ApiProgramService();

  /// The published events by time, as last loaded; null before the first load.
  static final current = ValueNotifier<List<ProgramEvent>?>(null);

  /// [current] without private appointments: the conference's program.
  static List<ProgramEvent>? get public =>
      current.value?.where((e) => !e.isPrivate).toList();

  static int _loads = 0;

  Future<List<ProgramEvent>> load();

  /// Loads [current] again. A late answer never replaces a newer one, nor
  /// shows to the next guest who signs in.
  static Future<void> refresh() async {
    final load = ++_loads;
    final events = [...await instance.load()]
      ..sort((a, b) => a.start.compareTo(b.start));
    if (load == _loads) current.value = events;
  }

  static void clear() {
    _loads++;
    current.value = null;
  }
}

class ApiProgramService implements ProgramService {
  @override
  Future<List<ProgramEvent>> load() async {
    final [events, parts] = await Future.wait([
      ApiClient.getList('/api/program/events'),
      ApiClient.getList('/api/program/me/participations'),
    ]);
    final mine = {
      for (final p in parts)
        if (p['id'] is num && p['programEventId'] is num)
          (p['programEventId'] as num).toInt(): ProgramPart.fromJson(p),
    };
    return [for (final e in events) ?ProgramEvent.fromJson(e, mine)];
  }
}
