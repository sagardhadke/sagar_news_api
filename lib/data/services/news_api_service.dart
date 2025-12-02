import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/api_constants.dart';
import '../models/news_model.dart';

class NewsApiService {
  final http.Client _client;

  NewsApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Articles>> fetchTopHeadlines({String? country}) async {
    final String url =
        '${ApiConstants.baseUrl}/top-headlines?country=${country ?? ApiConstants.defaultCountry}&apiKey=${ApiConstants.apiKey}';

    debugPrint('[TopHeadlines] Request URL: $url');

    try {
      final response = await _client.get(Uri.parse(url));

      debugPrint('[TopHeadlines] Status code: ${response.statusCode}');
      final bodyPreview = response.body.length > 200
          ? response.body.substring(0, 200)
          : response.body;
      debugPrint('[TopHeadlines] Response body (preview): $bodyPreview');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData =
            jsonDecode(response.body) as Map<String, dynamic>;
        final articleWrapper = Article.fromJson(jsonData);

        debugPrint(
            '[TopHeadlines] totalResults: ${articleWrapper.totalResults}');

        return articleWrapper.articles ?? <Articles>[];
      } else {
        throw Exception(
            'TopHeadlines failed with status: ${response.statusCode}');
      }
    } catch (e, stack) {
      debugPrint('[TopHeadlines] ERROR: $e');
      debugPrint(stack.toString());
      rethrow;
    }
  }

  Future<List<Articles>> fetchEverything({String? query}) async {
    final String finalQuery =
        (query == null || query.trim().isEmpty) ? ApiConstants.defaultQuery : query.trim();

    final String url =
        '${ApiConstants.baseUrl}/everything?q=${Uri.encodeQueryComponent(finalQuery)}&sortBy=publishedAt&language=en&apiKey=${ApiConstants.apiKey}';

    debugPrint('[Everything] Request URL: $url');

    try {
      final response = await _client.get(Uri.parse(url));

      debugPrint('[Everything] Status code: ${response.statusCode}');
      final bodyPreview = response.body.length > 200
          ? response.body.substring(0, 200)
          : response.body;
      debugPrint('[Everything] Response body (preview): $bodyPreview');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData =
            jsonDecode(response.body) as Map<String, dynamic>;
        final articleWrapper = Article.fromJson(jsonData);

        debugPrint(
            '[Everything] totalResults: ${articleWrapper.totalResults}');

        return articleWrapper.articles ?? <Articles>[];
      } else {
        throw Exception(
            'Everything failed with status: ${response.statusCode}');
      }
    } catch (e, stack) {
      debugPrint('[Everything] ERROR: $e');
      debugPrint(stack.toString());
      rethrow;
    }
  }
}
