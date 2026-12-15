import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/gen/app_localizations.dart';

export '../l10n/gen/app_localizations.dart';

/// The app language (Arabic or English), saved on the device.
class AppLocale {
  AppLocale._();

  static const ar = Locale('ar');
  static const en = Locale('en');
  static const supported = [ar, en];
  static const _key = 'app_locale';

  static final notifier = ValueNotifier<Locale>(ar);

  /// For code without a BuildContext (API messages, demo data).
  static bool get isAr => notifier.value.languageCode == 'ar';

  static Future<void> load() async {
    final code = (await SharedPreferences.getInstance()).getString(_key);
    if (code == 'en') notifier.value = en;
  }

  static Future<void> set(Locale locale) async {
    notifier.value = locale;
    await (await SharedPreferences.getInstance()).setString(
      _key,
      locale.languageCode,
    );
  }

  static Future<void> toggle() => set(isAr ? en : ar);
}

/// Picks the Arabic or English text in code that has no BuildContext,
/// such as demo data. Screens use `context.l10n` instead.
String tr(String ar, String en) => AppLocale.isAr ? ar : en;

const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

/// Writes [value] with Arabic-Indic digits in Arabic and Latin digits in
/// English. Use it for numbers that come from code or the API.
String localDigits(Object value) {
  final s = value.toString();
  if (!AppLocale.isAr) {
    return s.replaceAllMapped(
      RegExp('[٠-٩]'),
      (m) => '${_arabicDigits.indexOf(m[0]!)}',
    );
  }
  return s.replaceAllMapped(
    RegExp('[0-9]'),
    (m) => _arabicDigits[int.parse(m[0]!)],
  );
}

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  bool get isAr => Localizations.localeOf(this).languageCode == 'ar';
}
