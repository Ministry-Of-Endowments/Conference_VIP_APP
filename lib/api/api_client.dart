import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../app/locale.dart';
import 'api_config.dart';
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
  /// when all three succeed and the account is a VIP or a regular guest.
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
      } else {
        throw ApiException(
          tr(
            'هذا التطبيق مخصص لضيوف المؤتمر.',
            'This app is for conference guests only.',
          ),
        );
      }
      Session.roles = roles;
      final json = await get(profilePath);
      Session.profile = GuestProfile.fromJson(json);
      Session.profileJson = jsonEncode(json);
    } catch (_) {
      Session.clear();
      rethrow;
    }
    unawaited(_loadPhoto());
    unawaited(_loadDriverPhoto());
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
        Session.driverPhoto.value = bytes;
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
  static Future<bool> reloadProfile() async {
    if (!Session.isSignedIn) return false;
    final json = await get(
      Session.isVip ? '/api/vip-guests/me' : '/api/guests/me',
    );
    final raw = jsonEncode(json);
    if (!Session.isSignedIn || raw == Session.profileJson) return false;
    Session.profile = GuestProfile.fromJson(json);
    Session.profileJson = raw;
    Session.driverPhoto.value = null;
    unawaited(_loadDriverPhoto());
    Session.changes.value++;
    return true;
  }

  /// Loads the VIP protocol photo, or else the account photo, into
  /// [Session.photo]. A missing or failed photo leaves the initial shown.
  static Future<void> _loadPhoto() async {
    final p = Session.profile;
    if (p == null) return;
    for (final url in [p.photoDownloadUrl, p.userPhotoDownloadUrl]) {
      if (url == null) continue;
      try {
        final bytes = await getBytes(url);
        if (Session.profile == p && bytes.isNotEmpty) {
          Session.photo.value = bytes;
          return;
        }
      } catch (_) {
        // Try the next photo, or keep the initial.
      }
    }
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
    var res = await fetch();
    if (res.statusCode == 401 && Session.refreshToken != null) {
      await _refreshOrEnd();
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

  /// Authorized POST. On 401 it refreshes the access token once and retries.
  static Future<Map<String, dynamic>> post(
    String path, [
    Map<String, dynamic> body = const {},
  ]) => _authorized('POST', path, body);

  /// Authorized DELETE. On 401 it refreshes the access token once and retries.
  static Future<Map<String, dynamic>> delete(
    String path, [
    Map<String, dynamic> body = const {},
  ]) => _authorized('DELETE', path, body);

  static Future<Map<String, dynamic>> _authorized(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    try {
      return await _send(method, path, body: body, auth: true);
    } on ApiException catch (e) {
      if (e.statusCode != 401 || Session.refreshToken == null) rethrow;
      await _refreshOrEnd();
      return _send(method, path, body: body, auth: true);
    }
  }

  /// Refreshes the access token for a signed-in guest. When the server
  /// refuses (the account was disabled, the guest apologised, the password
  /// was reset), the session is over: it is cleared and [Session.ended]
  /// moves, so the app returns to the sign-in screen.
  static Future<void> _refreshOrEnd() async {
    try {
      await _refresh();
    } on ApiException catch (e) {
      if (e.statusCode == 401 && Session.isSignedIn) {
        Session.clear();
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
  static Future<void> _refresh() async {
    final data = await _send(
      'POST',
      '/api/auth/refresh',
      body: {'refreshToken': Session.refreshToken},
    );
    Session.accessToken = data['accessToken'] as String?;
    Session.refreshToken =
        data['refreshToken'] as String? ?? Session.refreshToken;
  }

  static Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (auth && Session.accessToken != null)
        'Authorization': 'Bearer ${Session.accessToken}',
    };
    final http.Response res;
    try {
      res = await switch (method) {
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
      }.timeout(_timeout);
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
    final codes = entries.where(_isErrorCode).toList();
    final reason = entries.where((e) => !_isErrorCode(e)).firstOrNull;
    final message = reason ?? (json['message'] ?? json['Message'])?.toString();

    if (res.statusCode >= 200 && res.statusCode < 300 && status != 'error') {
      final data = json['data'] ?? json['Data'];
      return data is Map<String, dynamic> ? data : const {};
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

  /// A code is one word in Latin letters, like `StartAtInPast`; a reason is
  /// a sentence.
  static bool _isErrorCode(String s) => RegExp(r'^[A-Z][A-Za-z]+$').hasMatch(s);
}
