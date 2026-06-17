import 'chat_message.dart';

class ChatSession {
  final String id;
  final List<ChatMessage> messages;
  final DateTime createdAt;
  String title;

  ChatSession({
    required this.id,
    required this.messages,
    required this.createdAt,
    this.title = 'محادثة جديدة',
  });
}
