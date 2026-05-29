enum MessageRole { user, assistant }

class ChatMessageModel {
  ChatMessageModel({
    required this.id,
    required this.content,
    required this.role,
    required this.timestamp,
  });

  final String id;
  final String content;
  final MessageRole role;
  final DateTime timestamp;
}
