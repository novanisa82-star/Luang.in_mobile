import 'package:flutter_dotenv/flutter_dotenv.dart';

class GroqConfig {
  static const String _envGroqKey = String.fromEnvironment('GROQ_API_KEY');

  /// Mendapatkan API Key dari file `.env` (lokal) atau `--dart-define` (CI/CD release)
  static String getApiKey() {
    try {
      final envKey = dotenv.env['GROQ_API_KEY'];
      if (envKey != null && envKey.trim().isNotEmpty) {
        return envKey.trim();
      }
    } catch (_) {
      // Abaikan jika dotenv belum terisi
    }
    if (_envGroqKey.trim().isNotEmpty) {
      return _envGroqKey.trim();
    }
    return '';
  }

  /// Model utama yang aktif dan didukung di akun Groq saat ini
  static const String textModel = 'llama-3.3-70b-versatile';

  /// Model cadangan cepat jika diperlukan
  static const String fallbackTextModel = 'llama-3.1-8b-instant';

  /// Endpoint Groq Chat Completions (OpenAI Compatible)
  static const String apiUrl = 'https://api.groq.com/openai/v1/chat/completions';
}
