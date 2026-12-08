import 'package:dio/dio.dart';

import '../constants/storage_keys.dart';
import '../storage/secure_storage.dart';

class ApiInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await SecureStorage.instance.read(StorageKeys.token);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Aquí podrías emitir un evento global de logout
      // Por ahora solo dejamos pasar el error
    }
    handler.next(err);
  }
}