import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article_model.dart';

class NewsService {
  // 🔑 Replace with your NewsAPI.org key
  static const _apiKey  = '2e72bf5e380c4bdb88f899e68d90000c';
  static const _baseUrl = 'https://newsapi.org/v2';

  Future<List<ArticleModel>> fetchByCategory(String category) async {
    final uri = Uri.parse(
      '$_baseUrl/top-headlines?category=$category&language=en&pageSize=20&apiKey=$_apiKey',
    );
    final res = await http.get(uri);
    if (res.statusCode != 200) throw Exception('News API error: ${res.statusCode}');
    final list = (jsonDecode(res.body)['articles'] as List)
        .where((a) => a['title'] != null && a['description'] != null)
        .map((a) => ArticleModel.fromJson(a, category))
        .toList();
    return list;
  }

  Future<List<ArticleModel>> fetchByDate(String category, DateTime date) async {
    final from = '${date.year}-${date.month.toString().padLeft(2,'0')}-${date.day.toString().padLeft(2,'0')}';
    final uri = Uri.parse(
      '$_baseUrl/everything?q=$category&from=$from&sortBy=publishedAt&language=en&pageSize=20&apiKey=$_apiKey',
    );
    final res = await http.get(uri);
    if (res.statusCode != 200) throw Exception('News API error: ${res.statusCode}');
    final list = (jsonDecode(res.body)['articles'] as List)
        .where((a) => a['title'] != null && a['description'] != null)
        .map((a) => ArticleModel.fromJson(a, category))
        .toList();
    return list;
  }
}