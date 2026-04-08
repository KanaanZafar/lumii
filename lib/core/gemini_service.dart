import 'package:google_generative_ai/google_generative_ai.dart';
import 'constants.dart';

/// Thin wrapper around the Gemini SDK.
/// Keeps a single [ChatSession] per lifecycle so conversation context is
/// maintained across messages.
class GeminiService {
  GenerativeModel? _model;
  ChatSession?     _session;
  String?          _activeKey;

  bool get isReady => _model != null && _session != null;

  /// Initialises (or re-initialises) the model if the API key changed.
  void init(String apiKey) {
    if (apiKey == _activeKey && isReady) return;

    _activeKey = apiKey;
    _model = GenerativeModel(
      model: AppConstants.geminiModel,
      apiKey: apiKey,
      systemInstruction: Content.system(AppConstants.systemPrompt),
      generationConfig: GenerationConfig(
        temperature: AppConstants.temperature,
        topK: AppConstants.topK,
        topP: AppConstants.topP,
        maxOutputTokens: AppConstants.maxOutputTokens,
      ),
    );
    _session = _model!.startChat();
  }

  /// Resets the chat session while keeping the same model / API key.
  void resetSession() {
    if (_model != null) {
      _session = _model!.startChat();
    }
  }

  /// Sends [message] and yields text chunks as they stream in.
  Stream<String> sendStream(String message) async* {
    if (_session == null) {
      throw Exception(
        'Gemini not initialised. Please add your API key in Settings.',
      );
    }

    try {
      final responseStream = _session!.sendMessageStream(Content.text(message));

      await for (final chunk in responseStream) {
        final text = chunk.text;
        if (text != null && text.isNotEmpty) {
          yield text;
        }
      }
    } on GenerativeAIException catch (e) {
      throw Exception('Gemini error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
}
