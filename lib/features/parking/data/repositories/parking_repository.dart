import '../../domain/entities/parking_lot.dart';
import '../datasources/ibb_service.dart';

class ParkingRepository {
  final IbbService ibbService;

  ParkingRepository(this.ibbService);

  /// İBB API'sinden tüm otoparkları getirir
  Future<List<ParkingLot>> getAllParkings() async {
    try {
      final raw = await ibbService.fetchAllParkings();
      return raw
          .map<ParkingLot>(
            (e) => ParkingLot.fromMap(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
    } catch (e) {
      // Hata durumunda boş liste döndür
      return [];
    }
  }

  /// Belirli bir otoparkın detaylarını getirir
  Future<ParkingLot?> getDetail(int parkID) async {
    try {
      final raw = await ibbService.fetchParkingDetail(parkID);
      if (raw.isEmpty) return null;
      return ParkingLot.fromMap(raw);
    } catch (e) {
      return null;
    }
  }
}
