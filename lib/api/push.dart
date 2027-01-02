import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/locale.dart';
import 'api_client.dart';
import 'notifications.dart';
import 'program.dart';
import 'session.dart';

/// What [Push] needs from Firebase, so tests can stand in for it.
abstract interface class PushSource {
  /// Asks the guest to allow notifications (the phone asks only once).
  Future<bool> requestPermission();
  Future<String?> getToken();
  Future<void> deleteToken();
  Stream<String> get onTokenRefresh;
}

/// Push notifications from the conference server through Firebase.
///
/// The phone is registered (`/api/device-tokens`) after sign-in and removed
/// at sign-out, so a guest's updates never reach a phone they signed out of.
/// The server writes the text in the language the phone registered with.
class Push {
  Push._();

  static const _installationKey = 'push_installation_id';
  static const _signOutTimeout = Duration(seconds: 5);

  static PushSource? _source;
  static StreamSubscription<String>? _refreshes;
  static bool _active = false;
  static String? _token;
  static Future<void> _registering = Future.value();

  /// The support request of a tapped notification, until a screen opens it. It
  /// waits through sign-in when the tap started the app.
  static final openedRequest = ValueNotifier<int?>(null);

  /// The same for a notification about the trip, the hotel or the seat.
  static final openedTopic = ValueNotifier<NoticeTopic?>(null);

  /// The same for a notification about an event of the program.
  static final openedEvent = ValueNotifier<ProgramRef?>(null);

  static final _received = StreamController<String>.broadcast();

  /// The text of each notification that arrives while the app is open; the
  /// phone itself shows the others.
  static Stream<String> get received => _received.stream;

  /// Connects to Firebase at app start. Without it the app works as before,
  /// only with no notifications.
  static Future<void> init() async {
    try {
      await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;
      use(_FirebaseSource(messaging));
      FirebaseMessaging.onMessage.listen((m) {
        final text = m.notification?.body ?? m.notification?.title;
        if (text != null) _received.add(text);
      });
      FirebaseMessaging.onMessageOpenedApp.listen((m) => opened(m.data));
      // Not awaited: it must not hold back the first screen.
      unawaited(
        messaging
            .getInitialMessage()
            .then((m) {
              if (m != null) opened(m.data);
            })
            .catchError(_log),
      );
    } catch (e) {
      _log(e);
    }
  }

  @visibleForTesting
  static void use(PushSource? source) {
    _source = source;
    _refreshes?.cancel();
    _refreshes = source?.onTokenRefresh.listen(_register);
    AppLocale.notifier.removeListener(_languageChanged);
    Session.ended.removeListener(_sessionEnded);
    _active = false;
    _token = null;
    if (source == null) return;
    AppLocale.notifier.addListener(_languageChanged);
    Session.ended.addListener(_sessionEnded);
  }

  /// A notification was tapped. The server sends its data as strings.
  @visibleForTesting
  static void opened(Map<String, dynamic> data) {
    final id = int.tryParse('${data['supportRequestId']}');
    if (id != null) {
      openedRequest.value = id;
      return;
    }
    final event = ProgramRef.of('${data['entityName']}', data['entityId']);
    if (event != null) {
      openedEvent.value = event;
      return;
    }
    final topic = NoticeTopic.of('${data['type']}', '${data['entityName']}');
    if (topic != null) openedTopic.value = topic;
  }

  /// After sign-in: asks for permission, then registers this phone.
  static Future<void> start() async {
    final source = _source;
    if (source == null || !Session.isSignedIn) return;
    try {
      if (!await source.requestPermission() || !Session.isSignedIn) return;
      _active = true;
      final token = await source.getToken();
      if (token != null) await _register(token);
    } catch (e) {
      // On iPhone the token may not be ready yet: onTokenRefresh brings it.
      _log(e);
    }
  }

  /// Before sign-out, while the access token still works: removes this phone.
  static Future<void> stop() async {
    _active = false;
    await _registering;
    final token = _token;
    _token = null;
    if (token == null) return;
    try {
      await ApiClient.delete('/api/device-tokens', {
        'token': token,
        'platform': _platform,
      }).timeout(_signOutTimeout);
    } catch (e) {
      _log(e);
      await _dropToken();
    }
  }

  /// The server no longer accepts this guest, so the phone cannot be removed
  /// there: the token itself is dropped, and nothing more arrives on it.
  static void _sessionEnded() {
    _active = false;
    _token = null;
    unawaited(_dropToken());
  }

  static Future<void> _dropToken() async {
    try {
      await _source?.deleteToken().timeout(_signOutTimeout);
    } catch (e) {
      _log(e);
    }
  }

  static void _languageChanged() {
    final token = _token;
    if (token != null) _register(token);
  }

  /// One at a time, so the last token and language are the ones that stay.
  static Future<void> _register(String token) =>
      _registering = _registering.then((_) => _send(token));

  static Future<void> _send(String token) async {
    if (!_active || !Session.isSignedIn) return;
    // Kept even if the call fails, as the server may have saved it.
    _token = token;
    try {
      await ApiClient.post('/api/device-tokens', {
        'token': token,
        'platform': _platform,
        'installationId': await _installationId(),
        'language': AppLocale.notifier.value.languageCode,
      });
    } catch (e) {
      _log(e);
    }
  }

  static String get _platform => Platform.isIOS ? 'iOS' : 'Android';

  /// A random id for this install: the server uses it to retire the phone's
  /// old token when Firebase issues a new one.
  static Future<String> _installationId() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_installationKey);
    if (saved != null) return saved;
    final random = Random.secure();
    final id = [
      for (var i = 0; i < 16; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    await prefs.setString(_installationKey, id);
    return id;
  }

  static void _log(Object e) {
    if (kDebugMode) debugPrint('Push: $e');
  }
}

class _FirebaseSource implements PushSource {
  _FirebaseSource(this._messaging);

  final FirebaseMessaging _messaging;

  @override
  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<String?> getToken() => _messaging.getToken();

  @override
  Future<void> deleteToken() => _messaging.deleteToken();

  @override
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;
}
