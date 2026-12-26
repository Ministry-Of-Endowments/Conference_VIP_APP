import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/locale.dart';
import 'api_client.dart';
import 'session.dart';

/// What the phone can check. Android does not say which sensor it has, so
/// everything there is called a fingerprint.
enum BiometricKind { none, fingerprint, face }

/// The outcome of asking the phone to confirm who is holding it.
enum BiometricResult { ok, cancelled, locked, failed }

/// Sign-in with the phone's fingerprint (or Face ID).
///
/// For signing in, not for opening the app: a guest who is still signed in
/// goes straight in (see SavedSession), and this saves typing the password
/// after a sign-out.
///
/// The password is never stored. Turning this on keeps the refresh token in
/// the Keychain / Keystore, and it is used only after the phone confirms the
/// guest. The server ends that token some days after the last password
/// sign-in (`RefreshTokenDays`); the guest then types the password once and
/// the new token takes its place.
class BiometricLogin {
  BiometricLogin._();

  static const _userKey = 'biometric_user';
  static const _askedKey = 'biometric_asked';
  static const _tokenKey = 'biometric_refresh_token';

  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );
  static final _auth = LocalAuthentication();

  /// Changes when it is turned on or off, for the switch in My Account.
  static final enabled = ValueNotifier<bool>(false);

  static String get _currentUser => Session.profile?.userName ?? '';

  /// The biometrics set up on this phone.
  static Future<BiometricKind> kind() async {
    try {
      final found = await _auth.getAvailableBiometrics();
      if (found.isEmpty) return BiometricKind.none;
      return Platform.isIOS && found.contains(BiometricType.face)
          ? BiometricKind.face
          : BiometricKind.fingerprint;
    } on PlatformException {
      return BiometricKind.none;
    } on LocalAuthException {
      return BiometricKind.none;
    } on MissingPluginException {
      return BiometricKind.none;
    }
  }

  /// Whether the signed-in guest has it on.
  static Future<bool> isEnabled() async {
    final user = (await SharedPreferences.getInstance()).getString(_userKey);
    return user != null && user == _currentUser;
  }

  /// Whether the sign-in screen can offer it: it is on and a token is stored.
  static Future<bool> canSignIn() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_userKey) == null) return false;
    return await _readToken() != null && await kind() != BiometricKind.none;
  }

  /// Whether to show the pop-up: the guest has not been asked on this phone.
  static Future<bool> shouldOffer() async {
    if (!Session.isSignedIn || await isEnabled()) return false;
    final prefs = await SharedPreferences.getInstance();
    final asked = prefs.getStringList(_askedKey) ?? const [];
    return !asked.contains(_currentUser) && await kind() != BiometricKind.none;
  }

  static Future<void> markAsked() async {
    final prefs = await SharedPreferences.getInstance();
    final asked = prefs.getStringList(_askedKey) ?? const [];
    if (asked.contains(_currentUser)) return;
    await prefs.setStringList(_askedKey, [...asked, _currentUser]);
  }

  /// Asks for the fingerprint, then keeps the refresh token.
  static Future<BiometricResult> enable(AppLocalizations l) async {
    final result = await _confirm(l);
    final token = Session.refreshToken;
    if (result != BiometricResult.ok) return result;
    if (token == null) return BiometricResult.failed;
    try {
      await _storage.write(key: _tokenKey, value: token);
    } on PlatformException {
      return BiometricResult.failed;
    }
    await (await SharedPreferences.getInstance()).setString(
      _userKey,
      _currentUser,
    );
    enabled.value = true;
    return BiometricResult.ok;
  }

  static Future<void> disable() async {
    await (await SharedPreferences.getInstance()).remove(_userKey);
    await _deleteToken();
    enabled.value = false;
  }

  /// Asks for the fingerprint, then signs in with the stored token.
  /// Throws an [ApiException] if the server refuses or cannot be reached.
  static Future<BiometricResult> signIn(AppLocalizations l) async {
    final result = await _confirm(l);
    if (result != BiometricResult.ok) return result;
    final token = await _readToken();
    if (token == null) throw ApiException(l.bioExpired, statusCode: 401);
    try {
      await ApiClient.resume(token);
    } on ApiException catch (e) {
      if (e.statusCode != 401) rethrow;
      // Ended by the server. It stays on: the next password sign-in stores a
      // new token.
      await _deleteToken();
      throw ApiException(l.bioExpired, statusCode: 401);
    }
    return BiometricResult.ok;
  }

  /// After a password sign-in: keeps the newest token for the same guest, and
  /// forgets the one of another guest.
  static Future<void> onPasswordSignIn() async {
    final prefs = await SharedPreferences.getInstance();
    final user = prefs.getString(_userKey);
    if (user == null) return;
    if (user != _currentUser) return disable();
    try {
      await _storage.write(key: _tokenKey, value: Session.refreshToken);
    } on PlatformException {
      // The guest is signed in; only the fingerprint is unavailable next time.
    }
  }

  static Future<BiometricResult> _confirm(AppLocalizations l) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: l.bioReason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
        authMessages: [
          AndroidAuthMessages(
            signInTitle: l.appTitle,
            signInHint: '',
            cancelButton: l.cancel,
          ),
        ],
      );
      return ok ? BiometricResult.ok : BiometricResult.failed;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.authInProgress ||
        LocalAuthExceptionCode.userRequestedFallback =>
          BiometricResult.cancelled,
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => BiometricResult.locked,
        _ => BiometricResult.failed,
      };
    } on PlatformException {
      return BiometricResult.failed;
    }
  }

  static Future<String?> _readToken() async {
    try {
      return await _storage.read(key: _tokenKey);
    } on PlatformException {
      return null; // Unreadable, for example after a restore to a new phone.
    }
  }

  static Future<void> _deleteToken() async {
    try {
      await _storage.delete(key: _tokenKey);
    } on PlatformException {
      // Nothing to remove.
    }
  }
}

/// How to name and draw each kind.
extension BiometricLabels on BiometricKind {
  String label(AppLocalizations l) =>
      this == BiometricKind.face ? l.bioFaceId : l.bioFingerprint;
  String get icon => this == BiometricKind.face ? 'face_id' : 'fingerprint';
}

extension BiometricMessages on BiometricResult {
  /// What to tell the guest; null when there is nothing to say.
  String? message(AppLocalizations l) => switch (this) {
    BiometricResult.locked => l.bioLocked,
    BiometricResult.failed => l.bioFailed,
    _ => null,
  };
}
