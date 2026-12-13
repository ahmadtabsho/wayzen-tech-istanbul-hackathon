import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../domain/entities/parking_lot.dart';
import '../providers.dart';
import 'widgets/parking_header_card.dart';
import '../../../map/presentation/search_destination_screen.dart';

class MapExplorerScreen extends ConsumerStatefulWidget {
  final bool autoLoad;
  final String? destinationName;
  final String? destinationAddress;
  final String? startTime;
  final String? startDate;
  final String? endTime;
  final String? endDate;
  final SelectedPlace? selectedPlace;

  const MapExplorerScreen({
    Key? key,
    this.autoLoad = false,
    this.destinationName,
    this.destinationAddress,
    this.startTime,
    this.startDate,
    this.endTime,
    this.endDate,
    this.selectedPlace,
  }) : super(key: key);

  @override
  ConsumerState<MapExplorerScreen> createState() => _MapExplorerScreenState();
}

class _MapExplorerScreenState extends ConsumerState<MapExplorerScreen> {
  GoogleMapController? _mapController;
  BitmapDescriptor? _parkingMarkerIcon;
  BitmapDescriptor? _destinationMarkerIcon;
  final PageController _pageController = PageController();
  ParkingLot? _selectedParking;
  Marker? _destinationMarker;
  int _currentCardIndex = 0; // Aktif kart index'i

  @override
  void initState() {
    super.initState();
    // Eğer arama sonucu varsa işle
    if (widget.selectedPlace != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleDestinationSelected(widget.selectedPlace!);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Marker icon'ları yükle (bir kez)
    if (_parkingMarkerIcon == null) {
      _loadMarkerIcon();
    }
    if (_destinationMarkerIcon == null) {
      _loadDestinationMarkerIcon();
    }
  }

  Future<void> _loadMarkerIcon() async {
    // wayzen.png görselini küçük boyutlu marker icon olarak yükle
    try {
      final ByteData data = await rootBundle.load('assets/wayzen.png');
      final ui.Codec codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: 60, // Marker boyutu 60x60 piksel
      );
      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      final ByteData? byteData = await frameInfo.image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData != null) {
        final Uint8List resizedData = byteData.buffer.asUint8List();
        _parkingMarkerIcon = BitmapDescriptor.fromBytes(resizedData);
      } else {
        // Fallback
        _parkingMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueYellow,
        );
      }
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      // Hata durumunda default marker kullan
      _parkingMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueYellow,
      );
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _loadDestinationMarkerIcon() async {
    // Hedef konum için farklı bir marker (kırmızı pin)
    _destinationMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(
      BitmapDescriptor.hueRed,
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  Future<void> _moveToLocation(LatLng position, {double? zoom}) async {
    if (_mapController != null) {
      await _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(position, zoom ?? 15),
      );
    }
  }

  Future<void> _moveToBounds(LatLngBounds bounds) async {
    if (_mapController != null) {
      await _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 100),
      );
    }
  }

  void _handleDestinationSelected(SelectedPlace place) {
    // Hedef marker'ı ekle/güncelle
    setState(() {
      _destinationMarker = Marker(
        markerId: const MarkerId('destination'),
        position: place.location,
        icon: _destinationMarkerIcon ?? BitmapDescriptor.defaultMarker,
        infoWindow: InfoWindow(title: place.name, snippet: place.address),
      );
    });

    // Haritayı hareket ettir
    if (place.bounds != null) {
      _moveToBounds(place.bounds!);
    } else {
      _moveToLocation(place.location, zoom: 16);
    }

    // İlk park kartına git (eğer varsa)
    // Bu işlem parkingsAsync.whenData içinde yapılacak
  }

  void _onMarkerTap(ParkingLot parking) {
    setState(() {
      _selectedParking = parking;
    });
    _moveToLocation(LatLng(parking.lat, parking.lng));

    // Seçilen parkın index'ini bul ve o sayfaya git
    final parkingsAsync = ref.read(allParkingsProvider);
    parkingsAsync.whenData((parkings) {
      final destination = widget.selectedPlace?.location;
      final nearbyParkings = _filterNearbyParkings(
        parkings,
        destination,
        maxDistanceKm: 5.0,
      );
      final sortedParkings = _sortParkingsByDistance(
        nearbyParkings,
        destination,
      );

      final index = sortedParkings.indexWhere((p) => p.id == parking.id);
      if (index != -1 && mounted) {
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _goToMyLocation() {
    // Gerçek konum servisi entegre edilebilir
    const myLocation = LatLng(41.015137, 28.97953);
    _moveToLocation(myLocation);
  }

  /// İki koordinat arasındaki mesafeyi kilometre cinsinden hesaplar (Haversine formülü)
  double _calculateDistance(LatLng point1, LatLng point2) {
    const double earthRadius = 6371; // Dünya yarıçapı (km)

    final double lat1Rad = point1.latitude * (math.pi / 180);
    final double lat2Rad = point2.latitude * (math.pi / 180);
    final double deltaLatRad =
        (point2.latitude - point1.latitude) * (math.pi / 180);
    final double deltaLngRad =
        (point2.longitude - point1.longitude) * (math.pi / 180);

    final double a =
        math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
        math.cos(lat1Rad) *
            math.cos(lat2Rad) *
            math.sin(deltaLngRad / 2) *
            math.sin(deltaLngRad / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  /// Park yerlerini seçilen konuma göre mesafeye göre sıralar
  List<ParkingLot> _sortParkingsByDistance(
    List<ParkingLot> parkings,
    LatLng? destination,
  ) {
    if (destination == null) {
      return parkings;
    }

    final sorted = List<ParkingLot>.from(parkings);
    sorted.sort((a, b) {
      final distanceA = _calculateDistance(destination, LatLng(a.lat, a.lng));
      final distanceB = _calculateDistance(destination, LatLng(b.lat, b.lng));
      return distanceA.compareTo(distanceB);
    });

    return sorted;
  }

  /// Seçilen konuma yakın park yerlerini filtreler (belirli mesafe içinde)
  /// Varsayılan olarak 5 km içindeki park yerlerini gösterir
  List<ParkingLot> _filterNearbyParkings(
    List<ParkingLot> parkings,
    LatLng? destination, {
    double maxDistanceKm = 5.0, // Varsayılan: 5 km
  }) {
    if (destination == null) {
      // Konum seçilmediyse tüm park yerlerini göster
      return parkings;
    }

    return parkings.where((parking) {
      final distance = _calculateDistance(
        destination,
        LatLng(parking.lat, parking.lng),
      );
      return distance <= maxDistanceKm;
    }).toList();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parkingsAsync = ref.watch(allParkingsProvider);
    final destination = widget.selectedPlace?.location;

    return Scaffold(
      body: Stack(
        children: [
          // HARİTA (En alt katman)
          parkingsAsync.when(
            data: (parkings) {
              // Seçilen konuma göre yakındaki park yerlerini filtrele
              final nearbyParkings = _filterNearbyParkings(
                parkings,
                destination,
                maxDistanceKm: 5.0, // 5 km içindeki park yerleri
              );

              // Filtrelenmiş park yerlerini mesafeye göre sırala
              final sortedParkings = _sortParkingsByDistance(
                nearbyParkings,
                destination,
              );

              // Initial camera position: Seçilen konum varsa oraya, yoksa varsayılan
              final initialPosition = destination != null
                  ? CameraPosition(target: destination, zoom: 15)
                  : const CameraPosition(
                      target: LatLng(41.015137, 28.97953),
                      zoom: 14,
                    );

              return GoogleMap(
                onMapCreated: _onMapCreated,
                initialCameraPosition: initialPosition,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                markers: {
                  ...sortedParkings
                      .map(
                        (parking) => Marker(
                          markerId: MarkerId(parking.id),
                          position: LatLng(parking.lat, parking.lng),
                          icon:
                              _parkingMarkerIcon ??
                              BitmapDescriptor.defaultMarker,
                          onTap: () => _onMarkerTap(parking),
                        ),
                      )
                      .toSet(),
                  if (_destinationMarker != null) _destinationMarker!,
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text('Otopark verileri yüklenemedi'),
                  Text(error.toString(), style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => ref.refresh(allParkingsProvider),
                    child: const Text('Yeniden Dene'),
                  ),
                ],
              ),
            ),
          ),

          // ÜST BİLGİ KARTI (Header Card - Geri butonu içinde)
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: SafeArea(
              child: widget.destinationName != null
                  ? ParkingHeaderCard(
                      locationName: widget.destinationName ?? 'Keşfet',
                      address: widget.destinationAddress ?? '',
                      startTime: widget.startTime,
                      startDate: widget.startDate,
                      endTime: widget.endTime,
                      endDate: widget.endDate,
                      onBackPressed: () => Navigator.pop(context),
                    )
                  : const SizedBox.shrink(),
            ),
          ),

          // ALT YATAY KARTLAR (PageView)
          parkingsAsync.when(
            data: (parkings) {
              // Seçilen konuma göre yakındaki park yerlerini filtrele
              final nearbyParkings = _filterNearbyParkings(
                parkings,
                destination,
                maxDistanceKm: 5.0, // 5 km içindeki park yerleri
              );

              // Filtrelenmiş park yerlerini mesafeye göre sırala
              final sortedParkings = _sortParkingsByDistance(
                nearbyParkings,
                destination,
              );

              if (sortedParkings.isEmpty) {
                return const SizedBox.shrink();
              }

              return Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: SizedBox(
                    height:
                        280, // Kart yüksekliği (dikey dikdörtgen için artırıldı)
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: (index) {
                        setState(() {
                          _currentCardIndex = index;
                        });
                        // Seçilen parkın konumuna git
                        if (index < sortedParkings.length) {
                          final parking = sortedParkings[index];
                          _moveToLocation(LatLng(parking.lat, parking.lng));
                        }
                      },
                      itemCount: sortedParkings.length,
                      itemBuilder: (context, index) {
                        final parking = sortedParkings[index];
                        final isActive = index == _currentCardIndex;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _buildHorizontalParkingCard(
                            parking,
                            destination: destination,
                            isActive: isActive,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          // KONUM VE FİLTRE BUTONLARI (Sağ alt köşe, üst üste - aynı tasarım)
          Positioned(
            bottom: 320, // Kartların üstünde (280 kart + SafeArea padding)
            right: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // FİLTRE BUTONU (Üstte)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        // Filtre dialog'u açılabilir
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Filtre özelliği yakında eklenecek'),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 56,
                        height: 56,
                        padding: const EdgeInsets.all(16),
                        child: const Icon(
                          Icons.tune,
                          color: Color(0xFF22283D),
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
                // KONUM BUTONU (Altta)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _goToMyLocation,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 56,
                        height: 56,
                        padding: const EdgeInsets.all(16),
                        child: const Icon(
                          Icons.my_location,
                          color: Color(0xFF22283D),
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Yatay kaydırılabilir kart için optimize edilmiş otopark kartı (modern dikey dikdörtgen)
  Widget _buildHorizontalParkingCard(
    ParkingLot parking, {
    LatLng? destination,
    bool isActive = false,
  }) {
    // Mesafe hesapla (eğer destination varsa)
    double? distance;
    String? distanceText;
    if (destination != null) {
      distance = _calculateDistance(
        destination,
        LatLng(parking.lat, parking.lng),
      );
      if (distance < 1) {
        distanceText = '${(distance * 1000).toStringAsFixed(0)} m';
      } else {
        distanceText = '${distance.toStringAsFixed(1)} km';
      }
    }

    return GestureDetector(
      onTap: () {
        _onMarkerTap(parking);
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF22283D),
          borderRadius: BorderRadius.circular(20),
          border: isActive
              ? Border.all(color: const Color(0xFF3ACCE1), width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: isActive
                  ? const Color(0xFF3ACCE1).withOpacity(0.3)
                  : Colors.black.withOpacity(0.3),
              blurRadius: isActive ? 20 : 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Görsel alanı (opsiyonel - görsel yoksa placeholder)
            Container(
              height: 140,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                color: Colors.white.withOpacity(0.1),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                child: parking.parkType.contains('KAPALI')
                    ? Image.asset(
                        'assets/parking_covered.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildPlaceholderImage();
                        },
                      )
                    : Image.asset(
                        'assets/parking_open.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildPlaceholderImage();
                        },
                      ),
              ),
            ),

            // İçerik alanı
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Üst kısım: İsim ve durum
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      parking.parkName,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  // Aktif kart göstergesi
                                  if (isActive)
                                    Container(
                                      margin: const EdgeInsets.only(left: 8),
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF3ACCE1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                parking.district,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: parking.isParkOpen
                                ? Colors.green.withOpacity(0.2)
                                : Colors.red.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            parking.isParkOpen ? 'Açık' : 'Kapalı',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: parking.isParkOpen
                                  ? Colors.green
                                  : Colors.red.withOpacity(0.8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Alt kısım: Bilgiler
                    Row(
                      children: [
                        // Mesafe
                        if (distanceText != null) ...[
                          Icon(
                            Icons.location_on,
                            size: 16,
                            color: Colors.white.withOpacity(0.7),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            distanceText,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                          const SizedBox(width: 16),
                        ],
                        // Boş yer
                        Icon(
                          Icons.local_parking,
                          size: 16,
                          color: Colors.white.withOpacity(0.7),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${parking.emptyCapacity} boş',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                        const Spacer(),
                        // Tip
                        Text(
                          parking.parkType,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Görsel yoksa gösterilecek placeholder
  Widget _buildPlaceholderImage() {
    return Container(
      color: Colors.white.withOpacity(0.05),
      child: Center(
        child: Icon(
          Icons.local_parking,
          size: 48,
          color: Colors.white.withOpacity(0.3),
        ),
      ),
    );
  }

  Widget _buildParkingCard(ParkingLot parking, {LatLng? destination}) {
    // Mesafe hesapla (eğer destination varsa)
    double? distance;
    String? distanceText;
    if (destination != null) {
      distance = _calculateDistance(
        destination,
        LatLng(parking.lat, parking.lng),
      );
      if (distance < 1) {
        distanceText = '${(distance * 1000).toStringAsFixed(0)} m';
      } else {
        distanceText = '${distance.toStringAsFixed(1)} km';
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            _onMarkerTap(parking);
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        parking.parkName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        parking.district,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                      if (distanceText != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 14,
                              color: Colors.white.withOpacity(0.7),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              distanceText,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.local_parking,
                            size: 16,
                            color: Colors.white.withOpacity(0.7),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${parking.emptyCapacity} boş yer',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      parking.parkType,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      parking.isParkOpen ? 'Açık' : 'Kapalı',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: parking.isParkOpen
                            ? Colors.green
                            : Colors.red.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
