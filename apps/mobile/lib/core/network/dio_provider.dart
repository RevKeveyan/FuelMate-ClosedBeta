import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/api_config.dart';
import '../storage/token_storage.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Content-Type': 'application/json'},
  ));

  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      final token = await ref.read(tokenStorageProvider).getAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      handler.next(options);
    },
    onError: (error, handler) async {
      if (error.response?.statusCode == 401) {
        final storage = ref.read(tokenStorageProvider);
        final refresh = await storage.getRefreshToken();
        if (refresh != null) {
          try {
            final response = await Dio().post(
              '${ApiConfig.baseUrl}/auth/refresh',
              data: {'refreshToken': refresh},
            );
            final newAccess = response.data['accessToken'] as String;
            final newRefresh = response.data['refreshToken'] as String;
            await storage.saveTokens(newAccess, newRefresh);
            error.requestOptions.headers['Authorization'] = 'Bearer $newAccess';
            final retry = await dio.fetch(error.requestOptions);
            return handler.resolve(retry);
          } catch (_) {
            await storage.clear();
          }
        }
      }
      handler.next(error);
    },
  ));

  return dio;
});
