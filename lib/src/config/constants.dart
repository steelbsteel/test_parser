class ParserConfig {
  static const String searchEngineUrl = 'https://html.duckduckgo.com/html/';
  static const String userAgent = 
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';

  final String apiKey;
  final String modelName;
  final int maxLinksToProcess;
  final int maxCharsPerSite;
  final Duration networkTimeout;

  ParserConfig({
    required this.apiKey,
    this.modelName = 'models/gemini-3.1-flash-lite',
    this.maxLinksToProcess = 6,
    this.maxCharsPerSite = 5000,
    this.networkTimeout = const Duration(seconds: 5),
  });
}