import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Utility class for generating what3words grid overlays
class W3WGridUtils {
  // what3words grid cell size in degrees (approximately 3m x 3m)
  static const double GRID_CELL_SIZE = 0.00001; // ~1.1 meters at equator
  static const double MAJOR_GRID_SIZE = 0.001; // ~111 meters at equator
  static const int MAX_POLYLINES = 200; // Limit to prevent memory issues

  /// Generate grid polylines for the visible map area
  static Set<Polyline> generateGridPolylines(
    double centerLat,
    double centerLng,
    double zoomLevel,
  ) {
    Set<Polyline> polylines = {};

    // Only show grid at reasonable zoom levels
    if (zoomLevel < 10) {
      return polylines;
    }

    int polylineId = 0;

    // Calculate the visible area bounds based on zoom level
    double radiusInDegrees = 0.5 / math.pow(2, zoomLevel.toInt()).toDouble() * 180;

    double minLat = centerLat - radiusInDegrees;
    double maxLat = centerLat + radiusInDegrees;
    double minLng = centerLng - radiusInDegrees;
    double maxLng = centerLng + radiusInDegrees;

    // Determine grid size based on zoom level - less granular at lower zooms
    double gridSize;
    if (zoomLevel < 12) {
      gridSize = 0.01; // ~1.1 km
    } else if (zoomLevel < 15) {
      gridSize = 0.001; // ~111 meters
    } else if (zoomLevel < 18) {
      gridSize = 0.0001; // ~11 meters
    } else {
      gridSize = 0.00001; // ~1 meter
    }

    // Draw vertical lines
    for (double lng = (minLng / gridSize).floorToDouble() * gridSize;
        lng <= maxLng && polylineId < MAX_POLYLINES;
        lng += gridSize) {
      List<LatLng> points = [];
      double step = gridSize / 5; // Reduce points per line
      for (double lat = minLat; lat <= maxLat; lat += step) {
        points.add(LatLng(lat, lng));
      }

      if (points.isNotEmpty) {
        polylines.add(
          Polyline(
            polylineId: PolylineId('grid_v_$polylineId'),
            points: points,
            color: const Color(0x660066FF),
            width: 1,
          ),
        );
        polylineId++;
      }
    }

    // Draw horizontal lines
    for (double lat = (minLat / gridSize).floorToDouble() * gridSize;
        lat <= maxLat && polylineId < MAX_POLYLINES;
        lat += gridSize) {
      List<LatLng> points = [];
      double step = gridSize / 5; // Reduce points per line
      for (double lng = minLng; lng <= maxLng; lng += step) {
        points.add(LatLng(lat, lng));
      }

      if (points.isNotEmpty) {
        polylines.add(
          Polyline(
            polylineId: PolylineId('grid_h_$polylineId'),
            points: points,
            color: const Color(0x660066FF),
            width: 1,
          ),
        );
        polylineId++;
      }
    }

    return polylines;
  }

  /// Generate a marker at the tapped location
  static Marker createLocationMarker(LatLng position, String words) {
    return Marker(
      markerId: const MarkerId('w3w_location'),
      position: position,
      infoWindow: InfoWindow(
        title: 'What3Words',
        snippet: words,
      ),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
    );
  }
}
