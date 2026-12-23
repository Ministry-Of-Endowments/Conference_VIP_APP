import 'dart:async';

import 'package:flutter/foundation.dart';

import '../app/cairo_time.dart';
import 'api_client.dart';
import 'session.dart';

// A car request from a regular foreign guest (Mini-SRS 4.2, FR-TRN-11).
//
// CarRequestService.instance talks to /api/car-requests/me. The demo
// service keeps requests in memory, for tests and for looking at every
// state without a server.

/// A time of day, as the guest picks it (no date, no time zone: all
/// conference times are Cairo time).
class DayTime implements Comparable<DayTime> {
  const DayTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  final int hour;
  final int minute;

  int get _minutes => hour * 60 + minute;

  @override
  int compareTo(DayTime other) => _minutes.compareTo(other._minutes);

  bool isBefore(DayTime other) => compareTo(other) < 0;

  /// For the API: `HH:mm`.
  String get hhmm =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is DayTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => _minutes;
}

/// What the guest filled in on the request form.
class CarRequestDraft {
  const CarRequestDraft({
    this.pickup = '',
    this.destination = '',
    this.mapsLink = '',
    this.date,
    this.start,
    this.end,
    this.notes = '',
  });

  /// Optional free text: where the car picks the guest up.
  final String pickup;

  /// Required free text, for example a hotel and its entrance.
  final String destination;

  /// Required Google Maps link to the destination.
  final String mapsLink;

  /// Optional day of the trip. When left empty the trip is today.
  final DateTime? date;

  /// Required start time.
  final DayTime? start;

  /// Optional end time; after [start] when given.
  final DayTime? end;

  /// Optional notes from the guest.
  final String notes;

  /// The day the trip happens: [date], or today.
  DateTime tripDay(DateTime now) => _day(date ?? now);

  /// The trip as the server takes it, with Cairo times sent as UTC.
  Map<String, dynamic> toJson(DateTime now) {
    final day = tripDay(now);
    String at(DayTime t) =>
        fromCairo(DateTime(day.year, day.month, day.day, t.hour, t.minute))
            .toIso8601String();
    return {
      'destination': destination.trim(),
      'destinationMapUrl': mapsLink.trim(),
      'startAt': at(start!),
      if (end != null) 'endAt': at(end!),
      if (notes.trim().isNotEmpty) 'guestNotes': notes.trim(),
      if (pickup.trim().isNotEmpty) 'pickupLocationName': pickup.trim(),
    };
  }
}

/// The fields that can be wrong.
enum CarRequestField { destination, mapsLink, date, start, end }

/// Why a field is wrong.
enum CarRequestError {
  destinationRequired,
  mapsLinkRequired,
  mapsLinkInvalid,
  dateInPast,
  startRequired,
  startInPast,
  endNotAfterStart,
}

/// Checks [d] against the Mini-SRS rules (FR-TRN-11, BR-TRN-14) at [now],
/// Cairo time. Returns the first problem of each field; empty means valid.
Map<CarRequestField, CarRequestError> validateCarRequest(
  CarRequestDraft d,
  DateTime now,
) {
  final errors = <CarRequestField, CarRequestError>{};

  if (d.destination.trim().isEmpty) {
    errors[CarRequestField.destination] = CarRequestError.destinationRequired;
  }

  final link = d.mapsLink.trim();
  if (link.isEmpty) {
    errors[CarRequestField.mapsLink] = CarRequestError.mapsLinkRequired;
  } else if (!isGoogleMapsLink(link)) {
    errors[CarRequestField.mapsLink] = CarRequestError.mapsLinkInvalid;
  }

  final today = _day(now);
  final day = d.tripDay(now);
  if (day.isBefore(today)) {
    errors[CarRequestField.date] = CarRequestError.dateInPast;
  }

  final start = d.start;
  if (start == null) {
    errors[CarRequestField.start] = CarRequestError.startRequired;
  } else if (day == today && start.isBefore(DayTime(now.hour, now.minute))) {
    errors[CarRequestField.start] = CarRequestError.startInPast;
  }

  final end = d.end;
  if (start != null && end != null && end.compareTo(start) <= 0) {
    errors[CarRequestField.end] = CarRequestError.endNotAfterStart;
  }

  return errors;
}

/// Whether [text] is a Google Maps link the server accepts: google.com/maps,
/// maps.google.com, maps.app.goo.gl (what Share in Google Maps gives) or
/// goo.gl/maps. Other domains such as google.com.eg are refused by the
/// server, so they are refused here first.
bool isGoogleMapsLink(String text) {
  final uri = Uri.tryParse(text.trim());
  if (uri == null || !(uri.scheme == 'https' || uri.scheme == 'http')) {
    return false;
  }
  final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
  final path = uri.path.toLowerCase();
  if (host == 'maps.app.goo.gl') return path.length > 1;
  if (host == 'goo.gl') return path.startsWith('/maps');
  if (host == 'maps.google.com') return true;
  if (host == 'google.com') return path.startsWith('/maps');
  return false;
}

DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

/// Request states (Mini-SRS 4.5). Rejected, closed and cancelled are final:
/// the request no longer changes (BR-TRN-15).
enum CarRequestStatus {
  pending,
  underReview,
  approved,
  rejected,
  closed,
  cancelled;

  bool get isFinal => this == rejected || this == closed || this == cancelled;

  /// The guest can cancel only before approval (FR-TRN-14).
  bool get canCancel => this == pending || this == underReview;
}

/// A sent car request, as the guest sees it in My Requests.
class CarRequest {
  const CarRequest({
    this.id,
    required this.number,
    required this.destination,
    required this.mapsLink,
    required this.day,
    required this.start,
    required this.createdAt,
    this.end,
    this.notes = '',
    this.status = CarRequestStatus.pending,
    this.opsReply = '',
    this.rejectionReason = '',
    this.car,
    this.eta,
  });

  /// The server's id, used to load or cancel it; null in the demo.
  final int? id;

  /// What the guest sees, for example `CR-2026-000001`.
  final String number;
  final String destination;
  final String mapsLink;

  /// The trip day (the date the guest chose, or the day it was sent).
  final DateTime day;
  final DayTime start;
  final DayTime? end;
  final String notes;
  final CarRequestStatus status;

  /// When the guest sent it; My Requests lists the newest first.
  final DateTime createdAt;

  /// Optional reply from the operations room, shown to the guest.
  final String opsReply;

  /// Optional reason, shown when the request was rejected.
  final String rejectionReason;

  /// The car and driver, once approved (the latest after any change).
  final AssignedCar? car;

  /// When the car is expected to reach the guest, once approved.
  final DayTime? eta;

  CarRequest withStatus(CarRequestStatus status) => CarRequest(
    id: id,
    number: number,
    destination: destination,
    mapsLink: mapsLink,
    day: day,
    start: start,
    end: end,
    notes: notes,
    createdAt: createdAt,
    status: status,
    opsReply: opsReply,
    rejectionReason: rejectionReason,
    car: car,
    eta: eta,
  );
}

/// The approved request for the home card (Mini-SRS FR-TRN-15), or null.
/// With several, the earliest trip wins (backlog open question 9 suggests
/// the nearest one). A closed request is no longer approved, so its card
/// goes away.
CarRequest? homeCarRequest(Iterable<CarRequest> requests) {
  CarRequest? best;
  DateTime? bestAt;
  for (final r in requests) {
    if (r.status != CarRequestStatus.approved || r.car == null) continue;
    final at = r.day.add(
      Duration(hours: r.start.hour, minutes: r.start.minute),
    );
    if (bestAt == null || at.isBefore(bestAt)) {
      best = r;
      bestAt = at;
    }
  }
  return best;
}

/// The guest's open request (pending, under review or approved), or null.
/// The server allows one open request at a time, so a new one can be sent
/// only when this is null.
CarRequest? openCarRequest(Iterable<CarRequest> requests) {
  for (final r in requests) {
    if (!r.status.isFinal) return r;
  }
  return null;
}

/// The guest's car requests.
abstract class CarRequestService {
  static CarRequestService instance = ApiCarRequestService();

  /// Moves when the guest's requests may have changed: one was sent or
  /// cancelled, or the guest pulled to refresh or came back to the app.
  /// Views that show requests (the home car card) load them again.
  static final changes = ValueNotifier<int>(0);

  /// Sends a valid [draft]; the new request starts as pending.
  Future<CarRequest> submit(CarRequestDraft draft);

  /// The signed-in guest's requests, newest first.
  Future<List<CarRequest>> myRequests();

  /// Cancels a pending or under-review request and returns it updated.
  Future<CarRequest> cancel(CarRequest request);
}

/// `/api/car-requests/me`: the signed-in guest's requests on the server.
/// Times go out and come back in UTC and are shown as Cairo time.
class ApiCarRequestService implements CarRequestService {
  ApiCarRequestService({DateTime Function()? now}) : _now = now ?? cairoNow;

  final DateTime Function() _now;

  /// More than a guest sends during a conference, so one page holds all.
  static const _pageSize = 100;

  @override
  Future<CarRequest> submit(CarRequestDraft draft) async {
    final data = await ApiClient.post(
      '/api/car-requests/me',
      draft.toJson(_now()),
    );
    CarRequestService.changes.value++;
    return carRequestFromJson(data);
  }

  @override
  Future<List<CarRequest>> myRequests() async {
    final data = await ApiClient.get(
      '/api/car-requests/me?pageNumber=1&pageSize=$_pageSize',
    );
    final items = data['items'];
    final list = items is List
        ? items.whereType<Map<String, dynamic>>().map(carRequestFromJson)
        : const <CarRequest>[];
    return [...list]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<CarRequest> cancel(CarRequest request) async {
    final data = await ApiClient.post(
      '/api/car-requests/me/${request.id}/cancel',
    );
    CarRequestService.changes.value++;
    return carRequestFromJson(data);
  }
}

/// Reads a `CarRequestDetailsDto`. Car and driver fields the server does
/// not send yet (vehicle type, colour, English names, driver photo) are read
/// when present, so they show as soon as it does.
CarRequest carRequestFromJson(Map<String, dynamic> j) {
  String s(String k) => (j[k] as String?)?.trim() ?? '';
  DayTime time(DateTime c) => DayTime(c.hour, c.minute);

  final startUtc = parseUtc(j['startAt']);
  final start = startUtc == null ? null : toCairo(startUtc);
  final end = parseUtc(j['endAt']);
  final eta = parseUtc(j['etaAt']);
  final created = parseUtc(j['createdAt']);
  final carId = (j['carId'] as num?)?.toInt();
  final photo = s('driverPhotoDownloadUrl');

  return CarRequest(
    id: (j['id'] as num?)?.toInt(),
    number: s('requestNumber'),
    destination: s('destination'),
    mapsLink: s('destinationMapUrl'),
    day: start == null
        ? DateTime(1970)
        : DateTime(start.year, start.month, start.day),
    start: start == null ? const DayTime(0, 0) : time(start),
    end: end == null ? null : time(toCairo(end)),
    notes: s('guestNotes'),
    status: carRequestStatusFromCode(s('statusCode')),
    createdAt: created == null ? DateTime(1970) : toCairo(created),
    opsReply: s('operationsReply'),
    rejectionReason: s('rejectionReason'),
    eta: eta == null ? null : time(toCairo(eta)),
    car: carId == null
        ? null
        : AssignedCar(
            id: carId,
            brandAr: s('vehicleBrandName'),
            brandEn: s('vehicleBrandNameEn'),
            typeAr: s('vehicleTypeName'),
            typeEn: s('vehicleTypeNameEn'),
            model: s('carModel'),
            colorAr: s('colorName'),
            colorEn: s('colorNameEn'),
            plateLetters: s('carPlateLetters'),
            plateNumbers: s('carPlateNumbers'),
            statusCode: '',
            statusName: '',
            driverId: (j['driverId'] as num?)?.toInt(),
            driverNameAr: s('driverName'),
            driverNameEn: s('driverNameEn'),
            driverPhone: s('driverPhoneNumber'),
            driverPhotoUrl: photo.isEmpty ? null : photo,
          ),
  );
}

/// The server's status codes: Pending, UnderReview, Approved, Rejected,
/// Closed, Cancelled. An unknown one reads as pending.
CarRequestStatus carRequestStatusFromCode(String code) =>
    switch (code.toLowerCase()) {
      'underreview' => CarRequestStatus.underReview,
      'approved' => CarRequestStatus.approved,
      'rejected' => CarRequestStatus.rejected,
      'closed' => CarRequestStatus.closed,
      'cancelled' || 'canceled' => CarRequestStatus.cancelled,
      _ => CarRequestStatus.pending,
    };

/// Stand-in until the backend serves car requests. It keeps requests in
/// memory for this run of the app and starts with a few samples in other
/// states, so every screen can be seen. Nothing leaves the phone.
class DemoCarRequestService implements CarRequestService {
  DemoCarRequestService({
    this.delay = const Duration(milliseconds: 600),
    bool samples = true,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    if (samples) _requests.addAll(_samples(_now()));
  }

  final Duration delay;
  final DateTime Function() _now;
  final _requests = <CarRequest>[];
  int _next = 1041;

  @override
  Future<CarRequest> submit(CarRequestDraft draft) async {
    await Future<void>.delayed(delay);
    final now = _now();
    final r = CarRequest(
      number: '${_next++}',
      destination: draft.destination.trim(),
      mapsLink: draft.mapsLink.trim(),
      day: draft.tripDay(now),
      start: draft.start!,
      end: draft.end,
      notes: draft.notes.trim(),
      createdAt: now,
    );
    _requests.add(r);
    CarRequestService.changes.value++;
    return r;
  }

  @override
  Future<List<CarRequest>> myRequests() async {
    await Future<void>.delayed(delay);
    return [..._requests]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<CarRequest> cancel(CarRequest request) async {
    await Future<void>.delayed(delay);
    final number = request.number;
    final i = _requests.indexWhere((r) => r.number == number);
    if (i < 0 || !_requests[i].status.canCancel) {
      throw StateError('Request $number cannot be cancelled');
    }
    _requests[i] = _requests[i].withStatus(CarRequestStatus.cancelled);
    CarRequestService.changes.value++;
    return _requests[i];
  }

  static List<CarRequest> _samples(DateTime now) {
    final today = _day(now);
    const car = AssignedCar(
      id: 1,
      brandAr: 'تويوتا',
      brandEn: 'Toyota',
      typeAr: 'سيدان',
      typeEn: 'Sedan',
      model: 'Camry',
      colorAr: 'أسود',
      colorEn: 'Black',
      plateLetters: 'أ ب ج',
      plateNumbers: '1234',
      statusCode: 'AssignedToRequest',
      statusName: 'مع ضيف',
      driverId: 10,
      driverNameAr: 'سائق تجريبي',
      driverNameEn: 'Demo Driver',
      driverPhone: '+201000000003',
    );
    return [
      CarRequest(
        number: '1040',
        destination: 'مقر المؤتمر · البوابة الرئيسية',
        mapsLink: 'https://maps.app.goo.gl/demo1040',
        day: today,
        start: const DayTime(17, 0),
        end: const DayTime(18, 30),
        createdAt: now.subtract(const Duration(hours: 1)),
        status: CarRequestStatus.approved,
        opsReply: 'السائق في انتظاركم عند المدخل الرئيسي.',
        car: car,
        eta: const DayTime(16, 50),
      ),
      CarRequest(
        number: '1036',
        destination: 'معرض القاهرة الدولي للكتاب',
        mapsLink: 'https://maps.app.goo.gl/demo1036',
        day: today.subtract(const Duration(days: 1)),
        start: const DayTime(11, 0),
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        status: CarRequestStatus.closed,
        car: car,
        eta: const DayTime(10, 55),
      ),
      CarRequest(
        number: '1031',
        destination: 'خان الخليلي',
        mapsLink: 'https://maps.app.goo.gl/demo1031',
        day: today.subtract(const Duration(days: 1)),
        start: const DayTime(21, 0),
        createdAt: now.subtract(const Duration(days: 1, hours: 6)),
        status: CarRequestStatus.rejected,
        rejectionReason: 'لا تتوفر سيارات في هذا الوقت.',
      ),
    ];
  }
}
