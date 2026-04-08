import 'dart:convert';

enum MessageRole { user, assistant, error }

class Message {
  final String      id;
  final String      content;
  final MessageRole role;
  final DateTime    timestamp;
  /// True while the AI is still streaming tokens into this bubble.
  final bool        isStreaming;

  const Message({
    required this.id,
    required this.content,
    required this.role,
    required this.timestamp,
    this.isStreaming = false,
  });

  Message copyWith({
    String?      id,
    String?      content,
    MessageRole? role,
    DateTime?    timestamp,
    bool?        isStreaming,
  }) =>
      Message(
        id:          id          ?? this.id,
        content:     content     ?? this.content,
        role:        role        ?? this.role,
        timestamp:   timestamp   ?? this.timestamp,
        isStreaming: isStreaming  ?? this.isStreaming,
      );

  // ── Serialisation ────────────────────────────────────────
  Map<String, dynamic> toJson() => {
        'id':        id,
        'content':   content,
        'role':      role.name,
        'timestamp': timestamp.toIso8601String(),
      };

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id:        json['id']    as String,
        content:   json['content'] as String,
        role:      MessageRole.values.firstWhere((e) => e.name == json['role']),
        timestamp: DateTime.parse(json['timestamp'] as String),
      );

  static String encodeList(List<Message> messages) =>
      jsonEncode(messages.map((m) => m.toJson()).toList());

  static List<Message> decodeList(String raw) {
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Message.fromJson(e as Map<String, dynamic>)).toList();
  }
}
