import 'package:flutter/material.dart';
import 'package:weather_app/domain/json_conventors/coord.dart';
// hide the nested Coord class from weather_data to prevent name conflicts
import 'package:weather_app/domain/json_conventors/weather_data.dart'
    hide Coord;

import '../api/api.dart';

class WeatherProvider extends ChangeNotifier {
  Coord? _coords;
  Coord? get coords => _coords;

  Current? _current;
  Current? get current => _current;

  WeatherData? _weatherData;
  WeatherData? get weatherData => _weatherData;
  set weatherData(WeatherData? value) {
    _weatherData = value;
    _current = value?.current;
    print(
      'Weather data updated for city: ${value?.cityName}',
    ); // Debug: print city name
    notifyListeners();
  }

  TextEditingController searchController = TextEditingController();
  Future<WeatherData?> setUp({String? cityName}) async {
    // if a city name is supplied use it directly; otherwise resolve coords
    // first so we have something to fall back on.
    if (cityName != null && cityName.isNotEmpty) {
      weatherData = await Api.getWeatherData(cityName: cityName);
    } else {
      _coords = await Api.getCoords(cityName: 'Tashkent');
      weatherData = await Api.getWeatherData(coords: _coords);
    }
    return weatherData;
  }
}
