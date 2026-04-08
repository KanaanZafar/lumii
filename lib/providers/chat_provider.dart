import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../core/constants.dart';
import '../core/gemini_service.dart';
import '../models/message.dart';

// ── Singleton service ─────────────────────────────────────
final geminiServiceProvider = Provider<GeminiService>((_) => GeminiService());

// ── API key ───────────────────────────────────────────────
final apiKeyProvider =
    StateNotifierProvider<ApiKeyNotifier, String?>((ref) => ApiKeyNotifier());

class ApiKeyNotifier extends StateNotifier<String?> {
  ApiKeyNotifier() : super(null) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getString(AppConstants.apiKeyPrefKey);
  }

  Future<void> save(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.apiKeyPrefKey, key);
    state = key;
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.apiKeyPrefKey);
    state = null;
  }
}

// ── Chat state ────────────────────────────────────────────
class ChatState {
  final List<Message> messages;
  final bool          isLoading;
  final String?       error;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
  });

  ChatState copyWith({
    List<Message>? messages,
    bool?          isLoading,
    String?        error,
    bool           clearError = false,
  }) =>
      ChatState(
        messages:  messages  ?? this.messages,
        isLoading: isLoading ?? this.isLoading,
        error:     clearError ? null : (error ?? this.error),
      );
}

// ── Chat notifier ─────────────────────────────────────────
final chatProvider =
    StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(
    ref.watch(geminiServiceProvider),
    ref,
  );
});

class ChatNotifier extends StateNotifier<ChatState> {
  final GeminiService _gemini;
  final Ref           _ref;
  final _uuid = const Uuid();

  ChatNotifier(this._gemini, this._ref) : super(const ChatState()) {
    _loadHistory();
  }

  // ── History persistence ───────────────────────────────
  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(AppConstants.chatHistoryKey);
      if (raw != null) {
        final messages = Message.decodeList(raw);
        state = state.copyWith(messages: messages);
      }
    } catch (_) {
      // Silently ignore corrupt history
    }
  }

  Future<void> _persistHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final persisted = state.messages.where((m) => !m.isStreaming).toList();
    await prefs.setString(
      AppConstants.chatHistoryKey,
      Message.encodeList(persisted),
    );
  }

  // ── Send message ──────────────────────────────────────
  Future<void> send(String content) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;

    final apiKey = _ref.read(apiKeyProvider);
    if (apiKey == null || apiKey.isEmpty) {
      state = state.copyWith(
        error: 'No API key found. Please add your Gemini key in Settings.',
      );
      return;
    }

    _gemini.init(apiKey);

    // 1. Append user message
    final userMsg = Message(
      id:        _uuid.v4(),
      content:   trimmed,
      role:      MessageRole.user,
      timestamp: DateTime.now(),
    );

    // 2. Append streaming AI placeholder
    final aiId = _uuid.v4();
    final aiPlaceholder = Message(
      id:          aiId,
      content:     '',
      role:        MessageRole.assistant,
      timestamp:   DateTime.now(),
      isStreaming: true,
    );

    state = state.copyWith(
      messages:   [...state.messages, userMsg, aiPlaceholder],
      isLoading:  true,
      clearError: true,
    );

    try {
      final buffer = StringBuffer();

      await for (final chunk in _gemini.sendStream(trimmed)) {
        buffer.write(chunk);
        state = state.copyWith(
          messages: _updateMessage(
            aiId,
            content:     buffer.toString(),
            isStreaming: true,
          ),
        );
      }

      // 3. Finalise AI message
      state = state.copyWith(
        messages:  _updateMessage(aiId, isStreaming: false),
        isLoading: false,
      );

      await _persistHistory();
    } catch (e) {
      state = state.copyWith(
        messages: _updateMessage(
          aiId,
          content:     'Something went wrong. Check your API key and try again.',
          role:        MessageRole.error,
          isStreaming: false,
        ),
        isLoading: false,
        error:     e.toString(),
      );
    }
  }

  // ── Clear ─────────────────────────────────────────────
  Future<void> clearChat() async {
    _gemini.resetSession();
    state = const ChatState();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.chatHistoryKey);
  }

  // ── Helper ────────────────────────────────────────────
  List<Message> _updateMessage(
    String id, {
    String?      content,
    MessageRole? role,
    bool?        isStreaming,
  }) {
    return state.messages.map((m) {
      if (m.id != id) return m;
      return m.copyWith(
        content:     content,
        role:        role,
        isStreaming: isStreaming,
      );
    }).toList();
  }
}
