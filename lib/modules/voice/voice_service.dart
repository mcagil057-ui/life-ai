import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

abstract interface class VoiceService {
  Future<bool> initialize({required void Function(String status) onStatus});
  Future<void> listen(
      {required void Function(String text, bool isFinal) onResult});
  Future<void> stopListening();
  Future<void> speak(String text);
  Future<void> stopSpeaking();
}

class DeviceVoiceService implements VoiceService {
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  @override
  Future<bool> initialize(
      {required void Function(String status) onStatus}) async {
    await _tts.setLanguage('tr-TR');
    await _tts.setSpeechRate(0.48);
    return _speech.initialize(onStatus: onStatus);
  }

  @override
  Future<void> listen(
      {required void Function(String text, bool isFinal) onResult}) async {
    await _speech.listen(
      localeId: 'tr-TR',
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      onResult: (SpeechRecognitionResult result) =>
          onResult(result.recognizedWords, result.finalResult),
    );
  }

  @override
  Future<void> stopListening() => _speech.stop();

  @override
  Future<void> speak(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  @override
  Future<void> stopSpeaking() => _tts.stop();
}

final voiceServiceProvider =
    Provider<VoiceService>((ref) => DeviceVoiceService());

final isIosSafariWebProvider = Provider<bool>(
  (ref) => kIsWeb && defaultTargetPlatform == TargetPlatform.iOS,
);
