import 'package:flutter/material.dart';
import '../../domain/entities/w3w_entity.dart';

class W3WMarkerInfo extends StatelessWidget {
  final W3WEntity w3wEntity;

  const W3WMarkerInfo({super.key, required this.w3wEntity});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        '///${w3wEntity.words}',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Colors.black,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// Custom marker with W3W info overlay
class W3WCustomMarker extends StatelessWidget {
  final W3WEntity w3wEntity;

  const W3WCustomMarker({super.key, required this.w3wEntity});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        // Info card directly above marker pin
        Positioned(
          bottom: 40, // Always above the marker pin
          child: W3WMarkerInfo(w3wEntity: w3wEntity),
        ),

        // Marker pin
        const Icon(
          Icons.location_pin,
          color: Colors.blue,
          size: 40,
        ),
      ],
    );
  }
}
