import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/unsplash_photo_model.dart';

class UnsplashService {
  static const String _accessKey = 'XLBstYfv8rWvA480DY5V-a8UYvDUDYiSPYc_2jRP3Y4';
  static const String _baseUrl   = 'https://api.unsplash.com';

  Future<List<UnsplashPhoto>> searchPhotos(String query, {int page = 1}) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/search/photos?query=$query&page=$page&per_page=20&orientation=landscape',
      );

      final response = await http.get(
        uri,
        headers: {'Authorization': 'Client-ID $_accessKey'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data    = jsonDecode(response.body);
        final results = data['results'] as List;
        return results.map((e) => UnsplashPhoto.fromJson(e)).toList();
      } else if (response.statusCode == 401) {
        throw Exception('Clé API Unsplash invalide.');
      } else if (response.statusCode == 403) {
        throw Exception('Limite de requêtes atteinte.');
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

  Future<List<UnsplashPhoto>> getRandomPhotos({String topic = 'nature'}) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/photos/random?count=20&topics=$topic',
      );

      final response = await http.get(
        uri,
        headers: {'Authorization': 'Client-ID $_accessKey'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => UnsplashPhoto.fromJson(e)).toList();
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
}