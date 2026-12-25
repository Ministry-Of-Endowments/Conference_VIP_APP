import 'package:flutter/foundation.dart';

import 'api_client.dart';

// The guest's seats (/api/seating/me). The guest only reads them.

@immutable
class MySeat {
  const MySeat({required this.eventId, this.row = '', this.seat = ''});

  /// Null when the server does not say which event the seat is for: nothing
  /// can show it then.
  static MySeat? fromJson(Map<String, dynamic> j) {
    final id = j['programEventId'];
    final seat = '${j['seatNumber'] ?? ''}'.trim();
    if (id is! num || seat.isEmpty) return null;
    return MySeat(
      eventId: id.toInt(),
      row: '${j['rowLabel'] ?? ''}'.trim(),
      seat: seat,
    );
  }

  final int eventId;
  final String row;
  final String seat;
}

abstract class SeatingService {
  /// Tests put a fake here.
  static SeatingService instance = ApiSeatingService();

  /// The seats as last loaded; null before the first load.
  static final current = ValueNotifier<List<MySeat>?>(null);

  static int _loads = 0;

  Future<List<MySeat>> load();

  static MySeat? of(int eventId) {
    for (final s in current.value ?? const <MySeat>[]) {
      if (s.eventId == eventId) return s;
    }
    return null;
  }

  /// Loads [current] again. Never throws: an event is complete without its
  /// seat. A late answer never shows to the next guest who signs in.
  static Future<void> refresh() async {
    final load = ++_loads;
    try {
      final seats = await instance.load();
      if (load == _loads) current.value = seats;
    } catch (_) {
      // What it had still shows.
    }
  }

  static void clear() {
    _loads++;
    current.value = null;
  }
}

class ApiSeatingService implements SeatingService {
  @override
  Future<List<MySeat>> load() async => [
    for (final s in await ApiClient.getList('/api/seating/me'))
      ?MySeat.fromJson(s),
  ];
}
