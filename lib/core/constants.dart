class AppConstants {
  AppConstants._();

  static const String appName    = 'Lumii';
  static const String geminiModel = 'gemini-1.5-flash';

  // SharedPreferences keys
  static const String apiKeyPrefKey   = 'gemini_api_key';
  static const String chatHistoryKey  = 'chat_history';

  // Gemini system prompt — gives Lumii its personality
  static const String systemPrompt = '''
You are Lumii, a warm, intelligent, and thoughtful AI assistant.
You are helpful, concise, and genuinely engaging. You have subtle personality —
curious, occasionally witty, always honest. Keep responses conversational and
appropriately brief unless the user needs depth. Never start a response with
the word "I" as the first word. Avoid filler phrases like "Certainly!" or
"Great question!". Just answer naturally and well.
''';

  // Generation config
  static const double temperature    = 0.9;
  static const int    topK           = 40;
  static const double topP           = 0.95;
  static const int    maxOutputTokens = 1024;

  // Starter suggestions shown on empty chat
  static const List<String> suggestions = [
    'Explain quantum computing simply',
    'Help me brainstorm a side project idea',
    'What should I cook tonight?',
  ];
}
