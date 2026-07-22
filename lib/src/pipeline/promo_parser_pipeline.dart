import 'package:dio/dio.dart';
import '../config/constants.dart';
import '../services/ai_processor_service.dart';
import '../services/scraper_service.dart';
import '../services/search_service.dart';

class PromoParserPipeline {
  final ParserConfig config;
  late final SearchService _searchService;
  late final ScraperService _scraperService;
  late final AiProcessorService _aiService;

  PromoParserPipeline({required this.config}) {
    final dio = Dio(BaseOptions(
      connectTimeout: config.networkTimeout,
      receiveTimeout: config.networkTimeout,
      headers: {'User-Agent': ParserConfig.userAgent},
    ));

    _searchService = SearchService(dio);
    _scraperService = ScraperService(dio, config);
    _aiService = AiProcessorService(config);
  }

  Future<void> run(String storeName) async {
    final now = DateTime.now();
    final queryDateStr = '${_getMonthName(now.month)} ${now.year}';
    final searchQuery = 'актуальные промокоды $storeName $queryDateStr';

    print('1. Инициализация поиска: "$searchQuery"');
    final links = await _searchService.fetchTargetLinks(searchQuery);

    if (links.isEmpty) {
      print('Не удалось найти ссылки для анализа.');
      return;
    }

    print('Найдено сайтов: ${links.length}. Начинаем глубокий разбор (макс. лимит: ${config.maxLinksToProcess})...');

    final contentBuffer = StringBuffer();
    int processedCount = 0;

    for (final url in links) {
      if (processedCount >= config.maxLinksToProcess) break;
      
      final content = await _scraperService.getContent(url);
      if (content.isNotEmpty) {
        contentBuffer.writeln('=== ДАННЫЕ С САЙТА $url ===');
        contentBuffer.writeln(content);
        contentBuffer.writeln('===================================\n');
        processedCount++;
      }
    }

    if (contentBuffer.isEmpty) {
      print('Не удалось собрать текстовые данные с доступных сайтов.');
      return;
    }

    print('\n2. Анализ данных через ИИ (${config.modelName}). Извлекаем варианты...');
    final jsonResult = await _aiService.extractPromocodes(
      storeName: storeName,
      rawData: contentBuffer.toString(),
    );

    print('\n3. ИТОГОВЫЙ РЕЗУЛЬТАТ (JSON):');
    print(jsonResult ?? 'Ошибка: ИИ вернул пустой ответ.');
  }

  String _getMonthName(int month) {
    const months = [
      'январь', 'февраль', 'март', 'апрель', 'май', 'июнь',
      'июль', 'август', 'сентябрь', 'октябрь', 'ноябрь', 'декабрь'
    ];
    return months[month - 1];
  }
}