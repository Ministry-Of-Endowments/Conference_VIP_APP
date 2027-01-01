import 'package:flutter/foundation.dart';

/// The signed-in guest, as `GET /api/vip-guests/me` (VIP) or
/// `GET /api/guests/me` (regular foreign guest) returns it.
@immutable
class GuestProfile {
  const GuestProfile({
    required this.id,
    required this.fullName,
    required this.protocolTitle,
    required this.countryName,
    required this.email,
    required this.phoneNumber,
    required this.userName,
    required this.guestCategoryName,
    this.organization = '',
    this.assignedCar,
    this.photoDownloadUrl,
    this.userPhotoDownloadUrl,
  });

  factory GuestProfile.fromJson(Map<String, dynamic> j) => GuestProfile(
    id: (j['id'] as num?)?.toInt() ?? 0,
    fullName: j['fullName'] as String? ?? '',
    protocolTitle: j['protocolTitle'] as String? ?? '',
    countryName: j['countryName'] as String? ?? '',
    email: j['email'] as String? ?? '',
    phoneNumber: j['phoneNumber'] as String? ?? '',
    userName: j['userName'] as String? ?? '',
    guestCategoryName: j['guestCategoryName'] as String? ?? '',
    organization: j['organization'] as String? ?? '',
    assignedCar: j['assignedCar'] is Map<String, dynamic>
        ? AssignedCar.fromJson(j['assignedCar'] as Map<String, dynamic>)
        : null,
    photoDownloadUrl: _url(j['photoDownloadUrl']),
    userPhotoDownloadUrl: _url(j['userPhotoDownloadUrl']),
  );

  static String? _url(Object? v) => v is String && v.isNotEmpty ? v : null;

  final int id;
  final String fullName;
  final String protocolTitle;
  final String countryName;
  final String email;
  final String phoneNumber;
  final String userName;
  final String guestCategoryName;
  final String organization;

  /// The car the operations team assigned, or null when none is assigned.
  final AssignedCar? assignedCar;

  /// The VIP protocol photo (`GET /api/vip-guests/{id}/photo`), if uploaded.
  final String? photoDownloadUrl;

  /// The optional account photo (`GET /api/users/{userId}/photo`).
  final String? userPhotoDownloadUrl;
}

/// The guest's assigned car and driver, as `assignedCar` in the guest
/// details. Brand, type and color come in Arabic (`…Name`) and English
/// (`…NameEn`); car status has a stable `carStatusCode`.
@immutable
class AssignedCar {
  const AssignedCar({
    required this.id,
    required this.brandAr,
    required this.brandEn,
    required this.typeAr,
    required this.typeEn,
    required this.model,
    required this.colorAr,
    required this.colorEn,
    required this.plateLetters,
    required this.plateNumbers,
    required this.statusCode,
    required this.statusName,
    required this.driverId,
    required this.driverNameAr,
    required this.driverNameEn,
    required this.driverPhone,
    this.driverPhotoUrl,
  });

  factory AssignedCar.fromJson(Map<String, dynamic> j) {
    String s(String k) => (j[k] as String?)?.trim() ?? '';
    return AssignedCar(
      id: (j['id'] as num?)?.toInt() ?? 0,
      brandAr: s('vehicleBrandName'),
      brandEn: s('vehicleBrandNameEn'),
      typeAr: s('vehicleTypeName'),
      typeEn: s('vehicleTypeNameEn'),
      model: s('model'),
      colorAr: s('colorName'),
      colorEn: s('colorNameEn'),
      plateLetters: s('plateLetters'),
      plateNumbers: s('plateNumbers'),
      statusCode: s('carStatusCode'),
      statusName: s('carStatusName'),
      driverId: (j['driverId'] as num?)?.toInt(),
      driverNameAr: s('driverName'),
      driverNameEn: s('driverNameEn'),
      driverPhone: s('driverPhoneNumber'),
      driverPhotoUrl: s('driverPhotoDownloadUrl').isEmpty
          ? null
          : s('driverPhotoDownloadUrl'),
    );
  }

  final int id;
  final String brandAr;
  final String brandEn;
  final String typeAr;
  final String typeEn;
  final String model;
  final String colorAr;
  final String colorEn;
  final String plateLetters;
  final String plateNumbers;
  final String statusCode;
  final String statusName;
  final int? driverId;
  final String driverNameAr;
  final String driverNameEn;
  final String driverPhone;

  /// The driver's account photo, when the API sends
  /// `driverPhotoDownloadUrl`. Null shows the driver's initial.
  final String? driverPhotoUrl;
}

/// Tokens and profile for this run of the app. SavedSession keeps them, in
/// the Keychain / Keystore, for the next one.
class Session {
  Session._();

  static String? accessToken;
  static String? refreshToken;
  static List<String> roles = const [];

  /// The account's id (not the guest's), as comments carry their author.
  static int? userId;
  static GuestProfile? profile;

  /// The profile JSON as last loaded, to tell a real change from a reload
  /// that brought the same data.
  static String? profileJson;

  /// Counts profile changes after sign-in (a new car or driver, for
  /// example). Screens that show the profile rebuild when it moves.
  static final changes = ValueNotifier<int>(0);

  /// Counts profile reloads, changed or not. Photos on screen load again
  /// when it moves, as a file can be replaced behind the same link.
  static final reloads = ValueNotifier<int>(0);

  /// Counts sessions the server ended: the account was disabled, the guest
  /// apologised, or the password was reset (Mini-SRS FR-GST-11, BR-GST-05).
  /// The app root sends the guest back to the sign-in screen when it moves.
  static final ended = ValueNotifier<int>(0);

  /// Account roles for a VIP guest (minister or mufti, with a permanent car)
  /// and for a regular foreign guest (who requests cars).
  static const vipRole = 'VipGuest';
  static const guestRole = 'Guest';

  /// The account of someone who travels with a guest. The server gives them
  /// their own flights, stay and ticket, and nothing else of the app.
  static const companionRole = 'Companion';

  /// Whether the signed-in guest is a VIP. A regular guest gets the car
  /// request screens instead of a permanent car.
  static bool get isVip => roles.contains(vipRole);

  /// Whether a companion is signed in, and not a guest.
  static bool get isCompanion =>
      roles.contains(companionRole) &&
      !roles.contains(vipRole) &&
      !roles.contains(guestRole);

  /// The guest's photo bytes: the VIP protocol photo, else the account
  /// photo, else null. Loaded after sign-in; screens listen to it.
  static final photo = ValueNotifier<Uint8List?>(null);

  /// The assigned driver's photo bytes, or null to show the initial.
  static final driverPhoto = ValueNotifier<Uint8List?>(null);

  static bool get isSignedIn => accessToken != null && profile != null;

  static void clear() {
    accessToken = null;
    refreshToken = null;
    roles = const [];
    userId = null;
    profile = null;
    profileJson = null;
    photo.value = null;
    driverPhoto.value = null;
  }
}
