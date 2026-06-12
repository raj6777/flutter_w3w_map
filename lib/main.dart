import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_w3w_map/w3w_google_maps.dart';
import 'services/location_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: MapScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // Runtime API Key Input
  static const String w3wApiKey = "YOUR_W3W_API_KEY";

  W3WEntity? _selectedW3W;
  late CameraPosition _initialCameraPosition;
  bool _isLocationLoading = true;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    // Default location (fallback)
    _initialCameraPosition = const CameraPosition(
      target: LatLng(23.0225, 72.5714),
      zoom: 14,
    );
    _requestLocationAndInitialize();
  }

  Future<void> _requestLocationAndInitialize() async {
    try {
      // Request location permission
      final permissionStatus = await LocationService.requestLocationPermission();

      if (permissionStatus == LocationPermissionStatus.granted) {
        // Fetch current location
        final userLocation = await LocationService.getCurrentLocation();

        if (userLocation != null) {
          setState(() {
            _initialCameraPosition = CameraPosition(
              target: userLocation,
              zoom: 18,
            );
            _isLocationLoading = false;
            _locationError = null;
          });
          print('✓ User location fetched: $userLocation');
        } else {
          _handleLocationError('Unable to fetch current location. Please check location services.');
        }
      } else if (permissionStatus == LocationPermissionStatus.servicesDisabled) {
        _handleLocationError(
          'Location services are disabled. Please enable location services to use this feature.',
          showLocationSettings: true,
        );
      } else if (permissionStatus == LocationPermissionStatus.deniedForever) {
        _handleLocationError(
          'Location permission permanently denied. Please enable in app settings.',
          showAppSettings: true,
        );
      } else {
        _handleLocationError('Location permission denied. Please grant permission to continue.');
      }
    } catch (e) {
      _handleLocationError('Error: $e');
    }
  }

  void _handleLocationError(String message, {bool showLocationSettings = false, bool showAppSettings = false}) {
    setState(() {
      _locationError = message;
      _isLocationLoading = false;
    });

    if (showLocationSettings || showAppSettings) {
      _showLocationSettingsDialog(showLocationSettings: showLocationSettings, showAppSettings: showAppSettings);
    }
  }

  void _showLocationSettingsDialog({bool showLocationSettings = false, bool showAppSettings = false}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Permission Required'),
        content: Text(_locationError!),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          if (showLocationSettings)
            TextButton(
              onPressed: () {
                LocationService.openLocationSettings();
                Navigator.pop(context);
              },
              child: const Text('Location Settings'),
            ),
          if (showAppSettings)
            TextButton(
              onPressed: () {
                LocationService.openAppSettings();
                Navigator.pop(context);
              },
              child: const Text('App Settings'),
            ),
        ],
      ),
    );
  }

  void _retryLocationFetch() {
    setState(() {
      _isLocationLoading = true;
      _locationError = null;
    });
    _requestLocationAndInitialize();
  }

  @override
  Widget build(BuildContext context) {
    return W3WGoogleMaps.provider(
      w3wApiKey: w3wApiKey,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("W3W & Google Maps"),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 1,
        ),
        body: _isLocationLoading
            ? _buildLoadingState()
            : _locationError != null
                ? _buildErrorState()
                : _buildMapScreen(),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            'Getting your location...',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.location_off, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            _locationError!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: Colors.red),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _retryLocationFetch,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildMapScreen() {
    return Column(
      children: [
        Expanded(
          child: W3WGoogleMap(
            initialCameraPosition: _initialCameraPosition,
            onW3WSelected: (w3w) {
              // Access the full address from the w3w model
              final fullAddress = w3w.address;
              print('Selected address: $fullAddress');
              setState(() {
                _selectedW3W = w3w;
              });
            },
          ),
        ),
        if (_selectedW3W != null) _buildBottomInfo(),
      ],
    );
  }

  Widget _buildBottomInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.red),
              const SizedBox(width: 8),
              const Text(
                "Selected Address",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => setState(() => _selectedW3W = null),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _selectedW3W!.getFormattedAddress(),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
           const SizedBox(height: 4),
           Text(
             "Coordinates: ${_selectedW3W!.getCoordinatesString()}",
             style: TextStyle(
               fontSize: 12,
               color: Colors.grey[600],
             ),
           ),
           if (_selectedW3W!.address != null) ...[
             const SizedBox(height: 8),
             Text(
               "Full Address: ${_selectedW3W!.address}",
               style: TextStyle(
                 fontSize: 12,
                 color: Colors.grey[700],
               ),
             ),
           ],
        ],
      ),
    );
  }
}
