import '../api/car_requests.dart';
import '../api/session.dart';
import 'locale.dart';

/// For example «الثلاثاء ٢٦ يناير» or «Tue, 26 Jan».
String formatDay(DateTime d) {
  const daysAr = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];
  const daysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const monthsAr = [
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
  const monthsEn = [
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
  return tr(
    '${daysAr[d.weekday - 1]} ${localDigits(d.day)} ${monthsAr[d.month - 1]}',
    '${daysEn[d.weekday - 1]}, ${d.day} ${monthsEn[d.month - 1]}',
  );
}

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
