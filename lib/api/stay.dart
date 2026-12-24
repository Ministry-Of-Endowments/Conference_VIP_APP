import 'package:flutter/foundation.dart';

import '../app/cairo_time.dart';
import 'api_client.dart';

// The guest's hotel, room and dates (/api/accommodations/me). The operations
// room sets them; the guest only reads them.

enum StayStatus { awaiting, checkedIn, checkedOut }

@immutable
class HotelStay {
  const HotelStay({
    required this.hotel,
    this.address = '',
    this.location,
    this.hotelPhone = '',
    this.room = '',
    this.roomTypeAr = '',
    this.roomTypeEn = '',
    required this.checkIn,
    required this.checkOut,
    required this.nights,
    this.arrivedAt,
    this.leftAt,
    this.status = StayStatus.awaiting,
    this.supervisor = '',
    this.supervisorPhone = '',
  });

  /// Null when a part the screen cannot do without is missing.
  static HotelStay? fromJson(Map<String, dynamic> j) {
    Map<String, dynamic> part(String key) =>
        j[key] is Map<String, dynamic> ? j[key] as Map<String, dynamic> : {};
    String text(Object? v) => v is String ? v.trim() : '';
    // A calendar date: only the day counts, in any time zone.
    DateTime? day(Object? v) => v is String && v.length >= 10
        ? DateTime.tryParse(v.substring(0, 10))
        : null;
    DateTime? cairo(Object? v) => switch (parseUtc(v)) {
      final utc? => toCairo(utc),
      null => null,
    };

    final hotel = part('hotel');
    final stay = part('accommodation');
    final supervisor = part('supervisor');
    final checkIn = day(stay['checkInDate']);
    final checkOut = day(stay['checkOutDate']);
    if (text(hotel['name']).isEmpty || checkIn == null || checkOut == null) {
      return null;
    }
    final lat = hotel['latitude'];
    final lng = hotel['longitude'];
    final nights = stay['numberOfNights'];
    return HotelStay(
      hotel: text(hotel['name']),
      address: text(hotel['address']),
      location: lat is num && lng is num && (lat != 0 || lng != 0)
          ? (lat.toDouble(), lng.toDouble())
          : null,
      hotelPhone: text(hotel['phoneNumber']),
      room: text(stay['roomNumber']),
      roomTypeAr: text(stay['roomTypeName']),
      roomTypeEn: text(stay['roomTypeNameEn']),
      checkIn: checkIn,
      checkOut: checkOut,
      nights: nights is num
          ? nights.toInt()
          : DateTime.utc(checkOut.year, checkOut.month, checkOut.day)
                .difference(
                  DateTime.utc(checkIn.year, checkIn.month, checkIn.day),
                )
                .inDays,
      arrivedAt: cairo(stay['actualCheckInAt']),
      leftAt: cairo(stay['actualCheckOutAt']),
      status: switch (stay['operationalStatus']) {
        'CheckedIn' => StayStatus.checkedIn,
        'CheckedOut' => StayStatus.checkedOut,
        _ => StayStatus.awaiting,
      },
      supervisor: text(supervisor['fullName']),
      supervisorPhone: text(supervisor['phoneNumber']),
    );
  }

  /// In Arabic only, as the server has it.
  final String hotel;
  final String address;

  /// Latitude and longitude.
  final (double, double)? location;
  final String hotelPhone;

  /// Empty until the hotel gives one.
  final String room;
  final String roomTypeAr;
  final String roomTypeEn;

  /// Planned days.
  final DateTime checkIn;
  final DateTime checkOut;
  final int nights;

  /// Cairo times, once the hotel has recorded them.
  final DateTime? arrivedAt;
  final DateTime? leftAt;
  final StayStatus status;

  /// The conference's person at the hotel.
  final String supervisor;
  final String supervisorPhone;

  Uri? get mapUri => switch (location) {
    (final lat, final lng) => Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '$lat,$lng',
    }),
    null => null,
  };
}

/// What the server answered: [stay] is null until a hotel is assigned, and
/// again if it is cancelled.
@immutable
class StayAnswer {
  const StayAnswer(this.stay);

  final HotelStay? stay;
}

abstract class StayService {
  /// Tests put a fake here.
  static StayService instance = ApiStayService();

  /// The answer as last loaded; null before the first load.
  static final current = ValueNotifier<StayAnswer?>(null);

  static int _loads = 0;

  Future<HotelStay?> load();

  /// Loads [current] again. A late answer never replaces a newer one, nor
  /// shows to the next guest who signs in.
  static Future<void> refresh() async {
    final load = ++_loads;
    final stay = await instance.load();
    if (load == _loads) current.value = StayAnswer(stay);
  }

  static void clear() {
    _loads++;
    current.value = null;
  }
}

class ApiStayService implements StayService {
  /// With no hotel the server answers `data: null`, read as an empty object.
  @override
  Future<HotelStay?> load() async =>
      HotelStay.fromJson(await ApiClient.get('/api/accommodations/me'));
}
