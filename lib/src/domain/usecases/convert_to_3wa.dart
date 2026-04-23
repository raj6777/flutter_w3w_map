import '../entities/w3w_entity.dart';
import '../repositories/w3w_repository.dart';

class ConvertTo3wa {
  final W3WRepository repository;

  ConvertTo3wa(this.repository);

  Future<W3WEntity> call(double lat, double lng) {
    return repository.convertTo3wa(lat, lng);
  }
}
