import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Converts What3Words Grid API response to Google Maps Polylines
class W3WGridConverter {
  static const String gridIdPrefix = "w3w_grid_";

  /// Convert grid-section API response to polylines
  static Set<Polyline> convertGridToPolylines(
    Map<String, dynamic> gridData, {
    Color gridColor = Colors.blue,
    double opacity = 0.4,
    int lineWidth = 1,
  }) {
    Set<Polyline> polylines = {};

    try {
      final lines = gridData['lines'] as List<dynamic>?;

      if (lines != null && lines.isNotEmpty) {
        for (int i = 0; i < lines.length; i++) {
          final line = lines[i] as Map<String, dynamic>;
          final start = line['start'] as Map<String, dynamic>;
          final end = line['end'] as Map<String, dynamic>;

          final startLat = (start['lat'] as num).toDouble();
          final startLng = (start['lng'] as num).toDouble();
          final endLat = (end['lat'] as num).toDouble();
          final endLng = (end['lng'] as num).toDouble();

          polylines.add(
            Polyline(
              polylineId: PolylineId('$gridIdPrefix$i'),
              width: lineWidth,
              color: gridColor.withOpacity(opacity),
              points: [
                LatLng(startLat, startLng),
                LatLng(endLat, endLng),
              ],
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error converting grid to polylines: $e');
    }

    return polylines;
  }

  /// Calculate bounding box from center and delta
  static ({double swLat, double swLng, double neLat, double neLng}) calculateBoundingBox(
    LatLng center,
    double delta,
  ) {
    return (
      swLat: center.latitude - delta,
      swLng: center.longitude - delta,
      neLat: center.latitude + delta,
      neLng: center.longitude + delta,
    );
  }

  /// Validate bounding box coordinates
  static bool isValidBoundingBox({
    required double swLat,
    required double swLng,
    required double neLat,
    required double neLng,
  }) {
    return swLat < neLat && swLng < neLng && swLat >= -90 && neLat <= 90;
  }
}
