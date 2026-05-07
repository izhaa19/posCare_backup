import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../ApiConfig.dart';

class RetrofitClient {
  static RetrofitClient? _instance;
  late final Dio dio;

  RetrofitClient._internal() {
    dio = Dio(BaseOptions(
      baseUrl: ApiConfig.BASE_URL,
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 60),
      headers: {'Accept': 'application/json'},
      validateStatus: (status) => true,
    ));

    // Interceptor: otomatis tambahkan Bearer token dari session
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token');
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ));
  }

  static RetrofitClient getInstance() {
    _instance ??= RetrofitClient._internal();
    return _instance!;
  }

  // Reset instance saat logout agar token lama tidak terpakai
  static void reset() {
    _instance = null;
  }
}
