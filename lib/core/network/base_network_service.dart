import 'package:dio/dio.dart';

class BaseNetworkService {
  final Dio dio;

  BaseNetworkService({Dio? dio})
    : dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: Duration(milliseconds: 10000),
              receiveTimeout: Duration(milliseconds: 10000),
            ),
          ) {
    this.dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true),
    );
    this.dio.interceptors.add(
      InterceptorsWrapper(
        onError: (e, handler) {
          // Centralized error handling placeholder
          handler.next(e);
        },
      ),
    );
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return dio.get(path, queryParameters: queryParameters, options: options);
  }

  Future<Response> post(String path, {dynamic data, Options? options}) {
    return dio.post(path, data: data, options: options);
  }

  // Add convenience methods for Revisee / IBB API wrappers here
}
