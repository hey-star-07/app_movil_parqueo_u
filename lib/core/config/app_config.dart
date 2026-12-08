import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  static const String appName = 'Parqueo UMSA';

  /// URL base del backend según plataforma:
  /// - Web:      http://localhost:3000/api
  /// - Android emulador: http://10.0.2.2:3000/api
  /// - iOS simulator:    http://localhost:3000/api
  /// - Dispositivo físico: http://TU_IP_LOCAL:3000/api
  static String get apiBaseUrl {
    if (kIsWeb) return 'http://localhost:3000/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  static const int connectTimeout = 15000;
  static const int receiveTimeout = 20000;
  static const String apiVersion = 'v1';
  static const String tokenKey = 'auth_token';
  static const String userKey = 'auth_user';
}