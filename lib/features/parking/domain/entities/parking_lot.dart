class ParkingLot {
  final int parkID;
  final String parkName;
  final double lat;
  final double lng;
  final int capacity;
  final int emptyCapacity;
  final String workHours;
  final String parkType;
  final int freeTime;
  final String district;
  final int isOpen;

  ParkingLot({
    required this.parkID,
    required this.parkName,
    required this.lat,
    required this.lng,
    required this.capacity,
    required this.emptyCapacity,
    required this.workHours,
    required this.parkType,
    required this.freeTime,
    required this.district,
    required this.isOpen,
  });

  // İBB API formatından oluşturma
  factory ParkingLot.fromMap(Map<String, dynamic> m) {
    return ParkingLot(
      parkID: (m['parkID'] as num?)?.toInt() ?? 0,
      parkName: m['parkName']?.toString() ?? 'Unknown',
      lat: double.tryParse(m['lat']?.toString() ?? '0') ?? 0.0,
      lng: double.tryParse(m['lng']?.toString() ?? '0') ?? 0.0,
      capacity: (m['capacity'] as num?)?.toInt() ?? 0,
      emptyCapacity: (m['emptyCapacity'] as num?)?.toInt() ?? 0,
      workHours: m['workHours']?.toString() ?? '',
      parkType: m['parkType']?.toString() ?? '',
      freeTime: (m['freeTime'] as num?)?.toInt() ?? 0,
      district: m['district']?.toString() ?? '',
      isOpen: (m['isOpen'] as num?)?.toInt() ?? 0,
    );
  }

  // Google Maps için LatLng dönüşümü (sonradan import edilecek)
  String get id => parkID.toString();
  String get name => parkName;
  int get availableSpots => emptyCapacity;
  bool get isParkOpen => isOpen == 1;

  // Fiyat bilgisi yoksa null, yoksa hesaplanabilir (isteğe bağlı)
  double? get price =>
      null; // İBB API'sinde fiyat bilgisi yok, detay endpoint'inde olabilir
}
