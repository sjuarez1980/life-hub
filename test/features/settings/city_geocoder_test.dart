import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:life_hub/features/settings/data/city_geocoder.dart';
import 'package:life_hub/features/settings/domain/settings_options.dart';

void main() {
  test('asks Open-Meteo with only the city name and reads the matches', () async {
    late Uri asked;
    final geocoder = CityGeocoder(
      MockClient((request) async {
        asked = request.url;
        return http.Response(
          jsonEncode({
            'results': [
              {
                'name': 'Denver',
                'admin1': 'Colorado',
                'country': 'United States',
                'latitude': 39.73915,
                'longitude': -104.9847,
              },
              {'name': 'Broken'}, // No coordinates: skipped.
            ],
          }),
          200,
        );
      }),
    );
    final results = await geocoder.search('  Denver ');
    expect(asked.host, CityGeocoder.host);
    expect(asked.path, '/v1/search');
    expect(asked.queryParameters, {
      'name': 'Denver',
      'count': '5',
      'language': 'en',
      'format': 'json',
    });
    expect(results, hasLength(1));
    expect(results.single.label, 'Denver, Colorado, United States');
    expect(
      results.single.toWeatherCity(),
      const WeatherCity('Denver, Colorado, United States', 39.73915, -104.9847),
    );
  });

  test('no matches is an empty list', () async {
    final geocoder = CityGeocoder(MockClient((_) async => http.Response('{}', 200)));
    expect(await geocoder.search('Nowhereville'), isEmpty);
  });

  test('fewer than two letters does not search', () async {
    var calls = 0;
    final geocoder = CityGeocoder(
      MockClient((_) async {
        calls++;
        return http.Response('{}', 200);
      }),
    );
    expect(await geocoder.search('D'), isEmpty);
    expect(calls, 0);
  });

  test('offline or a failing service says so', () async {
    final offline = CityGeocoder(MockClient((_) => throw http.ClientException('offline')));
    await expectLater(offline.search('Denver'), throwsA(isA<CitySearchFailed>()));
    final failing = CityGeocoder(MockClient((_) async => http.Response('oops', 500)));
    await expectLater(failing.search('Denver'), throwsA(isA<CitySearchFailed>()));
  });
}
