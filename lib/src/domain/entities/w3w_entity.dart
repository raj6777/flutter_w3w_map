class W3WEntity {
  final String words;
  final double lat;
  final double lng;
  final String? country;
  final String? area;
  final String? language;
  final String? city;
  final String? state;
  final String? address;

  W3WEntity({
    required this.words,
    required this.lat,
    required this.lng,
    this.country,
    this.area,
    this.language,
    this.city,
    this.state,
    this.address,
  });

  /// Returns formatted address with all available information
  String getFormattedAddress() {
    StringBuffer buffer = StringBuffer(words);
    if (area != null && area!.isNotEmpty) {
      buffer.write('\n$area');
    }
    if (country != null && country!.isNotEmpty) {
      buffer.write(', $country');
    }
    return buffer.toString();
  }

  /// Returns detailed location info
  String getDetailedLocation() {
    List<String> parts = [];
    if (city != null && city!.isNotEmpty) parts.add(city!);
    if (state != null && state!.isNotEmpty) parts.add(state!);
    if (country != null && country!.isNotEmpty) parts.add(country!);
    return parts.join(', ');
  }

  /// Returns coordinates as formatted string
  String getCoordinatesString() {
    return '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
  }
}
