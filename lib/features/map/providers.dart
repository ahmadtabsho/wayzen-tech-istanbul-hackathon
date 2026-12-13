import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../map/data/places_repository.dart';

final placesRepositoryProvider = Provider<PlacesRepository>((ref) {
  return PlacesRepository();
});
