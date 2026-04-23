import '../entities/w3w_entity.dart';
import '../repositories/w3w_repository.dart';

class ConvertToCoordinates {
  final W3WRepository repository;

  ConvertToCoordinates(this.repository);

  Future<W3WEntity> call(String words) {
    return repository.convertToCoordinates(words);
  }
}
