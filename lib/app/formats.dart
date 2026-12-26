import '../api/car_requests.dart';
import '../api/session.dart';
import '../api/travel.dart';
import 'locale.dart';

const _daysAr = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];
const _daysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _monthsAr = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];
const _monthsEn = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// For example «الثلاثاء ٢٦ يناير» or «Tue, 26 Jan».
String formatDay(DateTime d) => tr(
  '${_daysAr[d.weekday - 1]} ${localDigits(d.day)} ${_monthsAr[d.month - 1]}',
  '${_daysEn[d.weekday - 1]}, ${d.day} ${_monthsEn[d.month - 1]}',
);

/// For example «٢٦ يناير» or «26 Jan».
String formatDate(DateTime d) => tr(
  '${localDigits(d.day)} ${_monthsAr[d.month - 1]}',
  '${d.day} ${_monthsEn[d.month - 1]}',
);

/// For example «الثلاثاء» or "Tue".
String formatWeekday(DateTime d) =>
    tr(_daysAr[d.weekday - 1], _daysEn[d.weekday - 1]);

/// For example «يناير ٢٠٢٧» or "Jan 2027".
String formatMonth(DateTime d) => tr(
  '${_monthsAr[d.month - 1]} ${localDigits(d.year)}',
  '${_monthsEn[d.month - 1]} ${d.year}',
);

/// For example «٣:٣٠ م» or «3:30 PM».
String formatTime(DayTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  final pm = t.hour >= 12;
  return '${localDigits('$h:$m')} ${pm ? tr('م', 'PM') : tr('ص', 'AM')}';
}

/// «اليوم», «غدًا», «أمس» or the full day, for a trip on [day].
String formatTripDay(DateTime day, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final d = DateTime(day.year, day.month, day.day);
  final diff = d.difference(today).inDays;
  if (diff == 0) return tr('اليوم', 'Today');
  if (diff == 1) return tr('غدًا', 'Tomorrow');
  if (diff == -1) return tr('أمس', 'Yesterday');
  return formatDay(d);
}

/// The trip's day and times: «اليوم · ٥:٠٠ م – ٦:٣٠ م».
String formatTrip(CarRequest r, DateTime now) {
  final times = r.end == null
      ? formatTime(r.start)
      : '${formatTime(r.start)} – ${formatTime(r.end!)}';
  return '${formatTripDay(r.day, now)} · $times';
}

String _pick(String ar, String en) => AppLocale.isAr || en.isEmpty ? ar : en;

/// «تويوتا Camry · سيدان · أسود».
String formatCarLine(AssignedCar c) => [
  [_pick(c.brandAr, c.brandEn), c.model].where((v) => v.isNotEmpty).join(' '),
  _pick(c.typeAr, c.typeEn),
  _pick(c.colorAr, c.colorEn),
].where((v) => v.isNotEmpty).join(' · ');

/// Plate letters stay Arabic, as on the plate.
String formatPlate(AssignedCar c) =>
    '${AppLocale.isAr ? c.plateLetters : '\u2067${c.plateLetters}\u2069'} '
            '${localDigits(c.plateNumbers)}'
        .trim();

String formatDriverName(AssignedCar c) => _pick(c.driverNameAr, c.driverNameEn);

String formatClock(DateTime d) => formatTime(DayTime(d.hour, d.minute));

/// «٤ س ٥٠ د» or "4h 50m"; from a day on, «٢ يوم ٣ س» or "2d 3h".
String formatDuration(Duration d) {
  final h = d.inHours % 24;
  final m = d.inMinutes % 60;
  return [
    if (d.inDays > 0) formatDays(d.inDays),
    if (h > 0) tr('${localDigits(h)} س', '${h}h'),
    if (m > 0 || d.inMinutes == 0) tr('${localDigits(m)} د', '${m}m'),
  ].join(' ');
}

/// «٣ أيام» or "3d".
String formatDays(int n) => tr(
  '${localDigits(n)} ${switch (n % 100) {
    >= 3 && <= 10 => 'أيام',
    >= 11 => 'يومًا',
    _ => 'يوم',
  }}',
  '${n}d',
);

/// The airport's name, or its code when there is no name.
String formatAirport(Airport a) {
  final name = _pick(a.nameAr, a.nameEn);
  return name.isEmpty ? a.code : name;
}

/// «مصر للطيران · MS 912».
String formatFlight(FlightLeg leg) => [
  _pick(leg.airlineAr, leg.airlineEn),
  leg.number,
].where((v) => v.isNotEmpty).join(' · ');

/// The server has terminals in Arabic only: «صالة 2» or «الصالة الموسمية».
String formatTerminal(String name) {
  if (AppLocale.isAr) return localDigits(name);
  final number = RegExp(r'^صالة\s*(\d+)$').firstMatch(name)?.group(1);
  if (number != null) return 'Terminal $number';
  return name == 'الصالة الموسمية' ? 'Seasonal Terminal' : name;
}

/// A phone number that reads left to right inside Arabic text.
String formatPhone(String phone) => phone.isEmpty ? '' : '\u200e$phone';
