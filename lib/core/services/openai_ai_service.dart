import '../models/chat_message.dart';
import 'ai_service.dart';

/// Reserved integration point for a future trusted backend.
///
/// A production API key must never be stored in this client-side web app.
class OpenAiAiService implements AiService {
  const OpenAiAiService();

  @override
  Future<String> reply({
    required List<ChatMessage> history,
    required String userMessage,
  }) {
    throw UnimplementedError(
      'OpenAI bağlantısı henüz yapılandırılmadı. Güvenli bir backend gerekir.',
    );
  }
}
