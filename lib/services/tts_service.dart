import 'package:flutter_tts/flutter_tts.dart';

/// Pronunciation audio via the device text-to-speech engine (offline on
/// most Android devices once a voice is installed; no server needed).
class TtsService {
  TtsService._();
  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.45); // Slow and clear for learners.
    await _tts.setPitch(1.0);
    _ready = true;
  }

  Future<void> speak(String text) async {
    await init();
    await _tts.stop();
    await _tts.speak(text);
  }

  /// Speak the word, then the example sentence.
  Future<void> speakWordWithExample(String word, String example) async {
    await speak('$word. $example');
  }

  Future<void> stop() async => _tts.stop();
}
