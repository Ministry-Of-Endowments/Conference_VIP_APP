import 'package:flutter/foundation.dart';

import 'api_client.dart';

// The guest's seats in the halls (/api/seating/me). The organisers give them;
// the guest only reads them.

@immutable
class HallSeat {
  const HallSeat({required this.hall, required this.row, required this.seat});

  factory HallSeat.fromJson(Map<String, dynamic> j) {
    String text(Object? v) => v is String ? v.trim() : '';
    final venue = text(j['venueName']);
    return HallSeat(
      hall: venue.isEmpty ? text(j['mapName']) : venue,
      row: text(j['rowLabel']),
      seat: text(j['seatNumber']),
    );
  }

  /// The hall, or its seating map's name while no hall is set.
  final String hall;
  final String row;
  final String seat;
}

abstract class SeatService {
  /// Tests put a fake here.
  static SeatService instance = ApiSeatService();

  /// The seats as last loaded, one for each hall; null before the first load.
  static final current = ValueNotifier<List<HallSeat>?>(null);

  static int _loads = 0;

  Future<List<HallSeat>> load();

  /// Loads [current] again. A late answer never replaces a newer one, nor
  /// shows to the next guest who signs in.
  static Future<void> refresh() async {
    final load = ++_loads;
    final seats = await instance.load();
    if (load == _loads) current.value = seats;
  }

  static void clear() {
    _loads++;
    current.value = null;
  }
}

class ApiSeatService implements SeatService {
  @override
  Future<List<HallSeat>> load() async => [
    for (final j in await ApiClient.getList('/api/seating/me'))
      HallSeat.fromJson(j),
  ];
}
