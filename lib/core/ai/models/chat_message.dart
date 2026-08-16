import 'diff_action.dart';

enum MessageRole {
  user,
  assistant,
  system,
  tool,
}

class ChatMessage {
  final String id;
  final MessageRole role;
  final String content;
  final DateTime timestamp;
  final List<DiffAction>? suggestedActions;
  final String? toolCallId;
  final String? toolName;
  final bool isError;

  ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
    this.suggestedActions,
    this.toolCallId,
    this.toolName,
    this.isError = false,
  });

  Map<String, dynamic> toOpenAIMap() {
    return {
      'role': role.name,
      'content': content,
      if (toolCallId != null) 'tool_call_id': toolCallId,
      if (toolName != null) 'name': toolName,
    };
  }
}
