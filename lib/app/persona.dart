import 'package:flutter/widgets.dart';

import '../api/session.dart';
import 'locale.dart';

/// The guest shown across the app.
///
/// Identity fields (name, title, country, phone, email, VIP number) and the
/// assigned car and driver come from the signed-in guest's profile
/// (`GET /api/vip-guests/me`). Everything the API does not serve yet (hotel,
/// flight, coordinator, companion, invitation) is demo data.
class Persona {
  static GuestProfile? get _p => Session.profile;

  static String get fullName => _iso(_p?.fullName ?? '');
  static String get name => fullName;
  static String get role => _iso(_p?.protocolTitle ?? '');
  static String get roleShort => role;
  static String get country => _iso(_p?.countryName ?? '');

  /// The API sends Arabic names and titles. Inside English (left-to-right)
  /// text, a mixed value such as «ضيف VIP تجريبي» would show its words in the
  /// wrong order, so it is wrapped in a right-to-left isolate (RLI … PDI).
  static String _iso(String v) =>
      !AppLocale.isAr && RegExp('[\u0600-\u06FF]').hasMatch(v)
      ? '\u2067$v\u2069'
      : v;
  static String get username => _p?.userName ?? '';

  /// VIP guests (ministers and muftis) have a permanent car and driver;
  /// regular foreign guests request a car for each trip instead.
  static bool get isVip => Session.isVip;
  static String get email => _p?.email ?? '';

  /// Shown left to right inside Arabic text.
  static String get phone {
    final v = _p?.phoneNumber ?? '';
    return v.isEmpty ? '' : '\u200e$v';
  }

  /// First letter of the name, skipping titles such as «د.», «معالي» or «Dr.».
  static String get initial {
    const titles = {
      'معالي',
      'سعادة',
      'فضيلة',
      'سماحة',
      'د.',
      'أ.',
      'أ.د.',
      'م.',
      'الشيخ',
      'السيد',
      'السيدة',
      'H.E.',
      'Dr.',
      'Prof.',
      'Mr.',
      'Ms.',
      'Mrs.',
      'Eng.',
      'Sheikh',
    };
    final plain = _p?.fullName ?? '';
    for (final w in plain.split(RegExp(r'\s+'))) {
      if (w.isNotEmpty && !titles.contains(w)) return w.characters.first;
    }
    return plain.isEmpty ? '' : plain.characters.first;
  }

  /// The guest record id as a five-digit VIP number, in the app's digits.
  static String get vipNo {
    return localDigits((_p?.id ?? 0).toString().padLeft(5, '0'));
  }

  // Not served by the API yet: demo data in both languages.
  static const invitation = 'CN37-0412';

  static String get companion => tr('أ. سارة المنصوري', 'Ms. Sara Al-Mansouri');
  static String get companionRole =>
      tr('مرافقة · مديرة المكتب', 'Companion · Office Director');

  static String get hotel => tr('فندق الماسة', 'Al Masa Hotel');
  static String get room => tr('جناح ١٢٠٤', 'Suite 1204');
  static String get floor => tr('الطابق ١٢', 'Floor 12');
  static String get checkIn => tr('الأحد ٢٥ يناير', 'Sun, 25 Jan');
  static String get checkOut => tr('الأربعاء ٢٨ يناير', 'Wed, 28 Jan');

  static const flightNo = 'MS 912';
  static String get flightFrom => tr('الدار البيضاء', 'Casablanca');
  static String get flightArrive => localDigits('14:30');

  static String get coordinator =>
      tr('أ. نور الهدى سالم', 'Ms. Nour El-Hoda Salem');
  static String get coordinatorInitial => tr('ن', 'N');
  static AssignedCar? get _car => _p?.assignedCar;

  /// Whether the operations team has assigned a car to the guest.
  static bool get hasCar => _car != null;

  /// The driver's name: English when the UI is English and the API has one.
  static String get driver {
    final c = _car;
    if (c == null || (c.driverNameAr.isEmpty && c.driverNameEn.isEmpty)) {
      return tr('لم يُحدَّد سائق بعد', 'No driver assigned yet');
    }
    final en = c.driverNameEn.isNotEmpty ? c.driverNameEn : c.driverNameAr;
    return _iso(AppLocale.isAr || en.isEmpty ? c.driverNameAr : en);
  }

  /// The driver's phone number as the API sends it, or empty.
  static String get driverPhone => _car?.driverPhone ?? '';

  /// First letter of the driver's name in the current language.
  static String get driverInitial {
    final c = _car;
    final n = c == null
        ? ''
        : (!AppLocale.isAr && c.driverNameEn.isNotEmpty
              ? c.driverNameEn
              : c.driverNameAr);
    return n.isEmpty ? '–' : n.characters.first.toUpperCase();
  }

  /// Plate letters and numbers; the letters stay Arabic as on the plate.
  static String get plate {
    final c = _car;
    if (c == null) return '—';
    final letters = AppLocale.isAr
        ? c.plateLetters
        : '\u2067${c.plateLetters}\u2069';
    return '$letters ${localDigits(c.plateNumbers)}'.trim();
  }

  /// Brand and model, type, then color: for example
  /// «تويوتا Camry · سيدان · أسود» or «Toyota Camry · Sedan · Black».
  static String get carModel {
    final c = _car;
    if (c == null) return tr('لم تُخصَّص سيارة بعد', 'No car assigned yet');
    String pick(String ar, String en) =>
        AppLocale.isAr ? ar : (en.isNotEmpty ? en : ar);
    final name = [
      pick(c.brandAr, c.brandEn),
      c.model,
    ].where((v) => v.isNotEmpty).join(' ');
    final type = pick(c.typeAr, c.typeEn);
    final color = pick(c.colorAr, c.colorEn);
    return _iso([name, type, color].where((v) => v.isNotEmpty).join(' · '));
  }
}
