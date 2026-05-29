import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

/// Voice assistant: speech-to-text input and TTS output.
class VoiceService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  Future<bool> initialize() async {
    _initialized = await _speech.initialize();
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.5);
    return _initialized;
  }

  Future<void> listen({
    required void Function(String text) onResult,
    void Function()? onDone,
  }) async {
    if (!_initialized) await initialize();
    await _speech.listen(
      onResult: (result) {
        if (result.finalResult) {
          onResult(result.recognizedWords);
          onDone?.call();
        }
      },
      listenMode: stt.ListenMode.confirmation,
    );
  }

  Future<void> stopListening() => _speech.stop();

  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  bool get isListening => _speech.isListening;
}
