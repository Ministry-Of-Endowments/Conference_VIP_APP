import 'package:shared_preferences/shared_preferences.dart';

/// Where the conference API lives.
///
/// Every build uses the test server unless another address is set at build
/// time:
///   flutter build apk --dart-define=API_BASE_URL=http://41.128.145.3:8080
/// It can also be changed on the device by long-pressing the council logo on
/// the sign-in screen; an empty value goes back to this default.
class ApiConfig {
  ApiConfig._();

  static const defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://41.128.145.3:8081',
  );
  static const _key = 'api_base_url';

  static String baseUrl = defaultBaseUrl;

  static Future<void> load() async {
    final saved = (await SharedPreferences.getInstance()).getString(_key);
    if (saved != null && saved.isNotEmpty) baseUrl = saved;
  }

  /// Saves [url] after trimming a trailing slash. Returns false if it is not
  /// an http(s) address. An empty value goes back to the default.
  static Future<bool> save(String url) async {
    final prefs = await SharedPreferences.getInstance();
    var v = url.trim();
    if (v.isEmpty) {
      await prefs.remove(_key);
      baseUrl = defaultBaseUrl;
      return true;
    }
    while (v.endsWith('/')) {
      v = v.substring(0, v.length - 1);
    }
    final uri = Uri.tryParse(v);
    if (uri == null ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty) {
      return false;
    }
    baseUrl = v;
    await prefs.setString(_key, v);
    return true;
  }
}
