import 'package:wayzen/core/network/base_network_service.dart';

class IbbService {
  final BaseNetworkService network;
  static const String baseUrl = 'https://api.ibb.gov.tr';

  IbbService(this.network);

  /// İBB iSPARK API'sinden tüm otoparkları getirir
  Future<List<dynamic>> fetchAllParkings() async {
    try {
      final resp = await network.get('$baseUrl/ispark/Park');
      if (resp.data is List) {
        return resp.data as List<dynamic>;
      }
      return [];
    } catch (e) {
      throw Exception('İBB API hatası: $e');
    }
  }

  /// Belirli bir otoparkın detaylarını getirir
  Future<Map<String, dynamic>> fetchParkingDetail(int parkID) async {
    try {
      final resp = await network.get(
        '$baseUrl/ispark/ParkDetay',
        queryParameters: {'id': parkID},
      );
      if (resp.data is Map) {
        return Map<String, dynamic>.from(resp.data as Map);
      }
      return {};
    } catch (e) {
      throw Exception('İBB API detay hatası: $e');
    }
  }
}
