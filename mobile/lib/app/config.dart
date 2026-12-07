import 'package:shared_preferences/shared_preferences.dart';

class AppConfig {
  static const String appName = 'Smart Attendance';
  static const String appVersion = '1.0.0';

  // Constants
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const double maxGpsAccuracyMeters = 100.0;
  static const int maxPhotoBytes = 3 * 1024 * 1024; // 3 MiB

  // Key for persisted base URL
  static const String _keyBaseUrl = 'custom_base_url';

  // Default fallback hosts
  static String get defaultBaseUrl {
    // localhost:5000 works for both adb reverse tcp:5000 tcp:5000 on physical device and web
    return 'http://localhost:5000';
  }

  static String _currentBaseUrl = '';

  static String get baseUrl {
    if (_currentBaseUrl.isNotEmpty) {
      return _currentBaseUrl;
    }
    return defaultBaseUrl;
  }

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_keyBaseUrl);
    if (saved != null && saved.trim().isNotEmpty) {
      _currentBaseUrl = saved.trim();
    } else {
      _currentBaseUrl = defaultBaseUrl;
    }
  }

  static Future<void> setBaseUrl(String url) async {
    final cleanUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
    _currentBaseUrl = cleanUrl;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBaseUrl, cleanUrl);
  }

  static Future<void> resetBaseUrl() async {
    _currentBaseUrl = defaultBaseUrl;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyBaseUrl);
  }
}
