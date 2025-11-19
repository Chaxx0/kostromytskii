import 'dart:convert';
import 'package:http/http.dart' as http;

const String apiKey = 'cf22642cd8eef076dabc5a11adcd11db';
const String baseUrl = 'https://api.themoviedb.org/3';

class TMDBService {
  static const String baseImageUrl = 'https://image.tmdb.org/t/p/w500';

  Future<List<Map<String, dynamic>>> fetchGenres() async {
    final url = Uri.parse('$baseUrl/genre/movie/list?api_key=$apiKey&language=uk-UA');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return List<Map<String, dynamic>>.from(data['genres']);
      } else {
        throw Exception('Помилка завантаження жанрів. Статус: ${response.statusCode}');
      }
    } catch (e) {
      print('Помилка HTTP: $e');
      throw Exception('Не вдалося підключитися до TMDB. Перевірте API ключ.');
    }
  }

  Future<List<Map<String, dynamic>>> fetchMoviesByGenre(int genreId) async {
    final url = Uri.parse(
        '$baseUrl/discover/movie?api_key=$apiKey&language=uk-UA&sort_by=popularity.desc&with_genres=$genreId'
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      List<Map<String, dynamic>> results = List<Map<String, dynamic>>.from(data['results']);
      return results.take(10).toList();
    } else {
      throw Exception('Помилка завантаження фільмів. Статус: ${response.statusCode}');
    }
  }

  Future<List<String>> fetchExternalLinks(int movieId) async {
    final url = Uri.parse('$baseUrl/movie/$movieId/external_ids?api_key=$apiKey');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      List<String> links = [];

      if (data['imdb_id'] != null) {
        links.add('https://www.imdb.com/title/${data['imdb_id']}/');
      }

      links.add('https://www.themoviedb.org/movie/$movieId');

      return links;

    } else {
      return [];
    }
  }
}