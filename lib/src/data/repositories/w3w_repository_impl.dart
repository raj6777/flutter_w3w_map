import '../../domain/entities/w3w_entity.dart';
import '../../domain/repositories/w3w_repository.dart';
import '../datasources/w3w_remote_datasource.dart';
import '../models/w3w_model.dart';

class W3WRepositoryImpl implements W3WRepository {
  final W3WRemoteDataSource remoteDataSource;

  W3WRepositoryImpl(this.remoteDataSource);

  @override
  Future<W3WEntity> convertTo3wa(double lat, double lng) async {
    final data = await remoteDataSource.convertTo3wa(lat, lng);
    return W3WModel.fromJson(data);
  }

  @override
  Future<W3WEntity> convertToCoordinates(String words) async {
    final data = await remoteDataSource.convertToCoordinates(words);
    return W3WModel.fromJson(data);
  }

  @override
  Future<Map<String, dynamic>> getGridSection({
    required double swLat,
    required double swLng,
    required double neLat,
    required double neLng,
  }) async {
    return await remoteDataSource.getGridSection(
      swLat: swLat,
      swLng: swLng,
      neLat: neLat,
      neLng: neLng,
    );
  }
}
