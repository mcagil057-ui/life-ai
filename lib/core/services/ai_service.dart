import '../models/chat_message.dart';

/// UI-facing contract for assistant replies. Implementations can change without
/// changing chat widgets.
abstract interface class AiService {
  Future<String> reply({
    required List<ChatMessage> history,
    required String userMessage,
  });
}
