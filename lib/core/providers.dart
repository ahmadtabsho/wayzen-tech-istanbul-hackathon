import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayzen/core/network/base_network_service.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio();
  // configure global interceptors, headers, auth tokens here
  return dio;
});

final networkServiceProvider = Provider<BaseNetworkService>((ref) {
  return BaseNetworkService(dio: ref.read(dioProvider));
});
