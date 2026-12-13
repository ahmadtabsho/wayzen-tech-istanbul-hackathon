import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayzen/core/providers.dart';
import '../data/datasources/ibb_service.dart';
import '../data/repositories/parking_repository.dart';
import '../domain/entities/parking_lot.dart';
import '../domain/ai_predictor.dart';

final ibbServiceProvider = Provider<IbbService>((ref) {
  return IbbService(ref.read(networkServiceProvider));
});

final parkingRepositoryProvider = Provider<ParkingRepository>((ref) {
  return ParkingRepository(ref.read(ibbServiceProvider));
});

/// İBB API'sinden tüm otoparkları getiren provider
final allParkingsProvider = FutureProvider<List<ParkingLot>>((ref) async {
  final repository = ref.read(parkingRepositoryProvider);
  return await repository.getAllParkings();
});

final aiPredictorProvider = Provider<AIPredictor>((ref) => AIPredictor());
