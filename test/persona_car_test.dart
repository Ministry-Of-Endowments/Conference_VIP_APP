import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/persona.dart';

/// `GET /api/vip-guests/me`, as FRONTEND_GUESTS_AND_FLEET_INTEGRATION.md
/// shows it.
const _me = {
  'id': 1,
  'userId': 8,
  'fullName': 'ضيف VIP تجريبي',
  'protocolTitle': 'وزير',
  'countryName': 'مصر',
  'email': 'vip.guest@conference.local',
  'phoneNumber': '+201000000001',
  'userName': 'vipguest',
  'organization': 'وزارة الأوقاف',
  'carId': 1,
  'assignedCar': {
    'id': 1,
    'vehicleBrandName': 'تويوتا',
    'vehicleBrandNameEn': 'Toyota',
    'vehicleTypeName': 'سيدان',
    'vehicleTypeNameEn': 'Sedan',
    'model': 'Camry',
    'colorName': 'أسود',
    'colorNameEn': 'Black',
    'plateLetters': 'أ ب ج',
    'plateNumbers': '1234',
    'carStatusCode': 'AssignedToVipGuest',
    'carStatusName': 'مخصصة لضيف VIP',
    'driverId': 10,
    'driverName': 'سائق تجريبي',
    'driverNameEn': 'Demo Driver',
    'driverPhoneNumber': '+201000000003',
  },
  'photoDownloadUrl': '/api/vip-guests/1/photo',
  'userPhotoDownloadUrl': null,
};

void main() {
  tearDown(() {
    Session.clear();
    AppLocale.notifier.value = AppLocale.ar;
  });

  test('reads the assigned car and photo links', () {
    final p = GuestProfile.fromJson(_me);
    expect(p.organization, 'وزارة الأوقاف');
    expect(p.photoDownloadUrl, '/api/vip-guests/1/photo');
    expect(p.userPhotoDownloadUrl, isNull);
    expect(p.assignedCar?.driverPhone, '+201000000003');
    expect(p.assignedCar?.statusCode, 'AssignedToVipGuest');
    expect(p.assignedCar?.driverPhotoUrl, isNull);
  });

  test('reads the driver photo link when the API sends one', () {
    final json = Map<String, dynamic>.from(_me);
    json['assignedCar'] = {
      ...(_me['assignedCar'] as Map<String, dynamic>),
      'driverPhotoDownloadUrl': '/api/users/10/photo',
    };
    final p = GuestProfile.fromJson(json);
    expect(p.assignedCar?.driverPhotoUrl, '/api/users/10/photo');
  });

  test('shows the car and driver in Arabic', () {
    Session.profile = GuestProfile.fromJson(_me);
    AppLocale.notifier.value = AppLocale.ar;
    expect(Persona.hasCar, isTrue);
    expect(Persona.driver, 'سائق تجريبي');
    expect(Persona.driverInitial, 'س');
    expect(Persona.plate, 'أ ب ج ١٢٣٤');
    expect(Persona.carModel, 'تويوتا Camry · سيدان · أسود');
  });

  test('shows the car and driver in English', () {
    Session.profile = GuestProfile.fromJson(_me);
    AppLocale.notifier.value = AppLocale.en;
    expect(Persona.driver, 'Demo Driver');
    expect(Persona.driverInitial, 'D');
    expect(Persona.plate, '\u2067أ ب ج\u2069 1234');
    expect(Persona.carModel, 'Toyota Camry · Sedan · Black');
  });

  test('falls back to the Arabic driver name without an English one', () {
    final json = Map<String, dynamic>.from(_me);
    json['assignedCar'] = {
      ...(_me['assignedCar'] as Map<String, dynamic>),
      'driverNameEn': null,
    };
    Session.profile = GuestProfile.fromJson(json);
    AppLocale.notifier.value = AppLocale.en;
    expect(Persona.driver, '\u2067سائق تجريبي\u2069');
  });

  test('says when no car is assigned', () {
    Session.profile = GuestProfile.fromJson({..._me, 'assignedCar': null});
    AppLocale.notifier.value = AppLocale.en;
    expect(Persona.hasCar, isFalse);
    expect(Persona.carModel, 'No car assigned yet');
    expect(Persona.driver, 'No driver assigned yet');
    expect(Persona.plate, '—');
  });
}
