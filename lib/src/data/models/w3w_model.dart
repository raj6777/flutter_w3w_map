import '../../domain/entities/w3w_entity.dart';

class W3WModel extends W3WEntity {
  W3WModel({
    required super.words,
    required super.lat,
    required super.lng,
    super.country,
    super.area,
    super.language,
    super.city,
    super.state,
  });

  factory W3WModel.fromJson(Map<String, dynamic> json) {
    final nearestPlace = json['nearestPlace'] as String? ?? '';
    
    // Parse city and state from nearestPlace
    // nearestPlace format is typically "City, State" or "City, Country"
    String? city;
    String? state;
    
    if (nearestPlace.isNotEmpty) {
      final parts = nearestPlace.split(',').map((s) => s.trim()).toList();
      if (parts.length >= 2) {
        city = parts[0];
        // Check if second part looks like a state (not a country)
        final secondPart = parts[1];
        if (secondPart.length <= 3 && !secondPart.contains(' ')) {
          // Likely a state abbreviation
          state = secondPart;
        }
      } else if (parts.length == 1) {
        city = parts[0];
      }
    }

    return W3WModel(
      words: json['words'] ?? '',
      lat: (json['coordinates']?['lat'] ?? 0).toDouble(),
      lng: (json['coordinates']?['lng'] ?? 0).toDouble(),
      country: json['country'] ?? '',
      area: nearestPlace,
      language: json['language'] ?? 'en',
      city: city,
      state: state,
    );
  }
}
