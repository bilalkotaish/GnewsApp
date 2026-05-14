import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/articles.dart';

class ApiService {
  static const String _apiKey = 'd311550ad133a7db0579e28f7f8d80ff';
  static const String _baseUrl = 'https://gnews.io/api/v4';

  Future<List<NewsArticle>> fetchTopHeadlines({int max = 10}) async {
    final url = Uri.parse(
      '$_baseUrl/top-headlines?category=general&max=$max&apikey=$_apiKey',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List articles = data['articles'];
        return articles.map((json) => NewsArticle.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load news');
      }
    } catch (e) {
      throw Exception('Error fetching news: $e');
    }
  }

  Future<List<NewsArticle>> searchNews(String query, {int max = 10}) async {
    if (query.isEmpty) return [];

    final url = Uri.parse('$_baseUrl/search?q=$query&max=$max&apikey=$_apiKey');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List articles = data['articles'];
        return articles.map((json) => NewsArticle.fromJson(json)).toList();
      } else {
        throw Exception('Failed to search news');
      }
    } catch (e) {
      throw Exception('Error searching news: $e');
    }
  }
}
