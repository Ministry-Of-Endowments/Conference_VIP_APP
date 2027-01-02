import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../app/cairo_time.dart';
import 'api_client.dart';
import 'session.dart';

// The guest's flights and the people who meet them at the airport
// (/api/guest-travel/me). The guest only reads them.

@immutable
class Airport {
  const Airport({required this.code, this.nameAr = '', this.nameEn = ''});

  final String code;
  final String nameAr;

  /// Empty when the lookup did not load: the Arabic name shows instead.
  final String nameEn;
}

/// One flight, from take-off to landing.
@immutable
class FlightLeg {
  const FlightLeg({
    required this.number,
    required this.from,
    required this.to,
    required this.departs,
    required this.arrives,
    required this.departsUtc,
    required this.arrivesUtc,
    this.sequence = 1,
    this.airlineAr = '',
    this.airlineEn = '',
    this.fromTerminal = '',
    this.toTerminal = '',
  });

  /// For example `MS 912`.
  final String number;
  final int sequence;
  final String airlineAr;
  final String airlineEn;
  final Airport from;
  final Airport to;

  /// Wall-clock times at each airport, as on a ticket.
  final DateTime departs;
  final DateTime arrives;
  final DateTime departsUtc;
  final DateTime arrivesUtc;

  /// As the server names them, in Arabic. Known only for Cairo.
  final String fromTerminal;
  final String toTerminal;
}

/// One way, to Cairo or back: a single flight, or several with stops.
@immutable
class FlightWay {
  const FlightWay(this.legs, {required this.toCairo}) : assert(legs.length > 0);

  final List<FlightLeg> legs;
  final bool toCairo;

  FlightLeg get first => legs.first;
  FlightLeg get last => legs.last;

  /// With the waits between flights.
  Duration get duration => last.arrivesUtc.difference(first.departsUtc);

  List<Airport> get stops => [for (final leg in legs.skip(1)) leg.from];

  /// The Cairo terminal.
  String get terminal => toCairo ? last.toTerminal : first.fromTerminal;

  /// Whether [other] is the same flights, however their numbers are spaced.
  bool isSameAs(FlightWay other) {
    String key(FlightWay w) => [
      for (final leg in w.legs)
        '${leg.number.replaceAll(RegExp(r'\s'), '').toUpperCase()}'
            '@${leg.departsUtc.toIso8601String()}',
    ].join('|');
    return key(this) == key(other);
  }

  /// Days from take-off to landing on the calendar.
  int get daysLater =>
      DateTime.utc(last.arrives.year, last.arrives.month, last.arrives.day)
          .difference(
            DateTime.utc(
              first.departs.year,
              first.departs.month,
              first.departs.day,
            ),
          )
          .inDays;
}

/// What the flight office booked for one way.
@immutable
class WayBooking {
  const WayBooking({this.pnr = '', this.ticketId});

  /// The booking reference, or empty.
  final String pnr;

  /// The ticket file, or null until there is one.
  final int? ticketId;
}

@immutable
class GuestTravel {
  const GuestTravel({
    this.booking = const WayBooking(),
    this.arrivalBooking,
    this.departureBooking,
    this.arrival,
    this.departure,
    this.companions = const [],
  });

  /// [airports] and [airlines] are English names by id.
  factory GuestTravel.fromJson(
    Map<String, dynamic> j, {
    Map<int, String> airports = const {},
    Map<int, String> airlines = const {},
  }) {
    final arrival = <FlightLeg>[];
    final departure = <FlightLeg>[];
    final legs = j['legs'];
    for (final l
        in legs is List
            ? legs.whereType<Map<String, dynamic>>()
            : const <Map<String, dynamic>>[]) {
      final leg = _leg(l, airports, airlines);
      if (leg == null) continue;
      switch (l['direction']) {
        case 'Arrival':
          arrival.add(leg);
        case 'Departure':
          departure.add(leg);
      }
    }

    final booking = WayBooking(
      pnr: _text(j['pnr']),
      ticketId: _int(j['ticketAttachmentId']),
    );
    WayBooking? side(String key) {
      final way = j[key];
      if (way is! Map<String, dynamic>) return null;
      final pnr = _text(way['pnr']);
      return WayBooking(
        pnr: pnr.isEmpty ? booking.pnr : pnr,
        ticketId: _int(way['ticketAttachmentId']) ?? booking.ticketId,
      );
    }

    return GuestTravel(
      booking: booking,
      arrivalBooking: side('outbound'),
      departureBooking: side('return'),
      arrival: _way(arrival, toCairo: true),
      departure: _way(departure, toCairo: false),
      companions: _companions(j, airports, airlines),
    );
  }

  /// For the whole trip, where a way has none of its own.
  final WayBooking booking;
  final WayBooking? arrivalBooking;
  final WayBooking? departureBooking;
  final FlightWay? arrival;
  final FlightWay? departure;

  WayBooking bookingFor({required bool toCairo}) =>
      (toCairo ? arrivalBooking : departureBooking) ?? booking;

  /// Each way has a ticket of its own, not one file for both. The server
  /// repeats the only ticket there is on the way that has none.
  bool get hasTwoTickets {
    final to = bookingFor(toCairo: true).ticketId;
    final back = bookingFor(toCairo: false).ticketId;
    return to != null && back != null && to != back;
  }

  /// Who travels with the guest.
  final List<TripCompanion> companions;

  /// The way that matters now: to Cairo until the guest has landed, then the
  /// way back.
  FlightWay? next(DateTime nowUtc) {
    final to = arrival;
    final back = departure;
    if (to == null) return back;
    if (back == null) return to;
    return nowUtc.isBefore(to.last.arrivesUtc) ? to : back;
  }

  static FlightWay? _way(List<FlightLeg> legs, {required bool toCairo}) {
    if (legs.isEmpty) return null;
    legs.sort((a, b) => a.sequence.compareTo(b.sequence));
    return FlightWay(legs, toCairo: toCairo);
  }

  /// Each direction of the guest's trip lists every companion.
  static List<TripCompanion> _companions(
    Map<String, dynamic> j,
    Map<int, String> airports,
    Map<int, String> airlines,
  ) {
    Map<int, Map<String, dynamic>> side(String key) {
      final list = _map(j[key])['companions'];
      return {
        if (list is List)
          for (final c in list.whereType<Map<String, dynamic>>())
            if (_int(c['companionId']) case final id?) id: c,
      };
    }

    final to = side('outbound');
    final back = side('return');
    CompanionWay? way(Map<String, dynamic>? c, {required bool toCairo}) =>
        c == null
        ? null
        : CompanionWay(
            way: CompanionWay._read(c, airports, airlines, toCairo: toCairo),
            isAway:
                c['travelsInDirection'] == false &&
                c['travelIncomplete'] == false,
          );
    return [
      for (final id in {...to.keys, ...back.keys})
        TripCompanion(
          id: id,
          name: _text((to[id] ?? back[id])!['fullName']),
          arrival: way(to[id], toCairo: true),
          departure: way(back[id], toCairo: false),
        ),
    ];
  }

  static String _text(Object? v) => v is String ? v.trim() : '';

  static Map<String, dynamic> _map(Object? v) =>
      v is Map<String, dynamic> ? v : const {};

  static int? _int(Object? v) => v is num ? v.toInt() : null;

  /// An airport's own time: the fields as sent, whatever zone the phone is in.
  static DateTime? _wall(Object? v) => v is! String
      ? null
      : DateTime.tryParse(v.replaceFirst(RegExp(r'(Z|[+-]\d\d:?\d\d)$'), ''));

  static FlightLeg? _leg(
    Map<String, dynamic> j,
    Map<int, String> airports,
    Map<int, String> airlines,
  ) {
    final departs = _wall(j['departureLocal']);
    final arrives = _wall(j['arrivalLocal']);
    final departsUtc = parseUtc(j['departureAtUtc']);
    final arrivesUtc = parseUtc(j['arrivalAtUtc']);
    if (departs == null ||
        arrives == null ||
        departsUtc == null ||
        arrivesUtc == null) {
      return null;
    }
    Airport airport(String side) => Airport(
      code: _text(j['${side}AirportCode']),
      nameAr: _text(j['${side}AirportName']),
      nameEn: airports[_int(j['${side}AirportId'])] ?? '',
    );
    return FlightLeg(
      number: _text(j['flightNumber']),
      sequence: _int(j['sequence']) ?? 1,
      airlineAr: _text(j['airlineName']),
      airlineEn: airlines[_int(j['airlineId'])] ?? '',
      from: airport('departure'),
      to: airport('arrival'),
      departs: departs,
      arrives: arrives,
      departsUtc: departsUtc,
      arrivesUtc: arrivesUtc,
      fromTerminal: _text(j['departureTerminalName']),
      toTerminal: _text(j['arrivalTerminalName']),
    );
  }
}

/// A companion's flights one way.
@immutable
class CompanionWay {
  const CompanionWay({this.way, this.isAway = false, this.hasTicket = false});

  /// Null when they do not travel this way ([isAway]), or when the flight
  /// office has not entered it yet.
  final FlightWay? way;
  final bool isAway;
  final bool hasTicket;

  /// The legs of [j], whichever direction each one names.
  static FlightWay? _read(
    Map<String, dynamic> j,
    Map<int, String> airports,
    Map<int, String> airlines, {
    required bool toCairo,
  }) {
    final legs = j['legs'];
    return GuestTravel._way([
      if (legs is List)
        for (final l in legs.whereType<Map<String, dynamic>>())
          ?GuestTravel._leg(l, airports, airlines),
    ], toCairo: toCairo);
  }
}

/// A companion in the guest's list.
@immutable
class TripCompanion {
  const TripCompanion({
    required this.id,
    required this.name,
    this.relationship = '',
    this.arrival,
    this.departure,
  });

  final int id;
  final String name;

  /// As staff wrote it, or empty.
  final String relationship;

  /// Null while the guest has no trip of their own that way: the server says
  /// how a companion travels only inside the guest's trip.
  final CompanionWay? arrival;
  final CompanionWay? departure;
}

/// Where a companion stays: the hotel the conference gave them, another place
/// they chose, or both. Days only.
@immutable
class CompanionStay {
  const CompanionStay({
    this.hotel = '',
    this.room = '',
    this.checkIn,
    this.checkOut,
    this.place = '',
    this.placePhone = '',
  });

  /// Null when there is nothing to show.
  static CompanionStay? fromJson(Object? j) {
    if (j is! Map<String, dynamic>) return null;
    DateTime? day(Object? v) => v is String && v.length >= 10
        ? DateTime.tryParse(v.substring(0, 10))
        : null;
    final stay = CompanionStay(
      hotel: GuestTravel._text(j['hotelName']),
      room: GuestTravel._text(j['roomNumber']),
      checkIn: day(j['checkInDate']),
      checkOut: day(j['checkOutDate']),
      place: GuestTravel._text(j['externalPlaceName']),
      placePhone: GuestTravel._text(j['externalContactPhone']),
    );
    return stay.hotel.isEmpty && stay.place.isEmpty ? null : stay;
  }

  /// In Arabic only, as the server has it.
  final String hotel;
  final String room;
  final DateTime? checkIn;
  final DateTime? checkOut;

  /// Outside the conference's hotels.
  final String place;
  final String placePhone;
}

/// A companion's own page (/api/companions/{id}). It leaves out what the
/// server also sends but nobody needs here: the passport, the visa's number
/// and file, and the staff's notes.
@immutable
class CompanionProfile {
  const CompanionProfile({
    required this.id,
    required this.name,
    this.relationship = '',
    this.host = '',
    this.phone = '',
    this.statusCode = '',
    this.statusName = '',
    this.arrival = const CompanionWay(),
    this.departure = const CompanionWay(),
    this.stay,
    this.officers = const [],
    this.visaStatus = '',
    this.visaType = '',
  });

  factory CompanionProfile.fromJson(
    Map<String, dynamic> j, {
    Map<int, String> airports = const {},
    Map<int, String> airlines = const {},
  }) {
    final person = GuestTravel._map(j['companion']);
    CompanionWay way(String key, {required bool toCairo}) {
      final side = GuestTravel._map(j[key]);
      final flights = CompanionWay._read(
        side,
        airports,
        airlines,
        toCairo: toCairo,
      );
      return CompanionWay(
        way: flights,
        // Entered, and with no flights: they do not travel this way.
        isAway: flights == null && side['status'] == 'Complete',
        hasTicket: side['ticketAttachmentId'] != null,
      );
    }

    final officers = j['receptionOfficers'];
    final visa = GuestTravel._map(j['visa']);
    return CompanionProfile(
      id: GuestTravel._int(person['id']) ?? 0,
      name: GuestTravel._text(person['fullName']),
      relationship: GuestTravel._text(person['relationshipTitle']),
      host: GuestTravel._text(j['hostGuestName']),
      phone: GuestTravel._text(person['phoneNumber']),
      statusCode: GuestTravel._text(person['operationalStatusCode']),
      statusName: GuestTravel._text(person['operationalStatusName']),
      arrival: way('outbound', toCairo: true),
      departure: way('return', toCairo: false),
      stay: CompanionStay.fromJson(j['stay']),
      visaStatus: GuestTravel._text(visa['visaStatus']),
      visaType: GuestTravel._text(visa['visaType']),
      officers: [
        if (officers is List)
          for (final o in officers.whereType<Map<String, dynamic>>())
            if (o['id'] is num) ReceptionOfficer.fromJson(o),
      ],
    );
  }

  final int id;
  final String name;

  /// As staff wrote it, for example «زوجة».
  final String relationship;

  /// The guest they travel with.
  final String host;
  final String phone;

  /// Such as `ArrivedAtAirport`, or empty.
  final String statusCode;

  /// In Arabic.
  final String statusName;
  final CompanionWay arrival;
  final CompanionWay departure;
  final CompanionStay? stay;
  final List<ReceptionOfficer> officers;

  /// Such as `Issued`, or empty until the airport staff enter it on arrival.
  /// Only the companion sees it, not the guest.
  final String visaStatus;

  /// Such as `VisaOnArrival`, or empty.
  final String visaType;
}

/// Someone from the conference who meets the guest at the airport.
@immutable
class ReceptionOfficer {
  const ReceptionOfficer({
    required this.id,
    required this.name,
    this.title = '',
    this.phone = '',
    this.photoUrl,
    this.accompanying = false,
  });

  factory ReceptionOfficer.fromJson(Map<String, dynamic> j) => ReceptionOfficer(
    id: (j['id'] as num).toInt(),
    name: GuestTravel._text(j['fullName']),
    title: GuestTravel._text(j['title']),
    phone: GuestTravel._text(j['phoneNumber']),
    photoUrl: j['photoDownloadUrl'] as String?,
    accompanying: j['level'] == 'AccompanyingLeadership',
  );

  final int id;
  final String name;
  final String title;
  final String phone;
  final String? photoUrl;

  /// A leader who accompanies a VIP, not the officer based at the airport.
  final bool accompanying;
}

/// What the server has for the guest. [travel] is null until the flight
/// office enters it.
@immutable
class GuestTrip {
  const GuestTrip({this.travel, this.officers = const [], this.listed});

  final GuestTravel? travel;

  /// The guest's companions by themselves, which are there before any flight
  /// is, or null when that list could not load.
  final List<TripCompanion>? listed;

  /// [listed], each with how they travel; else those the trip names.
  List<TripCompanion> get companions {
    final inTrip = travel?.companions ?? const <TripCompanion>[];
    final list = listed;
    if (list == null) return inTrip;
    final ways = {for (final c in inTrip) c.id: c};
    return [
      for (final c in list)
        TripCompanion(
          id: c.id,
          name: c.name,
          relationship: c.relationship,
          arrival: ways[c.id]?.arrival,
          departure: ways[c.id]?.departure,
        ),
    ];
  }

  /// The one based at the airport first.
  final List<ReceptionOfficer> officers;
}

abstract class TravelService {
  /// Tests put a fake here.
  static TravelService instance = ApiTravelService();

  /// The trip as last loaded; null before the first load.
  static final current = ValueNotifier<GuestTrip?>(null);

  static int _loads = 0;

  Future<GuestTrip> load();

  /// The ticket file for one way, or with no [toCairo] the trip's: a PDF or a
  /// picture.
  Future<Uint8List> ticket({bool? toCairo});

  /// One of the guest's own companions.
  Future<CompanionProfile> companion(int id);

  /// The signed-in companion's own.
  Future<CompanionProfile> me();

  /// The companion's ticket file for one way.
  Future<Uint8List> companionTicket(int id, {required bool toCairo});

  /// Loads [current] again. A late answer never replaces a newer one, nor
  /// shows to the next guest who signs in.
  static Future<void> refresh() async {
    final load = ++_loads;
    final trip = await instance.load();
    if (load == _loads) current.value = trip;
  }

  static void clear() {
    _loads++;
    current.value = null;
  }
}

class ApiTravelService implements TravelService {
  static const _root = '/api/guest-travel/me';

  // The trip has only Arabic names; these lists have the English ones.
  Map<int, String>? _airports;
  Map<int, String>? _airlines;

  @override
  Future<GuestTrip> load() async {
    final (travel, officers, listed) = await (
      _travel(),
      _officers(),
      _companions(),
    ).wait;
    return GuestTrip(travel: travel, officers: officers, listed: listed);
  }

  Future<List<TripCompanion>?> _companions() async {
    try {
      final list = await ApiClient.getList(
        Session.isVip
            ? '/api/vip-guests/me/companions'
            : '/api/guests/me/companions',
      );
      return [
        for (final j in list)
          if (GuestTravel._int(j['id']) case final id?)
            TripCompanion(
              id: id,
              name: GuestTravel._text(j['fullName']),
              relationship: GuestTravel._text(j['relationshipTitle']),
            ),
      ];
    } on ApiException catch (e) {
      // The trip still shows, with the companions known so far.
      if (e.statusCode == 401) rethrow;
      return TravelService.current.value?.listed;
    }
  }

  Future<GuestTravel?> _travel() async {
    final Map<String, dynamic> json;
    try {
      json = await ApiClient.get(_root);
    } on ApiException catch (e) {
      // Nothing entered for this guest yet.
      if (e.statusCode == 404) return null;
      rethrow;
    }
    await _names();
    return GuestTravel.fromJson(
      json,
      airports: _airports ?? const {},
      airlines: _airlines ?? const {},
    );
  }

  Future<List<ReceptionOfficer>> _officers() async {
    try {
      final list = await ApiClient.getList('$_root/reception-officers');
      final officers = [
        for (final j in list)
          if (j['id'] is num) ReceptionOfficer.fromJson(j),
      ];
      return [
        ...officers.where((o) => !o.accompanying),
        ...officers.where((o) => o.accompanying),
      ];
    } on ApiException catch (e) {
      if (e.statusCode == 404) return const [];
      // The flight still shows, with the officers known so far.
      if (e.statusCode == 401) rethrow;
      return TravelService.current.value?.officers ?? const [];
    }
  }

  /// Loads the English names once. Without them the Arabic ones show, so a
  /// failure or a slow answer holds nothing up.
  Future<void> _names() async {
    Map<int, String> read(Object? list) => {
      if (list is List)
        for (final j in list.whereType<Map<String, dynamic>>())
          if (j['id'] is num && GuestTravel._text(j['nameEn']).isNotEmpty)
            (j['id'] as num).toInt(): GuestTravel._text(j['nameEn']),
    };
    Future<void> quietly(Future<void> Function() call) async {
      try {
        await call().timeout(const Duration(seconds: 4));
      } catch (_) {}
    }

    await Future.wait([
      if (_airports == null)
        quietly(
          () async =>
              _airports = read(await ApiClient.getList('/api/airports')),
        ),
      if (_airlines == null)
        quietly(
          () async => _airlines = read(
            (await ApiClient.get(
              '/api/airlines?pageNumber=1&pageSize=100',
            ))['items'],
          ),
        ),
    ]);
  }

  static String _direction(bool toCairo) =>
      '?direction=${toCairo ? 'Arrival' : 'Departure'}';

  @override
  Future<Uint8List> ticket({bool? toCairo}) => ApiClient.getBytes(
    '$_root/ticket${toCairo == null ? '' : _direction(toCairo)}',
  );

  @override
  Future<CompanionProfile> companion(int id) => _profile('$id');

  @override
  Future<CompanionProfile> me() => _profile('me');

  Future<CompanionProfile> _profile(String who) async {
    final names = _names();
    // Alone, so that its own error (such as 404) reaches the screen.
    final json = await ApiClient.get('/api/companions/$who');
    await names;
    return CompanionProfile.fromJson(
      json,
      airports: _airports ?? const {},
      airlines: _airlines ?? const {},
    );
  }

  /// Also for a companion's own.
  @override
  Future<Uint8List> companionTicket(int id, {required bool toCairo}) =>
      ApiClient.getBytes('/api/companions/$id/ticket${_direction(toCairo)}');
}
