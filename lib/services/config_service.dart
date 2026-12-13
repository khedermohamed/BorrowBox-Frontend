import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ConfigService {
  static String get apiBaseUrl {
    // Use production API by default for all platforms
    return dotenv.get('API_BASE_URL', fallback: 'https://borrowbox-api.runasp.net');
  }

  static String get debugInfo {
    String platform;
    if (kIsWeb) {
      platform = 'Web (Chrome/Browser)';
    } else if (Platform.isAndroid) {
      platform = 'Android';
    } else if (Platform.isIOS) {
      platform = 'iOS';
    } else {
      platform = Platform.operatingSystem;
    }
    
    return 'Platform: $platform\nAPI URL: $apiBaseUrl';
  }
}
