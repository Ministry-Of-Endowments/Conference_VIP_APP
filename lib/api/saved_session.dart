import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_config.dart';
import 'session.dart';

/// The signed-in guest, kept between runs of the app so they do not sign in
/// each time.
///
/// The tokens and the profile go only to the Keychain / Keystore, never to
/// shared preferences, and never to a backup or another phone. The password
/// is not kept at all. Shared preferences hold one yes or no: an iPhone keeps
/// its Keychain when an app is deleted, and without that mark a new install
/// would open as whoever was here before.
class SavedSession {
  SavedSession._();

  static const _key = 'session';
  static const _markKey = 'session_saved';

  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );

  static Future<void> _last = Future.value();

  /// Makes what is kept match [Session]: writes it, or deletes it once the
  /// guest is signed out. One at a time, so a late write never brings back a
  /// session that ended. Never throws: at worst the guest signs in again.
  static Future<void> sync() => _next(() async {
    if (!Session.isSignedIn) return _delete();
    final value = jsonEncode({
      'server': ApiConfig.baseUrl,
      'accessToken': Session.accessToken,
      'refreshToken': Session.refreshToken,
      'roles': Session.roles,
      'userId': Session.userId,
      'profile': Session.profileJson,
    });
    await (await SharedPreferences.getInstance()).setBool(_markKey, true);
    await _storage.write(key: _key, value: value);
  });

  /// Deletes what is kept, before the guest is signed out on the server.
  static Future<void> forget() => _next(_delete);

  /// A storage that does not answer must not hold the sign-out.
  static Future<void> _next(Future<void> Function() step) =>
      _last = _last.then((_) async {
        try {
          await step().timeout(const Duration(seconds: 3));
        } catch (_) {
          // The phone's storage is not available.
        }
      });

  /// A widget test may end with a step still waiting on its own clock.
  @visibleForTesting
  static void reset() => _last = Future.value();

  static Future<void> _delete() async {
    await (await SharedPreferences.getInstance()).remove(_markKey);
    await _storage.delete(key: _key);
  }

  /// Fills [Session] with what is kept, without the network. Returns whether
  /// a guest is signed in.
  static Future<bool> restore() async {
    try {
      return await _restore().timeout(const Duration(seconds: 3));
    } catch (_) {
      // Unreadable, for example after a restore to a new phone.
      return false;
    }
  }

  static Future<bool> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_markKey) != true) {
      await _storage.delete(key: _key);
      return false;
    }
    final raw = await _storage.read(key: _key);
    if (raw == null) return false;
    final j = jsonDecode(raw) as Map<String, dynamic>;
    // A token goes only to the server that gave it.
    if (j['server'] != ApiConfig.baseUrl) return false;
    final access = j['accessToken'] as String;
    final refresh = j['refreshToken'] as String;
    final roles = (j['roles'] as List).cast<String>().toList();
    final profileJson = j['profile'] as String;
    final profile = GuestProfile.fromJson(
      jsonDecode(profileJson) as Map<String, dynamic>,
    );
    Session.accessToken = access;
    Session.refreshToken = refresh;
    Session.roles = roles;
    Session.userId = j['userId'] as int?;
    Session.profileJson = profileJson;
    Session.profile = profile;
    return true;
  }
}
