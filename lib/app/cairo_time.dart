/// Conference times are Cairo times, whatever zone the guest's phone is in.
/// The API sends and takes UTC; these convert between the two.
///
/// A "Cairo" DateTime here is a plain (local-kind) DateTime whose fields read
/// as Cairo wall-clock time, so the screens can show and compare them as is.
///
/// Egypt keeps summer time (UTC+3) from the last Friday of April to the last
/// Thursday of October, and UTC+2 the rest of the year. The switch happens
/// around midnight; the hour or so around it may read an hour off.
library;

DateTime _lastWeekday(int year, int month, int weekday) {
  var d = DateTime.utc(year, month + 1, 0);
  while (d.weekday != weekday) {
    d = d.subtract(const Duration(days: 1));
  }
  return d;
}

bool _summer(int year, int month, int day) {
  final d = DateTime.utc(year, month, day);
  final start = _lastWeekday(year, DateTime.april, DateTime.friday);
  final end = _lastWeekday(year, DateTime.october, DateTime.thursday);
  return !d.isBefore(start) && !d.isAfter(end);
}

/// Hours ahead of UTC in Cairo on that wall-clock day.
int cairoOffsetHours(int year, int month, int day) =>
    _summer(year, month, day) ? 3 : 2;

/// [utc] as Cairo wall-clock time.
DateTime toCairo(DateTime utc) {
  final u = utc.toUtc();
  var c = u.add(const Duration(hours: 2));
  if (_summer(c.year, c.month, c.day)) c = u.add(const Duration(hours: 3));
  return DateTime(c.year, c.month, c.day, c.hour, c.minute, c.second);
}

/// A Cairo wall-clock time as UTC.
DateTime fromCairo(DateTime cairo) {
  final offset = cairoOffsetHours(cairo.year, cairo.month, cairo.day);
  return DateTime.utc(
    cairo.year,
    cairo.month,
    cairo.day,
    cairo.hour,
    cairo.minute,
    cairo.second,
  ).subtract(Duration(hours: offset));
}

/// Now, as Cairo wall-clock time.
DateTime cairoNow() => toCairo(DateTime.now().toUtc());

/// Reads an API timestamp. The API's times are UTC; one sent without a
/// zone (no `Z`) is read as UTC too, not as the phone's time.
DateTime? parseUtc(Object? value) {
  if (value is! String || value.isEmpty) return null;
  final hasZone = RegExp(r'(Z|[+-]\d\d:?\d\d)$').hasMatch(value);
  return DateTime.tryParse(hasZone ? value : '${value}Z')?.toUtc();
}
