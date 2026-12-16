import 'package:flutter/foundation.dart';

class ApiConfig {
  // IP laptop saat terhubung ke Wi-Fi / Hotspot untuk testing di HP fisik
  static const String _lanIp = '172.16.69.133';
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  // Otomatis memilih host:
  // - Jika dibangun lewat CI/CD (--dart-define=API_BASE_URL=...), pakai URL tersebut
  // - Jika build release APK tanpa --dart-define, gunakan domain produksi
  // - Jika dijalankan di browser (Chrome / Flutter Web), gunakan 127.0.0.1
  // - Jika debug di HP fisik Android / Emulator, gunakan IP LAN
  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    if (kReleaseMode) {
      return 'http://luanginn.my.id/api';
    }
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api';
    }
    return 'http://$_lanIp:8000/api';
  }

  static String get register => '$baseUrl/mobile/register';
  static String get login => '$baseUrl/mobile/login';
  static String get googleLogin => '$baseUrl/mobile/google-login';
  static String get captcha => '$baseUrl/mobile/captcha';
  static String get verifyCaptcha => '$baseUrl/mobile/verify-captcha';
  static String get me => '$baseUrl/mobile/me';
  static String get logout => '$baseUrl/mobile/logout';
  static String get skillProfile => '$baseUrl/mobile/skill-profile';
  static String get completeRegistration => '$baseUrl/mobile/complete-registration';
  static String get laporan => '$baseUrl/mobile/laporan';
  static String get ktp => '$baseUrl/mobile/ktp';
  static String pekerjaanDetail(int id) => '$baseUrl/mobile/pekerjaan/$id';
  static String lamarPekerjaan(int id) => '$baseUrl/mobile/pekerjaan/$id/lamar';
}
