import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'api_client.dart';
import 'api_config.dart';
import 'session.dart';
import 'support_requests.dart';

/// Live updates of the guest's requests, from the SignalR hub
/// `/hubs/support-requests`.
///
/// A message only says that a request changed; the app then loads it over
/// REST, so a missed or repeated message does no harm. The hub's JSON
/// protocol is small (one JSON object per record, ended by 0x1E), so it is
/// spoken here directly over a WebSocket.
class SupportLive {
  SupportLive._();

  static const _end = '\x1e';
  static const _pingEvery = Duration(seconds: 15);

  /// Waits between tries while the server cannot be reached.
  @visibleForTesting
  static List<Duration> retryAfter = const [
    Duration(seconds: 2),
    Duration(seconds: 5),
    Duration(seconds: 15),
    Duration(seconds: 30),
  ];

  /// Counts [start] and [stop], so work left from an earlier run gives up.
  static int _run = 0;
  static WebSocket? _socket;
  static bool _ready = false;
  static final _watched = <int>[];

  /// Connects and stays connected until [stop].
  static void start() {
    stop();
    unawaited(_loop(_run));
  }

  static void stop() {
    _run++;
    _ready = false;
    _socket?.close();
    _socket = null;
  }

  /// Follows one request while its screen is open.
  static void watch(int id) {
    _watched.add(id);
    _invoke('SubscribeRequest', [id]);
  }

  static void unwatch(int id) {
    _watched.remove(id);
    if (!_watched.contains(id)) _invoke('UnsubscribeRequest', [id]);
  }

  static Future<void> _loop(int run) async {
    var failures = 0;
    var first = true;
    while (run == _run && Session.isSignedIn) {
      try {
        await _connection(run, () {
          failures = 0;
          // Whatever changed while it was away.
          if (!first) SupportService.changed();
          first = false;
        });
      } catch (e) {
        // The type only: the address in the message carries the token.
        if (kDebugMode) debugPrint('SupportLive: ${e.runtimeType}');
      }
      if (run != _run) return;
      final wait = retryAfter[failures.clamp(0, retryAfter.length - 1)];
      failures++;
      await Future<void>.delayed(wait);
      if (run != _run) return;
      // The access token may have expired: any call renews it, and ends the
      // session here if the server has ended it.
      try {
        await ApiClient.reloadProfile();
      } catch (_) {
        // Still offline: try again.
      }
    }
  }

  /// One connection, from opening it until it closes.
  static Future<void> _connection(int run, VoidCallback onReady) async {
    final base = Uri.parse(ApiConfig.baseUrl);
    final socket = await WebSocket.connect(
      base
          .replace(
            scheme: base.scheme == 'https' ? 'wss' : 'ws',
            path: '${base.path}/hubs/support-requests',
            queryParameters: {'access_token': Session.accessToken},
          )
          .toString(),
    ).timeout(const Duration(seconds: 15));
    if (run != _run) {
      await socket.close();
      return;
    }
    _socket = socket..pingInterval = const Duration(seconds: 20);
    socket.add('{"protocol":"json","version":1}$_end');
    final ping = Timer.periodic(
      _pingEvery,
      (_) => socket.add('{"type":6}$_end'),
    );
    try {
      await for (final data in socket) {
        if (run != _run) return;
        for (final record in '$data'.split(_end)) {
          if (record.isEmpty) continue;
          final message = jsonDecode(record);
          if (message is! Map<String, dynamic>) continue;
          if (!_ready) {
            // The first record answers the handshake: {} or an error.
            if (message['error'] != null) return;
            _ready = true;
            _invoke('SubscribeMyLists');
            for (final id in _watched.toSet()) {
              _invoke('SubscribeRequest', [id]);
            }
            onReady();
          } else if (message['type'] == 7) {
            return;
          } else if (message['type'] == 1) {
            _received(message);
          }
        }
      }
    } finally {
      ping.cancel();
      if (run == _run) {
        _ready = false;
        _socket = null;
      }
      unawaited(socket.close());
    }
  }

  static void _received(Map<String, dynamic> message) {
    switch (message['target']) {
      case 'supportRequestEvent' || 'supportRequestListChanged':
        SupportService.changed();
      case 'forceDisconnect':
        // The guest was excused or removed: the next call ends the session.
        ApiClient.reloadProfile().catchError((_) => false);
    }
  }

  /// No answer is asked for: a refused subscription changes nothing here.
  static void _invoke(String target, [List<Object> arguments = const []]) {
    if (!_ready) return;
    _socket?.add(
      '${jsonEncode({'type': 1, 'target': target, 'arguments': arguments})}$_end',
    );
  }
}
