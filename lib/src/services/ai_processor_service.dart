import 'package:ai_parser_test/src/config/constants.dart';
import 'package:ai_parser_test/src/config/promts.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AiProcessorService {
  final ParserConfig _config;
  late final GenerativeModel _model;

  AiProcessorService(this._config) {
    _model = GenerativeModel(
      model: _config.modelName,
      apiKey: _config.apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
      ),
    );
  }

  Future<String?> extractPromocodes({
    required String storeName, 
    required String rawData,
  }) async {
    final prompt = AiPrompts.extractPromoPrompt(storeName, rawData);
    
    final response = await _model.generateContent([Content.text(prompt)]);
    return response.text;
  }
}