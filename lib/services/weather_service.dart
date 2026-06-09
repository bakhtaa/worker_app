import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static const String _apiKey  = 'd2b7baf854e5e73bd6ce3fd331e9e3f9';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<Weather> getWeatherByCity(String city) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/weather?q=$city&appid=$_apiKey&units=metric&lang=fr',
      );

      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return Weather.fromJson(json);
      } else if (response.statusCode == 404) {
        throw Exception('Ville introuvable. Vérifiez le nom.');
      } else if (response.statusCode == 401) {
        throw Exception('Clé API invalide.');
      } else {
        throw Exception('Erreur serveur (${response.statusCode}).');
      }
    } on http.ClientException {
      throw Exception('Pas de connexion internet.');
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai dépassé. Réessayez.');
      }
      rethrow;
    }
  }

  Future<List<ForecastDay>> getForecastByCity(String city) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/forecast?q=$city&appid=$_apiKey&units=metric&lang=fr&cnt=24',
      );

      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final json     = jsonDecode(response.body);
        final List list = json['list'];

        // Grouper par jour — prendre 1 entrée par jour
        final Map<String, ForecastDay> byDay = {};
        for (final item in list) {
          final dt    = DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000);
          final key   = '${dt.year}-${dt.month}-${dt.day}';
          if (!byDay.containsKey(key)) {
            byDay[key] = ForecastDay(
              date:        dt,
              minTemp:     (item['main']['temp_min'] as num).toDouble(),
              maxTemp:     (item['main']['temp_max'] as num).toDouble(),
              description: item['weather'][0]['description'],
              icon:        item['weather'][0]['icon'],
            );
          }
        }
        return byDay.values.take(5).toList();
      } else {
        throw Exception('Erreur prévisions (${response.statusCode}).');
      }
    } on http.ClientException {
      throw Exception('Pas de connexion internet.');
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai dépassé. Réessayez.');
      }
      rethrow;
    }
  }
}