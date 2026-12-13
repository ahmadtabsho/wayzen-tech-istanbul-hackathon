import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayzen/core/providers.dart';
import 'data/auth_service.dart';

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(ref.read(networkServiceProvider)),
);
