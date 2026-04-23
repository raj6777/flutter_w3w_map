import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/exceptions.dart';

class W3WRemoteDataSource {
  final http.Client client;
  final String apiKey;

  W3WRemoteDataSource(this.client, this.apiKey);

  Future<Map<String, dynamic>> convertTo3wa(double lat, double lng) async {
    try {
      final url = Uri.parse(
          'https://api.what3words.com/v3/convert-to-3wa?coordinates=$lat,$lng&key=$apiKey');

      final response = await client.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw W3WTimeoutException(),
      );

      final decoded = jsonDecode(response.body);
      
      if (response.statusCode != 200) {
        if (decoded['error'] != null) {
          throw W3WApiException(decoded['error']['message'], decoded['error']['code']);
        }
        throw W3WNetworkException('Failed to fetch data: ${response.statusCode}');
      }

      return decoded;
    } on W3WException {
      rethrow;
    } catch (e) {
      throw W3WNetworkException('Error converting to 3wa: $e');
    }
  }

  Future<Map<String, dynamic>> convertToCoordinates(String words) async {
    try {
      final url = Uri.parse(
          'https://api.what3words.com/v3/convert-to-coordinates?words=$words&key=$apiKey');

      final response = await client.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw W3WTimeoutException(),
      );

      final decoded = jsonDecode(response.body);

      if (response.statusCode != 200) {
        if (decoded['error'] != null) {
          throw W3WApiException(decoded['error']['message'], decoded['error']['code']);
        }
        throw W3WNetworkException('Failed to fetch data: ${response.statusCode}');
      }

      return decoded;
    } on W3WException {
      rethrow;
    } catch (e) {
      throw W3WNetworkException('Error converting to coordinates: $e');
    }
  }

  /// Fetch What3Words grid section for a bounding box
  Future<Map<String, dynamic>> getGridSection({
    required double swLat,
    required double swLng,
    required double neLat,
    required double neLng,
  }) async {
    try {
      final boundingBox = '$swLat,$swLng,$neLat,$neLng';
      final url = Uri.parse(
          'https://api.what3words.com/v3/grid-section?bounding-box=$boundingBox&format=json&key=$apiKey');

      final response = await client.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw W3WTimeoutException(),
      );

      final decoded = jsonDecode(response.body);

      if (response.statusCode != 200) {
        if (decoded['error'] != null) {
          throw W3WApiException(decoded['error']['message'], decoded['error']['code']);
        }
        throw W3WNetworkException('Failed to fetch grid: ${response.statusCode}');
      }

      return decoded;
    } on W3WException {
      rethrow;
    } catch (e) {
      throw W3WNetworkException('Error fetching grid section: $e');
    }
  }
}
