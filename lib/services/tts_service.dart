import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter/foundation.dart';

class TtsService {
  static final FlutterTts _flutterTts = FlutterTts();
  static bool _isInitialized = false;

  static Future<void> init() async {
    if (_isInitialized) return;
    try {
      await _flutterTts.setLanguage("en-IN");
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setSpeechRate(0.5);
      _isInitialized = true;
      debugPrint("TTS Initialized");
    } catch (e) {
      debugPrint("TTS Init Error: $e");
    }
  }

  static Future<void> speak(String text) async {
    if (!_isInitialized) await init();
    try {
      await _flutterTts.speak(text);
    } catch (e) {
      debugPrint("TTS Speak Error: $e");
    }
  }

  static Future<void> stop() async {
    await _flutterTts.stop();
  }
}
