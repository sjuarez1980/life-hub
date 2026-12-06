import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/features/settings/domain/settings_options.dart';
import 'package:material_ui/material_ui.dart';

/// What the weather is like now, as Open-Meteo reported it.
@immutable
class WeatherReport {
  const WeatherReport({
    required this.temperatureF,
    required this.code,
    required this.isDay,
    required this.updated,
  });

  /// Whole degrees Fahrenheit.
  final int temperatureF;

  /// The WMO weather code.
  final int code;
  final bool isDay;

  /// When it was fetched (this device's clock).
  final DateTime updated;

  WeatherCondition get condition => WeatherCondition.of(code, isDay: isDay);

  @override
  bool operator ==(Object other) =>
      other is WeatherReport &&
      other.temperatureF == temperatureF &&
      other.code == code &&
      other.isDay == isDay &&
      other.updated == updated;

  @override
  int get hashCode => Object.hash(temperatureF, code, isDay, updated);
}

/// A weather code in words, with an icon.
@immutable
class WeatherCondition {
  const WeatherCondition(this.label, this.icon);

  final String label;
  final IconData icon;

  /// The WMO weather codes Open-Meteo uses.
  static WeatherCondition of(int code, {bool isDay = true}) => switch (code) {
    0 => isDay
        ? const WeatherCondition('Sunny', Icons.wb_sunny_outlined)
        : const WeatherCondition('Clear', Icons.nightlight_outlined),
    1 => isDay
        ? const WeatherCondition('Mostly sunny', Icons.wb_sunny_outlined)
        : const WeatherCondition('Mostly clear', Icons.nightlight_outlined),
    2 => const WeatherCondition('Partly cloudy', Icons.wb_cloudy_outlined),
    3 => const WeatherCondition('Cloudy', Icons.cloud_outlined),
    45 || 48 => const WeatherCondition('Fog', Icons.dehaze),
    >= 51 && <= 57 => const WeatherCondition('Drizzle', Icons.grain),
    >= 61 && <= 67 => const WeatherCondition('Rain', Icons.water_drop_outlined),
    >= 71 && <= 77 => const WeatherCondition('Snow', Icons.ac_unit),
    >= 80 && <= 82 => const WeatherCondition('Showers', Icons.umbrella_outlined),
    85 || 86 => const WeatherCondition('Snow showers', Icons.ac_unit),
    >= 95 && <= 99 => const WeatherCondition('Thunderstorms', Icons.thunderstorm_outlined),
    _ => const WeatherCondition('Weather', Icons.cloud_outlined),
  };
}

/// The weather could not be fetched.
class WeatherUnavailable implements Exception {
  const WeatherUnavailable();
}

/// Current weather from Open-Meteo's free forecast service (no account or
/// key). Only the saved city's coordinates are sent.
class WeatherService {
  WeatherService(this._client, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final http.Client _client;
  final DateTime Function() _clock;

  static const host = 'api.open-meteo.com';

  Future<WeatherReport> current(WeatherCity city) async {
    final uri = Uri.https(host, '/v1/forecast', {
      'latitude': city.latitude.toStringAsFixed(4),
      'longitude': city.longitude.toStringAsFixed(4),
      'current': 'temperature_2m,weather_code,is_day',
      'temperature_unit': 'fahrenheit',
      'timezone': 'auto',
    });
    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) throw const WeatherUnavailable();
      final body = jsonDecode(response.body);
      final now = body is Map<String, dynamic> ? body['current'] : null;
      if (now is! Map<String, dynamic>) throw const WeatherUnavailable();
      final temperature = now['temperature_2m'];
      final code = now['weather_code'];
      if (temperature is! num || code is! num) throw const WeatherUnavailable();
      return WeatherReport(
        temperatureF: temperature.round(),
        code: code.toInt(),
        isDay: now['is_day'] != 0,
        updated: _clock(),
      );
    } on WeatherUnavailable {
      rethrow;
    } on Object {
      throw const WeatherUnavailable();
    }
  }
}

/// The weather service; tests give it a fake HTTP client.
final weatherServiceProvider = Provider<WeatherService>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return WeatherService(client, clock: ref.watch(clockProvider));
});

/// How often the weather is fetched again.
const weatherRefresh = Duration(minutes: 30);

/// The current weather for [city], fetched again every [weatherRefresh]
/// while the app runs.
final weatherProvider = FutureProvider.family<WeatherReport, WeatherCity>((ref, city) {
  final timer = Timer(weatherRefresh, ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return ref.watch(weatherServiceProvider).current(city);
});
