import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../provider/w3w_provider.dart';
import '../../domain/entities/w3w_entity.dart';
import 'w3w_marker_info.dart';

/// A customizable Google Map widget with integrated What3Words functionality.
class W3WGoogleMap extends StatefulWidget {
  /// The initial position of the map camera.
  final CameraPosition initialCameraPosition;

  /// Callback when a What3Words address is selected on the map.
  final Function(W3WEntity)? onW3WSelected;

  /// Whether to show the What3Words grid on the map.
  final bool showGrid;

  /// The color of the What3Words grid lines.
  final Color gridColor;

  /// The opacity of the What3Words grid lines.
  final double gridOpacity;

  /// Additional markers to display on the map.
  final Set<Marker> markers;

  /// Callback when the map is created.
  final ArgumentCallback<GoogleMapController>? onMapCreated;

  /// Callback when the map is tapped.
  final ArgumentCallback<LatLng>? onTap;

  /// Callback when the camera moves.
  final CameraPositionCallback? onCameraMove;

  const W3WGoogleMap({
    super.key,
    required this.initialCameraPosition,
    this.onW3WSelected,
    this.showGrid = true,
    this.gridColor = Colors.blue,
    this.gridOpacity = 0.4,
    this.markers = const {},
    this.onMapCreated,
    this.onTap,
    this.onCameraMove,
  });

  @override
  State<W3WGoogleMap> createState() => _W3WGoogleMapState();
}

class _W3WGoogleMapState extends State<W3WGoogleMap> {
  GoogleMapController? _mapController;
  Marker? _w3wMarker;
  Marker? _staticMarker;
  double _currentZoom = 14;
  LatLng _currentCenter = const LatLng(0, 0);

  Timer? _gridUpdateTimer;
  double _lastGridZoom = 0;
  LatLng _lastGridCenter = const LatLng(0, 0);
  bool _isUserInteracting = false;
  Timer? _interactionTimer;

  static const double GRID_UPDATE_ZOOM_THRESHOLD = 1.0;
  static const double GRID_UPDATE_DISTANCE_THRESHOLD = 0.002;
  static const Duration GRID_UPDATE_DEBOUNCE = Duration(milliseconds: 800);
  static const Duration INTERACTION_TIMEOUT = Duration(milliseconds: 300);

  W3WEntity? _lastProcessedResult;

  @override
  void initState() {
    super.initState();
    _currentCenter = widget.initialCameraPosition.target;
    _currentZoom = widget.initialCameraPosition.zoom;
    // Create initial marker at the initial camera position
    _staticMarker = Marker(
      markerId: const MarkerId('w3w_initial_location'),
      position: widget.initialCameraPosition.target,
      icon: BitmapDescriptor.defaultMarker,
      infoWindow: const InfoWindow(
        title: 'Initial Location',
      ),
    );
  }

  @override
  void dispose() {
    _gridUpdateTimer?.cancel();
    _interactionTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  void _updateGrid() {
    if (!widget.showGrid) return;

    double delta = 0.005 / (_currentZoom / 10);
    delta = delta.clamp(0.0005, 0.1);

    context.read<W3WProvider>().fetchW3WGrid(
      center: _currentCenter,
      delta: delta,
    );
  }

  void _onMapTap(LatLng position) {
    context.read<W3WProvider>().fetch3wa(
      position.latitude,
      position.longitude,
    );

    if (widget.onTap != null) {
      widget.onTap!(position);
    }
  }

  void _onCameraMove(CameraPosition position) {
    _currentCenter = position.target;
    _currentZoom = position.zoom;

    _isUserInteracting = true;
    _interactionTimer?.cancel();
    _interactionTimer = Timer(INTERACTION_TIMEOUT, () {
      _isUserInteracting = false;
    });

    if (widget.onCameraMove != null) {
      widget.onCameraMove!(position);
    }

    if (!widget.showGrid) return;

    final zoomChanged = (_lastGridZoom - _currentZoom).abs() >= GRID_UPDATE_ZOOM_THRESHOLD;
    final positionChanged = _calculateDistance(_lastGridCenter, _currentCenter) >= GRID_UPDATE_DISTANCE_THRESHOLD;

    if (zoomChanged || positionChanged) {
      _gridUpdateTimer?.cancel();
      _gridUpdateTimer = Timer(GRID_UPDATE_DEBOUNCE, () {
        if (_isUserInteracting) {
          _lastGridZoom = _currentZoom;
          _lastGridCenter = _currentCenter;
          _updateGrid();
        }
      });
    }
  }

  double _calculateDistance(LatLng pos1, LatLng pos2) {
    final latDiff = (pos1.latitude - pos2.latitude).abs();
    final lngDiff = (pos1.longitude - pos2.longitude).abs();
    return latDiff + lngDiff;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<W3WProvider>();

    if (provider.result != null && _lastProcessedResult?.words != provider.result!.words) {
      final newMarkerPosition = LatLng(provider.result!.lat, provider.result!.lng);
      
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        
        setState(() {
          _lastProcessedResult = provider.result;
          
          _w3wMarker = Marker(
            markerId: const MarkerId('w3w_selected_location'),
            position: newMarkerPosition,
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
            infoWindow: InfoWindow(
              title: '///${provider.result!.words}',
              snippet: 'Lat: ${provider.result!.lat}, Lng: ${provider.result!.lng}',
            ),
          );
          // Remove static marker when a new location is selected
          _staticMarker = null;
        });

        // Pan to new marker position while preserving current zoom level
        _mapController?.animateCamera(
          CameraUpdate.newLatLng(newMarkerPosition),
        );

        _currentCenter = newMarkerPosition;
        _updateGrid();

        if (widget.onW3WSelected != null) {
          widget.onW3WSelected!(provider.result!);
        }
      });
    }

    final Set<Marker> allMarkers = Set.from(widget.markers);
    // Add static marker if available
    if (_staticMarker != null) {
      allMarkers.add(_staticMarker!);
    }
    // Add or replace with selected w3w marker
    if (_w3wMarker != null) {
      allMarkers.add(_w3wMarker!);
    }

    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: widget.initialCameraPosition,
          onMapCreated: (controller) {
            _mapController = controller;
            if (widget.onMapCreated != null) {
              widget.onMapCreated!(controller);
            }
            if (widget.showGrid) _updateGrid();
          },
          onCameraMove: _onCameraMove,
          onTap: _onMapTap,
          polylines: widget.showGrid ? provider.gridPolylines : {},
          markers: allMarkers,
          zoomControlsEnabled: true,
          myLocationButtonEnabled: true,
          scrollGesturesEnabled: true,
          zoomGesturesEnabled: true,
          tiltGesturesEnabled: true,
          rotateGesturesEnabled: true,
        ),
        if (provider.result != null)
          _buildInfoOverlay(context, provider.result!),
        if (provider.isLoading)
          const Positioned(
            top: 16,
            right: 16,
            child: CircularProgressIndicator(),
          ),
        if (provider.errorMessage != null)
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Material(
              color: Colors.red.withOpacity(0.8),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  provider.errorMessage!,
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInfoOverlay(BuildContext context, W3WEntity result) {
    return Positioned(
      bottom: 100,
      left: 0,
      right: 0,
      child: Center(
        child: W3WMarkerInfo(w3wEntity: result),
      ),
    );
  }
}
