import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter/foundation.dart';

class SpeechService extends ChangeNotifier {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _lastWords = '';
  String _error = '';
  bool _isInitialized = false;
  double _soundLevel = 0.0;

  bool get isListening => _isListening;
  String get lastWords => _lastWords;
  String get error => _error;
  double get soundLevel => _soundLevel;

  Future<bool> init() async {
    if (_isInitialized) return true;
    try {
      _isInitialized = await _speech.initialize(
        onError: (val) {
          debugPrint("Speech Error: ${val.errorMsg}");
          _error = val.errorMsg;
          _isListening = false;
          notifyListeners();
        },
        onStatus: (val) {
          debugPrint("Speech Status: $val");
          if (val == 'done' || val == 'notListening') {
            _isListening = false;
            notifyListeners();
          }
        },
        finalTimeout: const Duration(seconds: 5),
      );
      return _isInitialized;
    } catch (e) {
      _error = e.toString();
      debugPrint("Speech Init Exception: $e");
      notifyListeners();
      return false;
    }
  }

  void startListening(Function(String) onResult) async {
    _lastWords = '';
    _error = '';
    _soundLevel = 0.0;

    if (!_isInitialized) {
      await init();
    }

    if (_isInitialized && !_isListening) {
      _isListening = true;
      notifyListeners();

      _speech.listen(
        onResult: (val) {
          _lastWords = val.recognizedWords;
          onResult(val.recognizedWords);
          notifyListeners();
        },
        listenOptions: stt.SpeechListenOptions(
          partialResults: true,
          cancelOnError: false,
          listenMode: stt
              .ListenMode
              .dictation, // Changed to dictation for better continuous listening
          onDevice: true, // Try on-device for speed if available
        ),
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 10), // Increased to be more forgiving
        onSoundLevelChange: (level) {
          _soundLevel = level;
          notifyListeners();
        },
      );
    }
  }

  void stopListening() {
    if (_isListening) {
      _speech.stop();
      _isListening = false;
      _soundLevel = 0.0;
      notifyListeners();
    }
  }
}
