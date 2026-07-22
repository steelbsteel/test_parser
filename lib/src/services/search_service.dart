import 'package:dio/dio.dart';
import 'package:html/parser.dart' as html_parser;
import '../config/constants.dart';

class SearchService {
  final Dio _dio;

  SearchService(this._dio);

  Future<List<String>> fetchTargetLinks(String query) async {
    try {
      final response = await _dio.get(
        ParserConfig.searchEngineUrl,
        queryParameters: {'q': query},
      );

      if (response.statusCode != 200) return [];

      final document = html_parser.parse(response.data);
      final links = <String>[];
      final elements = document.querySelectorAll('a.result__url');

      for (final element in elements) {
        final href = element.attributes['href'];
        if (href != null && href.contains('uddg=')) {
          final uri = Uri.parse('https:$href');
          final actualUrl = uri.queryParameters['uddg'];
          if (actualUrl != null && !links.contains(actualUrl)) {
            links.add(actualUrl);
          }
        }
      }
      return links;
    } catch (e) {
      print('[Ошибка Поиска]: Не удалось собрать ссылки: $e');
      return [];
    }
  }
}