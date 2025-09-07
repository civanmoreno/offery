import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static String baseUrl = '';
  static void init() {
    try {
      baseUrl = dotenv.env['BASE_URL'] ?? '';
    } catch (_) {
      baseUrl = '';
    }
  }

  static const Map<String, String> endpoints = {
    'login': 'api/login',
    'logout': 'api/logout',
    'register': 'api/register',
    'reset-password': 'api/reset-password',
  };
}
