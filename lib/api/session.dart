import 'package:flutter/foundation.dart';

/// The signed-in VIP guest, as `GET /api/vip-guests/me` returns it.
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
  );

  final int id;
  final String fullName;
  final String protocolTitle;
  final String countryName;
  final String email;
  final String phoneNumber;
  final String userName;
  final String guestCategoryName;
}

/// Tokens and profile for this run of the app. Kept in memory only: the
/// guest signs in again after the app is closed, with the password or with
/// the fingerprint (see BiometricLogin).
class Session {
  Session._();

  static String? accessToken;
  static String? refreshToken;
  static List<String> roles = const [];
  static GuestProfile? profile;

  static bool get isSignedIn => accessToken != null && profile != null;

  static void clear() {
    accessToken = null;
    refreshToken = null;
    roles = const [];
    profile = null;
  }
}
