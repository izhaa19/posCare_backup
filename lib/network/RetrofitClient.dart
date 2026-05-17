import 'package:dio/dio.dart';
import 'dart:convert';
import '../ApiConfig.dart';
import '../utils/SessionManager.dart';

class RetrofitClient {
  static RetrofitClient? _instance;
  late final Dio dio;

  RetrofitClient._internal() {
    dio = Dio(BaseOptions(
      baseUrl: ApiConfig.BASE_URL,
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 60),
      contentType: Headers.formUrlEncodedContentType,
      headers: {
        'Accept': 'application/json',
      },
      validateStatus: (status) => true,
    ));

    // Interceptor: attach Sanctum token ke setiap request
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = SessionManager.getInstance().getToken();
        if (token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        // Bersihkan karakter sampah sebelum JSON
        // Sama seperti Gson lenient mode di Android native
        try {
          if (response.data is String) {
            String raw = response.data as String;
            int start = -1;
            for (int i = 0; i < raw.length; i++) {
              if (raw[i] == '{' || raw[i] == '[') {
                start = i;
                break;
              }
            }
            if (start > 0) raw = raw.substring(start);
            response.data = jsonDecode(raw);
          }
        } catch (_) {}
        handler.next(response);
      },
    ));
  }

  static RetrofitClient getInstance() {
    _instance ??= RetrofitClient._internal();
    return _instance!;
  }

  /// Reset instance agar interceptor token langsung aktif setelah login
  static void reset() {
    _instance = null;
  }
}
