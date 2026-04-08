import 'dart:io';
import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:weather_app/domain/json_conventors/coord.dart';
// avoid duplicate Coord class from WeatherData
import 'package:weather_app/domain/json_conventors/weather_data.dart'
    hide Coord;

abstract class Api {
  static final _client = HttpClient();
  static const scheme = 'https';
  static const host = 'api.openweathermap.org';
  static final apiKey = dotenv.get('API_KEY');

  static Future<Coord> getCoords({String cityName = 'Tashkent'}) async {
    const path = 'data/2.5/weather';
    Uri url = Uri(
      scheme: scheme,
      host: host,
      path: path,
      queryParameters: {
        'q': cityName,
        'appid': apiKey,
        'units': 'metric', // ✅ ADD THIS
      },
    );

    try {
      final data = await _jsonRequest(url);
      final coords = Coord.fromJson(data);
      return coords;
    } catch (e) {
      print('Error fetching coordinates: $e');
      rethrow;
    }
  }

  /// Fetch weather data either by geographic coordinates or by city name.
  static Future<WeatherData> getWeatherData({
    Coord? coords,
    String? cityName,
  }) async {
    const weatherPath = 'data/2.5/weather';

    final query = <String, String>{
      'appid': apiKey,
      'units': 'metric', // ✅ ADD THIS
    };

    if (cityName != null && cityName.isNotEmpty) {
      query['q'] = cityName;
    } else {
      final latitude = coords?.lat ?? '41.2995';
      final longitude = coords?.lon ?? '69.2401';
      query['lat'] = latitude.toString();
      query['lon'] = longitude.toString();
    }

    final url = Uri(
      scheme: scheme,
      host: host,
      path: weatherPath,
      queryParameters: query,
    );

    try {
      final data = await _jsonRequest(url);
      print('API Response: $data');
      final weatherData = WeatherData.fromJson(data);

      if ((weatherData.cityName == null || weatherData.cityName!.isEmpty) &&
          cityName != null) {
        weatherData.cityName = cityName;
      }

      return weatherData;
    } catch (e) {
      print('Error fetching weather data: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> _jsonRequest(Uri url) async {
    try {
      final request = await _client.getUrl(url);
      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );

      final json = await response.transform(utf8.decoder).toList();
      final jsonString = json.join();
      final data = jsonDecode(jsonString) as Map<String, dynamic>;

      return data;
    } catch (e) {
      print('JSON Request Error: $e');
      rethrow;
    }
  }
}
