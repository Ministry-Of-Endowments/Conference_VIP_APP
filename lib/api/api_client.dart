import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show ValueNotifier, listEquals;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../app/locale.dart';
import 'api_config.dart';
import 'saved_session.dart';
import 'session.dart';

/// A failed call, with a message that can be shown to the guest.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.codes = const []});

  final String message;
  final int? statusCode;

  /// Fixed codes the server puts in `errors` beside its Arabic reason, for
  /// example `OpenRequestExists`, so the app can say it in either language.
  final List<String> codes;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Calls to the conference API (see FRONTEND_GUESTS_AND_FLEET_INTEGRATION.md).
///
/// Every response uses the envelope {status, message, data, errors}; the
/// exception middleware may send the same keys in PascalCase, so both are read.
class ApiClient {
  ApiClient._();

  static final _http = http.Client();
  static const _timeout = Duration(seconds: 15);

  /// A file takes longer than a JSON call on a phone network.
  static const _uploadTimeout = Duration(seconds: 90);

  /// A server path, or a full link on the same server. A link to another
  /// host is refused, so the guest's token never leaves this server.
  static Uri _uri(String path) {
    final base = Uri.parse(ApiConfig.baseUrl);
    if (!path.startsWith('http://') && !path.startsWith('https://')) {
      return Uri.parse('${ApiConfig.baseUrl}$path');
    }
    final uri = Uri.parse(path);
    if (uri.origin != base.origin) {
      throw ApiException('', statusCode: 0);
    }
    return uri;
  }

  /// `POST /api/auth/login`, then `GET /api/auth/me` and the guest's own
  /// profile (`/api/vip-guests/me` or `/api/guests/me`). Fills [Session] only
  /// when all three succeed and the account is a VIP, a regular guest or a
  /// guest's companion (`/api/companions/me`).
  static Future<void> signIn(String login, String password) async {
    final tokens = await _send(
      'POST',
      '/api/auth/login',
      body: {'email': login, 'password': password},
    );
    Session.accessToken = tokens['accessToken'] as String?;
    Session.refreshToken = tokens['refreshToken'] as String?;
    await _loadGuest();
  }

  /// Signs in again with a [refreshToken] kept from an earlier sign-in.
  static Future<void> resume(String refreshToken) async {
    Session.refreshToken = refreshToken;
    try {
      await _refresh();
    } catch (_) {
      Session.clear();
      rethrow;
    }
    await _loadGuest();
  }

  static Future<void> _loadGuest() async {
    try {
      final me = await get('/api/auth/me');
      final roles = ((me['roles'] as List?) ?? const []).cast<String>();
      final String profilePath;
      if (roles.contains(Session.vipRole)) {
        profilePath = '/api/vip-guests/me';
      } else if (roles.contains(Session.guestRole)) {
        profilePath = '/api/guests/me';
      } else if (roles.contains(Session.companionRole)) {
        profilePath = _companionPath;
      } else {
        throw ApiException(
          tr(
            'هذا التطبيق مخصص لضيوف المؤتمر ومرافقيهم.',
            'This app is for conference guests and their companions only.',
          ),
        );
      }
      Session.roles = roles;
      // The server sends this id as text.
      Session.userId = int.tryParse('${me['id'] ?? me['userId']}');
      final json = _account(await get(profilePath));
      Session.profile = GuestProfile.fromJson(json);
      Session.profileJson = jsonEncode(json);
    } catch (_) {
      Session.clear();
      rethrow;
    }
    unawaited(SavedSession.sync());
    unawaited(_loadPhoto());
    unawaited(_loadDriverPhoto());
  }

  static const _companionPath = '/api/companions/me';

  /// A guest's profile as it is; of a companion's, only what tells who is
  /// signed in, so the passport and the visa are never kept on the phone.
  /// The id stays out, as it is not a guest's.
  static Map<String, dynamic> _account(Map<String, dynamic> json) {
    if (!Session.isCompanion) return json;
    final person = json['companion'];
    final Map<String, dynamic> p = person is Map<String, dynamic>
        ? person
        : const {};
    return {
      for (final k in const ['fullName', 'email', 'phoneNumber']) k: p[k],
      // Which account the fingerprint belongs to.
      'userName': p['email'] ?? 'companion-${p['id']}',
    };
  }

  /// After [SavedSession.restore]: the app is already open with what was
  /// kept, and this brings what changed since. Offline, that still shows; if
  /// the server has ended the session, [Session.ended] moves.
  static Future<void> catchUp() async {
    try {
      final me = await get('/api/auth/me');
      final roles = ((me['roles'] as List?) ?? const []).cast<String>();
      if (!Session.isSignedIn) return;
      // A guest may have become a VIP, or the other way round.
      if (!Session.isCompanion &&
          roles.contains(Session.vipRole) != Session.isVip &&
          (roles.contains(Session.vipRole) ||
              roles.contains(Session.guestRole))) {
        Session.roles = roles;
        Session.changes.value++;
        unawaited(SavedSession.sync());
      }
      await reloadProfile();
    } catch (_) {
      // Offline, or the session ended (handled at the app root).
    }
  }

  /// Loads the assigned driver's photo into [Session.driverPhoto], when the
  /// guest details carry one. A missing or failed photo leaves the initial.
  static Future<void> _loadDriverPhoto() async {
    final p = Session.profile;
    final url = p?.assignedCar?.driverPhotoUrl;
    if (url == null) return;
    try {
      final bytes = await getBytes(url);
      if (Session.profile == p && bytes.isNotEmpty) {
        _show(Session.driverPhoto, bytes);
      }
    } catch (_) {
      // Keep the initial.
    }
  }

  /// Loads the signed-in guest's profile again, so a car or driver the
  /// operations room changed shows without signing in again. Returns
  /// whether anything changed; then [Session.changes] moves.
  ///
  /// If the server has ended the session (account disabled, guest
  /// apologised), the refresh fails and [Session.ended] moves instead.
  ///
  /// The photos load again even when the profile is the same: staff can
  /// replace a file without changing its id or link.
  static Future<bool> reloadProfile() async {
    if (!Session.isSignedIn) return false;
    final json = _account(
      await get(
        Session.isCompanion
            ? _companionPath
            : Session.isVip
            ? '/api/vip-guests/me'
            : '/api/guests/me',
      ),
    );
    final raw = jsonEncode(json);
    if (!Session.isSignedIn) return false;
    final changed = raw != Session.profileJson;
    if (changed) {
      Session.profile = GuestProfile.fromJson(json);
      Session.profileJson = raw;
      Session.driverPhoto.value = null;
    }
    unawaited(_loadPhoto());
    unawaited(_loadDriverPhoto());
    Session.reloads.value++;
    if (!changed) return false;
    Session.changes.value++;
    unawaited(SavedSession.sync());
    return true;
  }

  /// Loads the VIP protocol photo, or else the account photo, into
  /// [Session.photo]. A failed load keeps what is shown; a guest with no
  /// photo any more goes back to the initial.
  static Future<void> _loadPhoto() async {
    final p = Session.profile;
    if (p == null) return;
    if (p.photoDownloadUrl == null && p.userPhotoDownloadUrl == null) {
      Session.photo.value = null;
      return;
    }
    for (final url in [p.photoDownloadUrl, p.userPhotoDownloadUrl]) {
      if (url == null) continue;
      try {
        final bytes = await getBytes(url);
        if (Session.profile == p && bytes.isNotEmpty) {
          _show(Session.photo, bytes);
          return;
        }
      } catch (_) {
        // Try the next photo, or keep the initial.
      }
    }
  }

  /// The same photo loaded again leaves the screen as it is.
  static void _show(ValueNotifier<Uint8List?> photo, Uint8List bytes) {
    if (!listEquals(photo.value, bytes)) photo.value = bytes;
  }

  /// `POST /api/auth/logout`: revokes the refresh token and the current
  /// access token on the server. Errors are ignored: sign-out goes on.
  static Future<void> logout() async {
    final token = Session.refreshToken;
    if (token == null) return;
    try {
      await _send(
        'POST',
        '/api/auth/logout',
        body: {'refreshToken': token},
        auth: true,
      );
    } catch (_) {
      // Offline or already expired: nothing to revoke from here.
    }
  }

  /// Authorized GET of a file (photo bytes, not the JSON envelope).
  /// On 401 it refreshes the access token once and retries.
  static Future<Uint8List> getBytes(String path) async {
    Future<http.Response> fetch() => _http
        .get(
          _uri(path),
          headers: {
            if (Session.accessToken != null)
              'Authorization': 'Bearer ${Session.accessToken}',
          },
        )
        .timeout(_timeout);
    final used = Session.accessToken;
    var res = await fetch();
    if (res.statusCode == 401 && Session.refreshToken != null) {
      if (used == Session.accessToken) await _refreshOrEnd();
      res = await fetch();
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException('', statusCode: res.statusCode);
    }
    return res.bodyBytes;
  }

  /// Authorized GET. On 401 it refreshes the access token once and retries.
  static Future<Map<String, dynamic>> get(String path) =>
      _authorized('GET', path);

  /// Authorized GET of a list: `data` is an array, not an object.
  static Future<List<Map<String, dynamic>>> getList(String path) async {
    final data = await _retrying(() => _sendAny('GET', path, auth: true));
    return data is List
        ? data.whereType<Map<String, dynamic>>().toList()
        : const [];
  }

  /// Authorized POST. On 401 it refreshes the access token once and retries.
  ///
  /// With an [idempotencyKey] the server answers a repeat of the same call
  /// with the first result, so a retry never creates a second record.
  static Future<Map<String, dynamic>> post(
    String path, [
    Map<String, dynamic> body = const {},
    String? idempotencyKey,
  ]) => _authorized('POST', path, body, idempotencyKey);

  /// Authorized upload of one file, in the form field `file`.
  static Future<Map<String, dynamic>> upload(
    String path, {
    required Uint8List bytes,
    required String fileName,
    required String contentType,
    Map<String, String> fields = const {},
    String? idempotencyKey,
  }) => _retrying(() async {
    // A request can be sent only once, so a retry builds it again.
    final request = http.MultipartRequest('POST', _uri(path))
      ..headers.addAll({
        'Accept': 'application/json',
        if (Session.accessToken != null)
          'Authorization': 'Bearer ${Session.accessToken}',
        'Idempotency-Key': ?idempotencyKey,
      })
      ..fields.addAll(fields)
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: fileName,
          contentType: MediaType.parse(contentType),
        ),
      );
    final res = await _reach(
      () async => http.Response.fromStream(await _http.send(request)),
      _uploadTimeout,
    );
    return _object(_read(res));
  });

  /// Authorized DELETE. On 401 it refreshes the access token once and retries.
  static Future<Map<String, dynamic>> delete(
    String path, [
    Map<String, dynamic> body = const {},
  ]) => _authorized('DELETE', path, body);

  static Future<Map<String, dynamic>> _authorized(
    String method,
    String path, [
    Map<String, dynamic>? body,
    String? idempotencyKey,
  ]) => _retrying(
    () => _send(
      method,
      path,
      body: body,
      auth: true,
      idempotencyKey: idempotencyKey,
    ),
  );

  /// Runs [call]; on 401 refreshes the access token once and runs it again.
  static Future<T> _retrying<T>(Future<T> Function() call) async {
    final used = Session.accessToken;
    try {
      return await call();
    } on ApiException catch (e) {
      if (e.statusCode != 401 || Session.refreshToken == null) rethrow;
      // Another call may have renewed it meanwhile.
      if (used == Session.accessToken) await _refreshOrEnd();
      return call();
    }
  }

  /// Refreshes the access token for a signed-in guest. When the server
  /// refuses (the account was disabled, the guest apologised, the password
  /// was reset), the session is over: it is cleared and [Session.ended]
  /// moves, so the app returns to the sign-in screen.
  static Future<void> _refreshOrEnd() async {
    final token = Session.refreshToken;
    try {
      await _refresh();
    } on ApiException catch (e) {
      if (e.statusCode == 401 &&
          Session.isSignedIn &&
          Session.refreshToken == token) {
        Session.clear();
        unawaited(SavedSession.sync());
        Session.ended.value++;
        throw ApiException(
          tr(
            'انتهت جلستكم. سجّلوا الدخول مرة أخرى.',
            'Your session has ended. Please sign in again.',
          ),
          statusCode: 401,
        );
      }
      rethrow;
    }
  }

  /// `POST /api/auth/refresh`: a new access token; the refresh token stays.
  ///
  /// Calls that find the access token expired together, as when the app opens
  /// after a while, share one refresh.
  static Future<void> _refresh() {
    final token = Session.refreshToken;
    if (_refreshing case (final t, final running) when t == token) {
      return running;
    }
    late final Future<void> running;
    running = _renew(token).whenComplete(() {
      if (identical(_refreshing?.$2, running)) _refreshing = null;
    });
    _refreshing = (token, running);
    return running;
  }

  static (String?, Future<void>)? _refreshing;

  static Future<void> _renew(String? token) async {
    final data = await _send(
      'POST',
      '/api/auth/refresh',
      body: {'refreshToken': token},
    );
    // The guest signed out meanwhile: the answer is nobody's.
    if (Session.refreshToken != token) throw ApiException('', statusCode: 0);
    Session.accessToken = data['accessToken'] as String?;
    Session.refreshToken =
        data['refreshToken'] as String? ?? Session.refreshToken;
    // Before the profile is loaded there is nobody to keep yet.
    if (Session.isSignedIn) unawaited(SavedSession.sync());
  }

  static Map<String, dynamic> _object(Object? data) =>
      data is Map<String, dynamic> ? data : const {};

  static Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
    String? idempotencyKey,
  }) async => _object(
    await _sendAny(
      method,
      path,
      body: body,
      auth: auth,
      idempotencyKey: idempotencyKey,
    ),
  );

  /// Sends a call and returns the envelope's `data`, an object or a list.
  static Future<Object?> _sendAny(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
    String? idempotencyKey,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (auth && Session.accessToken != null)
        'Authorization': 'Bearer ${Session.accessToken}',
      'Idempotency-Key': ?idempotencyKey,
    };
    final res = await _reach(
      () => switch (method) {
        'POST' => _http.post(
          _uri(path),
          headers: headers,
          body: jsonEncode(body),
        ),
        'DELETE' => _http.delete(
          _uri(path),
          headers: headers,
          body: jsonEncode(body),
        ),
        _ => _http.get(_uri(path), headers: headers),
      },
      _timeout,
    );
    return _read(res);
  }

  /// Runs [call], saying a network failure in the guest's language.
  static Future<http.Response> _reach(
    Future<http.Response> Function() call,
    Duration timeout,
  ) async {
    try {
      return await call().timeout(timeout);
    } on TimeoutException {
      throw ApiException(
        tr(
          'انتهت مهلة الاتصال بالخادم. حاولوا مرة أخرى.',
          'The server took too long to answer. Please try again.',
        ),
      );
    } on SocketException {
      throw ApiException(
        tr(
          'تعذّر الاتصال بالخادم. تأكدوا من الاتصال بالشبكة.',
          'Could not reach the server. Check your connection.',
        ),
      );
    } on http.ClientException {
      throw ApiException(
        tr(
          'تعذّر الاتصال بالخادم. تأكدوا من الاتصال بالشبكة.',
          'Could not reach the server. Check your connection.',
        ),
      );
    }
  }

  /// The envelope's `data`, or an [ApiException] with the server's reason.
  static Object? _read(http.Response res) {
    Map<String, dynamic> json = const {};
    if (res.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(utf8.decode(res.bodyBytes));
        if (decoded is Map<String, dynamic>) json = decoded;
      } on FormatException {
        // Not JSON (for example a proxy error page): fall through.
      }
    }
    final status = (json['status'] ?? json['Status'])?.toString();
    // A business error puts its reason in `errors` and a general line in
    // `message` ("فشل إنشاء طلب السيارة."): the reason says more. `errors`
    // may also hold fixed codes such as `OpenRequestExists`; they are kept
    // apart and never shown as they are.
    final errors = json['errors'] ?? json['Errors'];
    final entries = errors is List
        ? errors
              .map((e) => e?.toString().trim() ?? '')
              .where((e) => e.isNotEmpty)
        : const <String>[];
    // One may also come before its reason («ReturnTimeExceeded: طلب النقل: …»)
    // or by itself in `code`.
    final code = (json['code'] ?? json['Code'])?.toString() ?? '';
    final codes = {
      if (_isErrorCode(code)) code,
      for (final e in entries)
        if (_isErrorCode(e)) e else ?_leadingCode.firstMatch(e)?.group(1),
    }.toList();
    final reason = entries
        .where((e) => !_isErrorCode(e))
        .firstOrNull
        ?.replaceFirst(_leadingCode, '');
    final message = reason ?? (json['message'] ?? json['Message'])?.toString();

    if (res.statusCode >= 200 && res.statusCode < 300 && status != 'error') {
      return json['data'] ?? json['Data'];
    }
    throw ApiException(
      switch (res.statusCode) {
        429 => tr(
          'محاولات دخول كثيرة. انتظروا دقيقة ثم حاولوا مرة أخرى.',
          'Too many sign-in attempts. Wait a minute and try again.',
        ),
        503 => tr(
          'الخدمة غير متاحة الآن. حاولوا بعد قليل.',
          'The service is unavailable. Please try again shortly.',
        ),
        >= 500 => tr(
          'حدث خطأ في الخادم. حاولوا بعد قليل.',
          'Something went wrong on the server. Please try again shortly.',
        ),
        // The server writes its messages in Arabic, so they are shown only in Arabic.
        _ when AppLocale.isAr && message != null && message.isNotEmpty =>
          message,
        401 => tr(
          'بيانات الدخول أو كلمة المرور غير صحيحة.',
          'The username or password is incorrect.',
        ),
        _ => tr('تعذّر إتمام الطلب.', 'The request could not be completed.'),
      },
      statusCode: res.statusCode,
      codes: codes,
    );
  }

  /// Two capitals at least, so a plain word before a colon stays.
  static final _leadingCode = RegExp(
    r'^([A-Z][a-z0-9]+(?:[A-Z][a-z0-9]+)+|[A-Z]+(?:_[A-Z]+)+):\s*',
  );

  /// A code is one word in Latin letters, like `StartAtInPast` or
  /// `SUPPORT_REQUEST_COMMENT_CLOSED`; a reason is a sentence.
  static bool _isErrorCode(String s) =>
      RegExp(r'^[A-Z][A-Za-z0-9_]+$').hasMatch(s);
}
