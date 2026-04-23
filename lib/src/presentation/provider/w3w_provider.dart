import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../domain/entities/w3w_entity.dart';
import '../../domain/usecases/convert_to_3wa.dart';
import '../../domain/usecases/get_grid_section.dart';
import '../../domain/usecases/convert_to_coordinates.dart';
import '../utils/w3w_grid_converter.dart';

/// Provider class for managing What3Words related state and business logic.
class W3WProvider extends ChangeNotifier {
  final ConvertTo3wa convertTo3wa;
  final GetGridSection getGridSection;
  final ConvertToCoordinates convertToCoordinates;

  /// The most recent What3Words entity result.
  W3WEntity? result;

  /// Flag indicating if an address lookup is in progress.
  bool isLoading = false;

  /// Error message if the last operation failed.
  String? errorMessage;

  /// Set of polylines representing the W3W grid on the map.
  Set<Polyline> gridPolylines = {};

  /// Flag indicating if the grid is currently being fetched.
  bool isGridLoading = false;

  // Grid caching
  final Map<String, Set<Polyline>> _gridCache = {};
  final Map<String, DateTime> _gridCacheTimestamps = {};
  static const Duration GRID_CACHE_DURATION = Duration(minutes: 5);

  W3WProvider(this.convertTo3wa, this.getGridSection, this.convertToCoordinates);

  /// Converts latitude and longitude into a 3-word address.
  Future<void> fetch3wa(double lat, double lng) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      result = await convertTo3wa(lat, lng);
      errorMessage = null;
    } catch (e) {
      errorMessage = 'Error: ${e.toString()}';
      result = null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Converts a 3-word address into coordinates.
  Future<void> fetchCoordinates(String words) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      result = await convertToCoordinates(words);
      errorMessage = null;
    } catch (e) {
      errorMessage = 'Error: ${e.toString()}';
      result = null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch and update W3W grid for the given bounding box.
  Future<void> fetchW3WGrid({
    required LatLng center,
    double delta = 0.001,
  }) async {
    final boundingBox = W3WGridConverter.calculateBoundingBox(center, delta);

    if (!W3WGridConverter.isValidBoundingBox(
      swLat: boundingBox.swLat,
      swLng: boundingBox.swLng,
      neLat: boundingBox.neLat,
      neLng: boundingBox.neLng,
    )) {
      return;
    }

    final cacheKey = '${boundingBox.swLat},${boundingBox.swLng},${boundingBox.neLat},${boundingBox.neLng}';
    final currentTime = DateTime.now();

    if (_gridCache.containsKey(cacheKey) &&
        currentTime.difference(_gridCacheTimestamps[cacheKey]!).compareTo(GRID_CACHE_DURATION) < 0) {
      gridPolylines = _gridCache[cacheKey]!;
      notifyListeners();
      return;
    }

    isGridLoading = true;
    notifyListeners();

    try {
      final gridData = await getGridSection(
        swLat: boundingBox.swLat,
        swLng: boundingBox.swLng,
        neLat: boundingBox.neLat,
        neLng: boundingBox.neLng,
      );

      gridPolylines = W3WGridConverter.convertGridToPolylines(
        gridData,
        gridColor: Colors.blue,
        opacity: 0.4,
      );

      _gridCache[cacheKey] = gridPolylines;
      _gridCacheTimestamps[cacheKey] = currentTime;

      errorMessage = null;
    } catch (e) {
      debugPrint('Error fetching grid: $e');
      gridPolylines = {};
    } finally {
      isGridLoading = false;
      notifyListeners();
    }
  }

  /// Clears the current grid polylines.
  void clearGrid() {
    gridPolylines = {};
    notifyListeners();
  }

  /// Clears the grid cache.
  void clearGridCache() {
    _gridCache.clear();
    _gridCacheTimestamps.clear();
  }
}
