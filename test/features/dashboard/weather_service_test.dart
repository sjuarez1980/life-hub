import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:life_hub/features/dashboard/data/weather_service.dart';
import 'package:life_hub/features/settings/domain/settings_options.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const denver = WeatherCity('Denver, Colorado, United States', 39.7392358, -104.990251);
  final fetched = DateTime.utc(2026, 12, 5, 15, 30);

  WeatherService service(Future<http.Response> Function(http.Request) handler) =>
      WeatherService(MockClient(handler), clock: () => fetched);

  test('asks Open-Meteo for the city in Fahrenheit and reads the reply', () async {
    late Uri asked;
    final report = await service((request) async {
      asked = request.url;
      return http.Response(
        jsonEncode({
          'current': {'temperature_2m': 41.6, 'weather_code': 3, 'is_day': 1},
        }),
        200,
      );
    }).current(denver);

    expect(asked.host, WeatherService.host);
    expect(asked.path, '/v1/forecast');
    expect(asked.queryParameters, {
      'latitude': '39.7392',
      'longitude': '-104.9903',
      'current': 'temperature_2m,weather_code,is_day',
      'temperature_unit': 'fahrenheit',
      'timezone': 'auto',
    });
    // Only the coordinates go out, never the name.
    expect(asked.toString(), isNot(contains('Denver')));
    expect(report, WeatherReport(temperatureF: 42, code: 3, isDay: true, updated: fetched));
    expect(report.condition.label, 'Cloudy');
  });

  final bad = <(String, http.Response)>[
    ('a server error', http.Response('oops', 500)),
    ('a reply that is not JSON', http.Response('<html>', 200)),
    ('a reply without current weather', http.Response('{"hourly":{}}', 200)),
    (
      'a reply with text for numbers',
      http.Response('{"current":{"temperature_2m":"x","weather_code":1}}', 200),
    ),
  ];
  for (final (name, response) in bad) {
    test('$name is "unavailable"', () {
      expect(service((_) async => response).current(denver), throwsA(isA<WeatherUnavailable>()));
    });
  }

  test('no connection is "unavailable"', () {
    expect(
      service((_) => throw http.ClientException('offline')).current(denver),
      throwsA(isA<WeatherUnavailable>()),
    );
  });

  test('weather codes in words', () {
    expect(WeatherCondition.of(0).label, 'Sunny');
    expect(WeatherCondition.of(0, isDay: false).label, 'Clear');
    expect(WeatherCondition.of(0, isDay: false).icon, Icons.nightlight_outlined);
    expect(WeatherCondition.of(2).label, 'Partly cloudy');
    expect(WeatherCondition.of(48).label, 'Fog');
    expect(WeatherCondition.of(55).label, 'Drizzle');
    expect(WeatherCondition.of(63).label, 'Rain');
    expect(WeatherCondition.of(75).label, 'Snow');
    expect(WeatherCondition.of(81).label, 'Showers');
    expect(WeatherCondition.of(86).label, 'Snow showers');
    expect(WeatherCondition.of(95).label, 'Thunderstorms');
    expect(WeatherCondition.of(1234).label, 'Weather');
  });
}
