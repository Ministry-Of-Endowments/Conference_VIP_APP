import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import 'locale.dart';
import 'persona.dart';
import 'widgets.dart';

/// Opens the phone dialer on a driver's number: [phone], or else the
/// assigned driver's (`assignedCar.driverPhoneNumber`). When there is no
/// number, or the device cannot place calls (a simulator, a tablet), a
/// message says so instead.
Future<void> callDriver(BuildContext context, {String? phone}) => _call(
  context,
  phone ?? Persona.driverPhone,
  missing: tr(
    'لا يوجد رقم هاتف للسائق بعد.',
    'No phone number for the driver yet.',
  ),
  who: tr('رقم السائق', 'Driver'),
);

/// The same for the officer who meets the guest at the airport.
Future<void> callReception(BuildContext context, String phone) => _call(
  context,
  phone,
  missing: tr(
    'لا يوجد رقم هاتف لمسؤول الاستقبال بعد.',
    'No phone number for the reception officer yet.',
  ),
  who: tr('رقم مسؤول الاستقبال', 'Reception'),
);

/// The hotel, or the conference's person there: [name] is who answers.
Future<void> callHotel(BuildContext context, String phone, String name) =>
    _call(
      context,
      phone,
      missing: tr('لا يوجد رقم هاتف بعد.', 'No phone number yet.'),
      who: name,
    );

Future<void> _call(
  BuildContext context,
  String phone, {
  required String missing,
  required String who,
}) async {
  phone = phone.replaceAll(RegExp(r'[^\d+]'), '');
  if (phone.isEmpty) {
    showVipToast(context, missing, icon: 'phone');
    return;
  }
  var opened = false;
  try {
    opened = await launchUrl(Uri(scheme: 'tel', path: phone));
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) {
    showVipToast(
      context,
      tr(
        'تعذّر بدء الاتصال من هذا الجهاز. $who: \u200e$phone',
        'Could not start a call on this device. $who: $phone',
      ),
      icon: 'phone',
    );
  }
}
