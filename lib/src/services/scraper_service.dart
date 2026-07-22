import 'package:dio/dio.dart';
import 'package:html/parser.dart' as html_parser;
import '../config/constants.dart';

class ScraperService {
  final Dio _dio;
  final ParserConfig _config;

  ScraperService(this._dio, this._config);

  Future<String> getContent(String url) async {
    try {
      print('   -> Скачиваем контент: $url');
      final response = await _dio.get(url);
      if (response.statusCode != 200) return '';

      final document = html_parser.parse(response.data);

      final nodesToRemove = ['script', 'style', 'nav', 'footer', 'header', 'noscript'];
      for (final tag in nodesToRemove) {
        document.querySelectorAll(tag).forEach((e) => e.remove());
      }

      final cleanText = document.body?.text.replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';

      return cleanText.length > _config.maxCharsPerSite
          ? cleanText.substring(0, _config.maxCharsPerSite)
          : cleanText;
    } catch (e) {
      print('   [!] Пропущен сайт (блокировка или таймаут): $url');
      return '';
    }
  }
}