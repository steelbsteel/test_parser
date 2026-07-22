import 'dart:io';
import 'package:ai_parser_test/src/config/constants.dart';
import 'package:ai_parser_test/src/pipeline/promo_parser_pipeline.dart';

void main() async {
  final apiKey = Platform.environment['GEMINI_API_KEY'] ?? 
      'AQ.Ab8RN6JRKfw4xs-tEBwgDBMUV70pr2ybkOBpRLHY8juHLUeb3Q';

  final config = ParserConfig(
    apiKey: apiKey,
    maxLinksToProcess: 6, 
  );

  final pipeline = PromoParserPipeline(config: config);
  
  print('Запуск ИИ-агента по сбору бонусов CS2...');
  await pipeline.run("сайты для открытия кейсов кс2");
}