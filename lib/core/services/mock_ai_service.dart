import '../models/chat_message.dart';
import '../../modules/settings/app_settings.dart';
import 'ai_service.dart';

/// Local demo responses. This class does not connect to an AI provider.
class MockAiService implements AiService {
  const MockAiService({this.style = AiResponseStyle.balanced});

  final AiResponseStyle style;

  @override
  Future<String> reply({
    required List<ChatMessage> history,
    required String userMessage,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final text = userMessage.toLowerCase();

    final response = switch (true) {
      _ when text.contains('görev') || text.contains('plan') =>
        'Demo modundayız. İsteğini anladım: “$userMessage”. Gerçek AI ve görev kaydı bağlandığında bunu bir plana dönüştürebileceğim.',
      _ when text.contains('ders') || text.contains('ödev') =>
        'Eğitim desteği henüz demo. “$userMessage” için konu, süre ve hedefini yazarsan sana uygun bir çalışma planı hazırlamak üzere tasarlanacağım.',
      _ when text.contains('merhaba') || text.contains('selam') =>
        'Merhaba! Ben LIFE AI demo asistanıyım. Şimdilik sohbet arayüzünü deneyebilirsin; yanıtlar yerel örnek metinlerden oluşuyor.',
      _ =>
        'Demo yanıtı: “$userMessage” mesajını aldım. Bu ekranda gerçek bir yapay zekâ servisi kullanılmıyor; OpenAI bağlantısı daha sonra güvenli bir sunucu üzerinden eklenebilir.',
    };

    return switch (style) {
      AiResponseStyle.concise => _conciseResponse(response, userMessage),
      AiResponseStyle.balanced => response,
      AiResponseStyle.detailed =>
        '$response İstersen hedefini ve bağlamını da ekleyerek bunu daha ayrıntılı ele alabiliriz.',
    };
  }
}

String _conciseResponse(String response, String userMessage) {
  if (response.startsWith('Merhaba!')) {
    return 'Merhaba! Ben LIFE AI demo asistanıyım.';
  }
  return 'Demo yanıtı: “$userMessage” mesajını aldım. Gerçek AI bağlantısı etkin değil.';
}
