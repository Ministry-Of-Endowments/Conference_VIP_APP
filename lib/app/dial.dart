import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import 'locale.dart';
import 'persona.dart';
import 'widgets.dart';

/// Opens the phone dialer on a driver's number: [phone], or else the
/// assigned driver's (`assignedCar.driverPhoneNumber`). When there is no
/// number, or the device cannot place calls (a simulator, a tablet), a
/// message says so instead.
Future<void> callDriver(BuildContext context, {String? phone}) async {
  phone = (phone ?? Persona.driverPhone).replaceAll(RegExp(r'[^\d+]'), '');
  if (phone.isEmpty) {
    showVipToast(
      context,
      tr('لا يوجد رقم هاتف للسائق بعد.', 'No phone number for the driver yet.'),
      icon: 'phone',
    );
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
        'تعذّر بدء الاتصال من هذا الجهاز. رقم السائق: \u200e$phone',
        'Could not start a call on this device. Driver: $phone',
      ),
      icon: 'phone',
    );
  }
}
