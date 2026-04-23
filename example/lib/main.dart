import 'package:flutter/material.dart';
import 'package:flutter_w3w_map/w3w_google_maps.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'W3W Google Maps Example',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const ExampleScreen(),
    );
  }
}

class ExampleScreen extends StatelessWidget {
  const ExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Provide your W3W API key here
    const String w3wApiKey = "YOUR_WHAT3WORDS_API_KEY";

    return W3WGoogleMaps.provider(
      w3wApiKey: w3wApiKey,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('W3W Google Maps Demo'),
        ),
        body: W3WGoogleMap(
          initialCameraPosition: const CameraPosition(
            target: LatLng(23.0225, 72.5714),
            zoom: 12,
          ),
          onW3WSelected: (w3w) {
            debugPrint('Selected What3Words address: ///${w3w.words}');
          },
          markers: {
            const Marker(
              markerId: MarkerId('initial_location'),
              position: LatLng(23.0225, 72.5714),
              infoWindow: InfoWindow(
                title: 'Starting Point',
                snippet: 'Ahmedabad, India',
              ),
            ),
          },
        ),
      ),
    );
  }
}
