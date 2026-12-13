import 'package:google_maps_webservice/places.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';

/// Google Places API anahtarı
/// ⚠️ UYARI: API key'i asla code'a hardcoded olarak yazmayın!
/// Environment Variable veya Secure Storage kullanın
const String _googlePlacesApiKey = String.fromEnvironment(
  'GOOGLE_PLACES_API_KEY',
  defaultValue: '',
);

class PlacesRepository {
  final GoogleMapsPlaces _places;
  final Uuid _uuid = const Uuid();
  String? _sessionToken;

  PlacesRepository() : _places = GoogleMapsPlaces(apiKey: _googlePlacesApiKey) {
    debugPrint(
      'PlacesRepository: API Key başlatıldı - ${_googlePlacesApiKey.substring(0, 10)}...',
    );
  }

  /// Yeni bir session token oluşturur
  String _generateSessionToken() {
    _sessionToken = _uuid.v4();
    return _sessionToken!;
  }

  /// Session token'ı temizler (işlem tamamlandığında)
  void clearSessionToken() {
    _sessionToken = null;
  }

  /// Google Places Autocomplete servisini kullanarak arama önerileri getirir
  ///
  /// [input] kullanıcının yazdığı metin
  /// [language] sonuçların dil kodu (varsayılan: 'tr' - Türkçe)
  ///
  /// Returns: Prediction listesi
  Future<List<Prediction>> getAutocompleteSuggestions(
    String input, {
    String language = 'tr',
  }) async {
    if (input.trim().isEmpty) {
      return [];
    }

    try {
      // Session token yoksa yeni oluştur
      if (_sessionToken == null) {
        _generateSessionToken();
      }

      debugPrint('PlacesRepository: Arama yapılıyor - "$input"');
      debugPrint('PlacesRepository: Session Token - $_sessionToken');
      debugPrint(
        'PlacesRepository: API Key - ${_googlePlacesApiKey.substring(0, 15)}...',
      );
      debugPrint('PlacesRepository: Language - $language');

      // Component kısıtlamasını kaldırıyoruz (bazen sorun çıkarabiliyor)
      // İsterseniz tekrar ekleyebilirsiniz
      final response = await _places.autocomplete(
        input,
        sessionToken: _sessionToken,
        language: language,
        // components: [
        //   Component(Component.country, 'tr'), // Türkiye için kısıtlama
        // ],
      );

      debugPrint('PlacesRepository: Response status - ${response.status}');
      debugPrint('PlacesRepository: isOkay - ${response.isOkay}');
      debugPrint('PlacesRepository: Error message - ${response.errorMessage}');

      // Daha detaylı hata bilgisi
      if (!response.isOkay) {
        debugPrint('PlacesRepository: HATA DETAYLARI:');
        debugPrint('  - Status: ${response.status}');
        debugPrint('  - Error Message: ${response.errorMessage}');
        if (response.errorMessage != null) {
          debugPrint('  - Error Message içeriği: ${response.errorMessage}');
        }
      }

      if (response.isOkay) {
        final predictions = response.predictions ?? [];
        debugPrint('PlacesRepository: ${predictions.length} sonuç bulundu');
        return predictions;
      } else {
        debugPrint('PlacesRepository: API hatası - ${response.errorMessage}');
        // API hatası durumunda boş liste döndür
        return [];
      }
    } catch (e, stackTrace) {
      // Hata durumunda detaylı log
      debugPrint('PlacesRepository: Exception - $e');
      debugPrint('PlacesRepository: StackTrace - $stackTrace');
      return [];
    }
  }

  /// Google Places Details API ile seçilen yerin detaylarını getirir
  ///
  /// [placeId] seçilen yerin Google Places ID'si
  ///
  /// Returns: PlaceDetails (koordinat, viewport, adres vb.)
  Future<PlaceDetails?> getPlaceDetails(String placeId) async {
    try {
      final response = await _places.getDetailsByPlaceId(
        placeId,
        sessionToken: _sessionToken,
      );

      if (response.isOkay) {
        // Detaylar alındıktan sonra session token'ı temizle
        clearSessionToken();
        return response.result;
      }

      return null;
    } catch (e) {
      return null;
    }
  }
}
