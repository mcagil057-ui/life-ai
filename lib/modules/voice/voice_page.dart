import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/chat_message.dart';
import '../../core/theme/app_theme.dart';
import '../assistant/ai_service_provider.dart';
import 'voice_service.dart';

enum _VoiceState { idle, listening, thinking, ready, speaking }

class VoicePage extends ConsumerStatefulWidget {
  const VoicePage({super.key});

  @override
  ConsumerState<VoicePage> createState() => _VoicePageState();
}

class _VoicePageState extends ConsumerState<VoicePage> {
  final _input = TextEditingController();
  final _inputFocus = FocusNode();
  _VoiceState _state = _VoiceState.idle;
  bool _available = true;
  String? _reply;
  String? _error;

  @override
  void initState() {
    super.initState();
    _input.addListener(_onInputChanged);
  }

  void _onInputChanged() => setState(() {});

  @override
  void dispose() {
    _input.removeListener(_onInputChanged);
    _input.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (ref.read(isIosSafariWebProvider)) {
      FocusScope.of(context).requestFocus(_inputFocus);
      return;
    }
    final voice = ref.read(voiceServiceProvider);
    if (_state == _VoiceState.listening) {
      await voice.stopListening();
      if (mounted) setState(() => _state = _VoiceState.idle);
      return;
    }
    setState(() {
      _error = null;
      _reply = null;
    });
    try {
      final ready = await voice.initialize(onStatus: (status) {
        if (!mounted || _state == _VoiceState.thinking) return;
        final listening = status.toLowerCase() == 'listening';
        setState(() =>
            _state = listening ? _VoiceState.listening : _VoiceState.idle);
      });
      if (!ready) {
        if (mounted)
          setState(() {
            _available = false;
            _state = _VoiceState.idle;
          });
        return;
      }
      _available = true;
      setState(() => _state = _VoiceState.listening);
      await voice.listen(onResult: (text, isFinal) {
        if (!mounted) return;
        setState(() {
          _input.text = text;
          _input.selection = TextSelection.collapsed(offset: text.length);
          if (isFinal && text.trim().isNotEmpty) _state = _VoiceState.idle;
        });
      });
    } catch (_) {
      if (mounted)
        setState(() {
          _state = _VoiceState.idle;
          _error =
              'Mikrofona erişilemedi. Tarayıcı izinlerini ve bağlantını kontrol et.';
        });
    }
  }

  Future<void> _ask() async {
    final text = _input.text.trim();
    if (text.isEmpty || _state == _VoiceState.thinking) return;
    setState(() {
      _state = _VoiceState.thinking;
      _reply = null;
      _error = null;
    });
    try {
      final answer = await ref.read(aiServiceProvider).reply(
        history: [
          ChatMessage(
              text: text, role: ChatRole.user, createdAt: DateTime.now())
        ],
        userMessage: text,
      );
      if (mounted)
        setState(() {
          _reply = answer;
          _state = _VoiceState.ready;
        });
    } catch (_) {
      if (mounted)
        setState(() {
          _state = _VoiceState.idle;
          _error = 'Yanıt alınamadı. Tekrar deneyebilirsin.';
        });
    }
  }

  Future<void> _speak() async {
    if (_reply == null) return;
    setState(() => _state = _VoiceState.speaking);
    try {
      await ref.read(voiceServiceProvider).speak(_reply!);
    } catch (_) {
      if (mounted)
        setState(() => _error = 'Seslendirme bu cihazda kullanılamıyor.');
    } finally {
      if (mounted) setState(() => _state = _VoiceState.ready);
    }
  }

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        final iosSafariFallback = ref.watch(isIosSafariWebProvider);
        final accent =
            _state == _VoiceState.listening ? AppColors.mint : AppColors.accent;
        final status = switch (_state) {
          _VoiceState.idle => 'Dinlemeye hazır',
          _VoiceState.listening => 'Seni dinliyorum…',
          _VoiceState.thinking => 'Yanıt hazırlanıyor…',
          _VoiceState.ready => 'Yanıt hazır',
          _VoiceState.speaking => 'Yanıt seslendiriliyor…',
        };
        return Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 880),
                child: ListView(
                    padding: EdgeInsets.fromLTRB(
                        wide ? 32 : 18, 24, wide ? 32 : 18, 32),
                    children: [
                      const Text('SESLİ ASİSTAN',
                          style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5)),
                      const SizedBox(height: 5),
                      const Text('Konuşarak sor',
                          style: TextStyle(
                              fontSize: 25, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 5),
                      const Text(
                          'Sesini metne çevir, LIFE AI demo asistanından yanıt al.',
                          style:
                              TextStyle(color: AppColors.muted, fontSize: 13)),
                      const SizedBox(height: 22),
                      Card(
                          child: Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: wide ? 28 : 20, vertical: 26),
                              child: Column(children: [
                                AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    width: _state == _VoiceState.listening
                                        ? 132
                                        : 112,
                                    height: _state == _VoiceState.listening
                                        ? 132
                                        : 112,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: accent.withValues(alpha: .14),
                                        border: Border.all(
                                            color:
                                                accent.withValues(alpha: .42),
                                            width: 1.5)),
                                    child: Icon(
                                        _state == _VoiceState.speaking
                                            ? Icons.volume_up_rounded
                                            : Icons.graphic_eq_rounded,
                                        size: 42,
                                        color: accent)),
                                const SizedBox(height: 18),
                                Text(status,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 17)),
                                const SizedBox(height: 7),
                                Text(
                                    iosSafariFallback
                                        ? 'iPhone Safari doğrudan konuşma tanımayı desteklemiyor. Klavyedeki Dikte mikrofonunu kullanabilirsin.'
                                        : _state == _VoiceState.listening
                                            ? 'Konuşmanı bitirince mikrofonu durdurabilirsin.'
                                            : 'Türkçe kısa komutlar için mikrofonu kullan.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        color: AppColors.muted, fontSize: 12)),
                                const SizedBox(height: 18),
                                FilledButton.icon(
                                    key: const ValueKey('voice-microphone'),
                                    onPressed: _state == _VoiceState.thinking
                                        ? null
                                        : _toggleListening,
                                    icon: Icon(_state == _VoiceState.listening
                                        ? Icons.stop_rounded
                                        : Icons.mic_rounded),
                                    label: Text(iosSafariFallback
                                        ? 'Klavyeden konuş'
                                        : _state == _VoiceState.listening
                                            ? 'Dinlemeyi durdur'
                                            : 'Mikrofona dokun')),
                                if (iosSafariFallback) ...[
                                  const SizedBox(height: 12),
                                  const Text(
                                      'Dikte görünmüyorsa iPhone’da Ayarlar → Genel → Klavye → Dikteyi Etkinleştir seçeneğini aç.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          color: AppColors.muted, fontSize: 11))
                                ] else if (!_available) ...[
                                  const SizedBox(height: 13),
                                  const Text(
                                      'Bu tarayıcıda konuşma tanıma bulunamadı. Metin yazarak devam edebilirsin.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          color: AppColors.muted, fontSize: 12))
                                ],
                              ]))),
                      const SizedBox(height: 16),
                      Card(
                          child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Söylediğin',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700)),
                                    const SizedBox(height: 10),
                                    TextField(
                                        key: const ValueKey('voice-transcript'),
                                        controller: _input,
                                        focusNode: _inputFocus,
                                        minLines: 1,
                                        maxLines: 4,
                                        textCapitalization:
                                            TextCapitalization.sentences,
                                        decoration: InputDecoration(
                                            hintText: iosSafariFallback
                                                ? 'Dokunup klavye mikrofonuyla konuş…'
                                                : 'Mikrofona konuş veya buraya yaz…',
                                            prefixIcon: const Icon(
                                                Icons.edit_note_rounded))),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                        width: double.infinity,
                                        child: FilledButton.icon(
                                            key: const ValueKey('voice-ask'),
                                            onPressed:
                                                _input.text.trim().isEmpty ||
                                                        _state ==
                                                            _VoiceState.thinking
                                                    ? null
                                                    : _ask,
                                            icon: _state == _VoiceState.thinking
                                                ? const SizedBox(
                                                    width: 18,
                                                    height: 18,
                                                    child:
                                                        CircularProgressIndicator(
                                                            strokeWidth: 2))
                                                : const Icon(
                                                    Icons.auto_awesome_rounded),
                                            label: Text(
                                                _state == _VoiceState.thinking
                                                    ? 'Düşünüyor'
                                                    : 'LIFE AI’a sor'))),
                                  ]))),
                      if (_reply != null) ...[
                        const SizedBox(height: 14),
                        Card(
                            child: Padding(
                                padding: const EdgeInsets.all(17),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text('LIFE AI yanıtı · Demo',
                                          style: TextStyle(
                                              color: AppColors.mint,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 9),
                                      Text(_reply!),
                                      const SizedBox(height: 12),
                                      Align(
                                          alignment: Alignment.centerRight,
                                          child: OutlinedButton.icon(
                                              key:
                                                  const ValueKey('voice-speak'),
                                              onPressed: _state ==
                                                      _VoiceState.speaking
                                                  ? () => ref
                                                      .read(
                                                          voiceServiceProvider)
                                                      .stopSpeaking()
                                                  : _speak,
                                              icon: Icon(_state ==
                                                      _VoiceState.speaking
                                                  ? Icons.stop_rounded
                                                  : Icons.volume_up_rounded),
                                              label: Text(
                                                  _state == _VoiceState.speaking
                                                      ? 'Durdur'
                                                      : 'Sesli oku')))
                                    ])))
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!,
                            style: const TextStyle(color: Color(0xFFFF9A76)))
                      ],
                      const SizedBox(height: 16),
                      const Row(children: [
                        Icon(Icons.info_outline_rounded,
                            size: 16, color: AppColors.muted),
                        SizedBox(width: 8),
                        Expanded(
                            child: Text(
                                'Mikrofon erişimi tarayıcı iznine ve konuşma tanıma desteğine bağlıdır. AI yanıtları şu an demo modundadır.',
                                style: TextStyle(
                                    color: AppColors.muted, fontSize: 11)))
                      ]),
                    ])));
      });
}
