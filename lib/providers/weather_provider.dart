import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _service = WeatherService();

  Weather?       _weather;
  List<ForecastDay> _forecast = [];
  bool           _isLoading   = false;
  String?        _errorMsg;
  String         _city        = 'Sfax';

  Weather?          get weather   => _weather;
  List<ForecastDay> get forecast  => _forecast;
  bool              get isLoading => _isLoading;
  String?           get errorMsg  => _errorMsg;
  String            get city      => _city;

  Future<void> fetchWeather(String city) async {
    _isLoading = true;
    _errorMsg  = null;
    _city      = city;
    notifyListeners();

    try {
      _weather  = await _service.getWeatherByCity(city);
      _forecast = await _service.getForecastByCity(city);
    } catch (e) {
      _errorMsg = e.toString().replaceAll('Exception: ', '');
      _weather  = null;
      _forecast = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}