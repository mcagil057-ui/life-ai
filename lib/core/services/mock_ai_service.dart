import '../models/chat_message.dart';
import 'ai_service.dart';

/// Local demo responses. This class does not connect to an AI provider.
class MockAiService implements AiService {
  @override
  Future<String> reply({
    required List<ChatMessage> history,
    required String userMessage,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final text = userMessage.toLowerCase();

    if (text.contains('görev') || text.contains('plan')) {
      return 'Demo modundayız. İsteğini anladım: “$userMessage”. Gerçek AI ve görev kaydı bağlandığında bunu bir plana dönüştürebileceğim.';
    }
    if (text.contains('ders') || text.contains('ödev')) {
      return 'Eğitim desteği henüz demo. “$userMessage” için konu, süre ve hedefini yazarsan sana uygun bir çalışma planı hazırlamak üzere tasarlanacağım.';
    }
    if (text.contains('merhaba') || text.contains('selam')) {
      return 'Merhaba! Ben LIFE AI demo asistanıyım. Şimdilik sohbet arayüzünü deneyebilirsin; yanıtlar yerel örnek metinlerden oluşuyor.';
    }
    return 'Demo yanıtı: “$userMessage” mesajını aldım. Bu ekranda gerçek bir yapay zekâ servisi kullanılmıyor; OpenAI bağlantısı daha sonra güvenli bir sunucu üzerinden eklenebilir.';
  }
}
