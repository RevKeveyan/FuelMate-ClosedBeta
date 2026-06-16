import 'package:dio/dio.dart';

typedef MockHandler = Future<Response<dynamic>> Function(RequestOptions options);

Dio createMockDio(Map<String, MockHandler> handlers, {String baseUrl = 'http://test/api/v1'}) {
  final dio = Dio(BaseOptions(baseUrl: baseUrl));
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      final key = '${options.method} ${options.path}';
      final handlerFn = handlers[key];
      if (handlerFn == null) {
        handler.reject(
          DioException(
            requestOptions: options,
            response: Response(
              requestOptions: options,
              statusCode: 404,
              data: {'message': 'No mock for $key'},
            ),
          ),
        );
        return;
      }
      try {
        final response = await handlerFn(options);
        handler.resolve(response);
      } catch (e) {
        handler.reject(
          DioException(requestOptions: options, error: e),
        );
      }
    },
  ));
  return dio;
}

Response<dynamic> jsonResponse(RequestOptions options, dynamic data, {int statusCode = 200}) {
  return Response(
    requestOptions: options,
    statusCode: statusCode,
    data: data,
  );
}
