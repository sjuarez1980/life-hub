import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:life_hub/features/settings/domain/settings_options.dart';

/// One place a city search found.
class CityMatch {
  const CityMatch({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.region,
    this.country,
  });

  final String name;
  final String? region;
  final String? country;
  final double latitude;
  final double longitude;

  /// "Denver, Colorado, United States".
  String get label =>
      [name, region, country].whereType<String>().where((s) => s.isNotEmpty).join(', ');

  /// What is saved: the label and the coordinates.
  WeatherCity toWeatherCity() => WeatherCity(label, latitude, longitude);
}

/// The city search could not be done (offline, or the service failed).
class CitySearchFailed implements Exception {
  const CitySearchFailed(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Finds cities by name with Open-Meteo's free geocoding service (no
/// account or key). Only the typed city name is sent.
class CityGeocoder {
  CityGeocoder(this._client);

  final http.Client _client;

  static const host = 'geocoding-api.open-meteo.com';

  /// Up to [count] places matching [name], best first. Empty for fewer
  /// than two letters.
  Future<List<CityMatch>> search(String name, {int count = 5}) async {
    final query = name.trim();
    if (query.length < 2) return const [];
    final uri = Uri.https(host, '/v1/search', {
      'name': query,
      'count': '$count',
      'language': 'en',
      'format': 'json',
    });
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 10));
    } on Object {
      throw const CitySearchFailed(
        "Couldn't reach the city search. Check the internet connection.",
      );
    }
    if (response.statusCode != 200) {
      throw const CitySearchFailed("The city search isn't working right now. Try again later.");
    }
    final body = jsonDecode(response.body);
    final results = body is Map<String, dynamic> ? body['results'] : null;
    if (results is! List) return const [];
    return [
      for (final r in results)
        if (r is Map<String, dynamic> &&
            r['name'] is String &&
            r['latitude'] is num &&
            r['longitude'] is num)
          CityMatch(
            name: r['name'] as String,
            region: r['admin1'] as String?,
            country: r['country'] as String?,
            latitude: (r['latitude'] as num).toDouble(),
            longitude: (r['longitude'] as num).toDouble(),
          ),
    ];
  }
}

/// The city search; tests give it a fake HTTP client.
final cityGeocoderProvider = Provider<CityGeocoder>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return CityGeocoder(client);
});
