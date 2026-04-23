import '../entities/w3w_entity.dart';

abstract class W3WRepository {
  Future<W3WEntity> convertTo3wa(double lat, double lng);
  Future<W3WEntity> convertToCoordinates(String words);
  Future<Map<String, dynamic>> getGridSection({
    required double swLat,
    required double swLng,
    required double neLat,
    required double neLng,
  });
}
