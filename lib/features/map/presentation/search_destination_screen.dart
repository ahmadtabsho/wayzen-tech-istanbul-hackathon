import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_webservice/places.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:rxdart/rxdart.dart';
import '../../map/providers.dart';

/// Arama sonucu döndürmek için kullanılan model
class SelectedPlace {
  final String name;
  final String address;
  final LatLng location;
  final LatLngBounds? bounds;

  SelectedPlace({
    required this.name,
    required this.address,
    required this.location,
    this.bounds,
  });
}

class SearchDestinationScreen extends ConsumerStatefulWidget {
  const SearchDestinationScreen({super.key});

  @override
  ConsumerState<SearchDestinationScreen> createState() =>
      _SearchDestinationScreenState();
}

class _SearchDestinationScreenState
    extends ConsumerState<SearchDestinationScreen> {
  final TextEditingController _searchController = TextEditingController();
  final BehaviorSubject<String> _searchSubject = BehaviorSubject<String>();
  List<Prediction> _predictions = [];
  bool _isLoading = false;
  bool _showRecentSearches = true;

  // Örnek geçmiş arama kayıtları (gerçek uygulamada SharedPreferences'ten alınabilir)
  final List<Map<String, String>> _recentSearches = [
    {
      'name': 'Deposite Outlet Mall.',
      'address': 'Başakşehir 1.Etap, İstanbul, Türkiye',
    },
    {
      'name': 'Mall of İstanbul AVM,',
      'address': 'Başakşehir 1.Etap, İstanbul, Türkiye',
    },
    {
      'name': 'Fethipaşa Sosyal Tesisleri',
      'address': 'Üsküdar, İstanbul, Türkiye',
    },
  ];

  @override
  void initState() {
    super.initState();
    // Debounce ile arama yap (300ms)
    _searchSubject.debounceTime(const Duration(milliseconds: 300)).listen((
      query,
    ) {
      if (query.trim().isNotEmpty) {
        _performSearch(query);
      } else {
        setState(() {
          _predictions = [];
          _showRecentSearches = true;
        });
      }
    });

    // TextField değişikliklerini dinle
    _searchController.addListener(() {
      _searchSubject.add(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchSubject.close();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    setState(() {
      _isLoading = true;
      _showRecentSearches = false;
    });

    try {
      final repository = ref.read(placesRepositoryProvider);
      final predictions = await repository.getAutocompleteSuggestions(query);

      if (mounted) {
        setState(() {
          _predictions = predictions;
          _isLoading = false;
        });

        // Debug: Sonuç sayısını logla
        debugPrint(
          'SearchDestinationScreen: ${predictions.length} sonuç alındı',
        );
      }
    } catch (e, stackTrace) {
      debugPrint('SearchDestinationScreen: Arama hatası - $e');
      debugPrint('SearchDestinationScreen: StackTrace - $stackTrace');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _selectPlace(Prediction prediction) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final repository = ref.read(placesRepositoryProvider);
      final details = await repository.getPlaceDetails(prediction.placeId!);

      if (details != null && mounted) {
        LatLngBounds? bounds;
        if (details.geometry?.viewport != null) {
          final viewport = details.geometry!.viewport!;
          bounds = LatLngBounds(
            southwest: LatLng(viewport.southwest.lat, viewport.southwest.lng),
            northeast: LatLng(viewport.northeast.lat, viewport.northeast.lng),
          );
        }

        final geometry = details.geometry;
        if (geometry == null) {
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
          return;
        }

        final selectedPlace = SelectedPlace(
          name: prediction.description ?? details.name ?? '',
          address: details.formattedAddress ?? prediction.description ?? '',
          location: LatLng(geometry.location.lat, geometry.location.lng),
          bounds: bounds,
        );

        // Ana ekrana geri dön ve seçilen yeri gönder
        if (mounted) {
          Navigator.pop(context, selectedPlace);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Yer bilgileri alınamadı. Lütfen tekrar deneyin.'),
          ),
        );
      }
    }
  }

  void _selectCurrentLocation() {
    // Mevcut konum seçildiğinde (gerçek uygulamada konum servisi kullanılabilir)
    // Şimdilik örnek bir konum döndürüyoruz
    final selectedPlace = SelectedPlace(
      name: 'Mevcut Konumunuz',
      address: 'Konumunuz',
      location: const LatLng(41.015137, 28.97953), // İstanbul örnek koordinat
    );

    Navigator.pop(context, selectedPlace);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF22283D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF22283D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Varış Noktanızı Seçin',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Arama Inputu
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.black87),
                decoration: const InputDecoration(
                  hintText: 'Gitmek istediğiniz Adresi Giriniz.',
                  hintStyle: TextStyle(color: Colors.grey),
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),

          // Mevcut Konumunuz Seçeneği
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: InkWell(
              onTap: _selectCurrentLocation,
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    color: Color(0xFF3ECBDC),
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Mevcut Konumunuz',
                    style: TextStyle(
                      color: Color(0xFF3ECBDC),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Divider(color: Colors.grey, height: 32, thickness: 0.5),

          // Sonuç Listesi
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF3ECBDC)),
                  )
                : _showRecentSearches && _predictions.isEmpty
                ? _buildRecentSearchesList()
                : _buildPredictionsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentSearchesList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
          child: const Text(
            'GEÇMİŞ ARAMA KAYITLARINIZ',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _recentSearches.length,
            separatorBuilder: (context, index) =>
                const Divider(color: Colors.grey, thickness: 0.5),
            itemBuilder: (context, index) {
              final item = _recentSearches[index];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                title: Text(
                  item['name']!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  item['address']!,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
                onTap: () {
                  // Geçmiş aramalardan birine tıklandığında
                  // Google Places API'den detay çekmek için prediction oluştur
                  // Şimdilik sadece adres ile arama yapıyoruz
                  _searchController.text = item['address']!;
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPredictionsList() {
    if (_predictions.isEmpty) {
      return const Center(
        child: Text('Sonuç bulunamadı', style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _predictions.length,
      separatorBuilder: (context, index) =>
          const Divider(color: Colors.grey, thickness: 0.5),
      itemBuilder: (context, index) {
        final prediction = _predictions[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          leading: const Icon(Icons.place, color: Colors.grey, size: 24),
          title: Text(
            prediction.structuredFormatting?.mainText ??
                prediction.description ??
                '',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: Text(
            prediction.structuredFormatting?.secondaryText ?? '',
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          onTap: () => _selectPlace(prediction),
        );
      },
    );
  }
}
