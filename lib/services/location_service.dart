import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

enum LocationPermissionStatus {
  granted,
  denied,
  deniedForever,
  error,
  servicesDisabled,
}

class LocationService {
  /// Check and request location permission
  static Future<LocationPermissionStatus> requestLocationPermission() async {
    try {
      // Check if location services are enabled
      final isLocationServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isLocationServiceEnabled) {
        return LocationPermissionStatus.servicesDisabled;
      }

      // Check current permission status
      final permission = await Geolocator.checkPermission();

       if (permission == LocationPermission.denied) {
         // Request permission
         final newPermission = await Geolocator.requestPermission();

         if (newPermission == LocationPermission.whileInUse ||
             newPermission == LocationPermission.always) {
           return LocationPermissionStatus.granted;
         } else if (newPermission == LocationPermission.deniedForever) {
           return LocationPermissionStatus.deniedForever;
         } else {
           return LocationPermissionStatus.denied;
         }
       } else if (permission == LocationPermission.deniedForever) {
         return LocationPermissionStatus.deniedForever;
       } else if (permission == LocationPermission.whileInUse ||
           permission == LocationPermission.always) {
         return LocationPermissionStatus.granted;
       }

      return LocationPermissionStatus.denied;
    } catch (e) {
      print('Error requesting location permission: $e');
      return LocationPermissionStatus.error;
    }
  }


  /// Fetch current user location with timeout and retry logic
  static Future<LatLng?> getCurrentLocation() async {
    try {
      // Check permission first
      final permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        print('Location permission not granted');
        return null;
      }

      // Get current position with timeout
      try {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 10),
        ).timeout(
          const Duration(seconds: 15),
          onTimeout: () => throw TimeoutException('Location fetch timeout'),
        );

        print('Position fetched - Lat: ${position.latitude}, Lng: ${position.longitude}');
        return LatLng(position.latitude, position.longitude);
      } on TimeoutException {
        print('Error: Location fetch timeout. Trying with longer timeout...');
        // Try again with longer timeout
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 30),
        );
        print('Position fetched (retry) - Lat: ${position.latitude}, Lng: ${position.longitude}');
        return LatLng(position.latitude, position.longitude);
      }
    } catch (e) {
      print('Error getting current location: $e');
      return null;
    }
  }

  /// Open app settings for app-specific settings
  static Future<void> openAppSettings() async {
    try {
      await Geolocator.openAppSettings();
    } catch (e) {
      print('Error opening app settings: $e');
    }
  }

  /// Open app settings for location permission
  static Future<void> openLocationSettings() async {
    try {
      await Geolocator.openLocationSettings();
    } catch (e) {
      print('Error opening location settings: $e');
    }
  }
}
