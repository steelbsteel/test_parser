import 'dart:io';
import 'package:ai_parser_test/src/config/constants.dart';
import 'package:ai_parser_test/src/pipeline/promo_parser_pipeline.dart';

void main() async {
  String? apiKey = Platform.environment['GEMINI_API_KEY'];

  if (apiKey == null || apiKey.isEmpty) {
    final envFile = File('.env');
    if (await envFile.exists()) {
      final lines = await envFile.readAsLines();
      for (final line in lines) {
        final trimmedLine = line.trim();
        if (trimmedLine.startsWith('GEMINI_API_KEY=')) {
          apiKey = trimmedLine.split('=').skip(1).join('=').trim();
          break;
        }
      }
    }
  }

  if (apiKey == null || apiKey.isEmpty) {
    stderr.writeln('Ошибка: Токен GEMINI_API_KEY не найден ни в системе, ни в файле .env');
    exit(1);
  }

  final config = ParserConfig(apiKey: apiKey, maxLinksToProcess: 6);
  final pipeline = PromoParserPipeline(config: config);

  await pipeline.run("сайты для открытия кейсов кс2");
}