library w3w_google_maps;

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'src/data/datasources/w3w_remote_datasource.dart';
import 'src/data/repositories/w3w_repository_impl.dart';
import 'src/domain/usecases/convert_to_3wa.dart';
import 'src/domain/usecases/get_grid_section.dart';
import 'src/domain/usecases/convert_to_coordinates.dart';
import 'src/presentation/provider/w3w_provider.dart';

export 'src/domain/entities/w3w_entity.dart';
export 'src/domain/usecases/convert_to_3wa.dart';
export 'src/domain/usecases/convert_to_coordinates.dart';
export 'src/domain/usecases/get_grid_section.dart';
export 'src/core/exceptions.dart';
export 'src/presentation/widgets/w3w_marker_info.dart';
export 'src/presentation/widgets/w3w_google_map.dart';
export 'src/presentation/provider/w3w_provider.dart';
export 'src/presentation/utils/w3w_grid_converter.dart';

/// The main entry point for the W3W Google Maps package.
class W3WGoogleMaps {
  /// Initializes the W3W services and provides them via [ChangeNotifierProvider].
  ///
  /// [w3wApiKey] is your What3Words API key.
  /// [child] is the widget that will have access to the [W3WProvider].
  /// [httpClient] is an optional custom HTTP client.
  static Widget provider({
    required String w3wApiKey,
    required Widget child,
    http.Client? httpClient,
  }) {
    final client = httpClient ?? http.Client();
    final dataSource = W3WRemoteDataSource(client, w3wApiKey);
    final repository = W3WRepositoryImpl(dataSource);
    
    final convertTo3wa = ConvertTo3wa(repository);
    final getGridSection = GetGridSection(repository);
    final convertToCoordinates = ConvertToCoordinates(repository);

    return ChangeNotifierProvider(
      create: (_) => W3WProvider(convertTo3wa, getGridSection, convertToCoordinates),
      child: child,
    );
  }
}
