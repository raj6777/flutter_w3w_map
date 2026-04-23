import '../repositories/w3w_repository.dart';

class GetGridSection {
  final W3WRepository repository;

  GetGridSection(this.repository);

  Future<Map<String, dynamic>> call({
    required double swLat,
    required double swLng,
    required double neLat,
    required double neLng,
  }) {
    return repository.getGridSection(
      swLat: swLat,
      swLng: swLng,
      neLat: neLat,
      neLng: neLng,
    );
  }
}
