import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class SpeechService {
  static final FlutterTts _tts = FlutterTts();
  static final stt.SpeechToText _speech = stt.SpeechToText();
  static bool _isInitialized = false;
  static bool _isSpeaking = false;
  static Function()? _onCompleteCallback;
  
  /// Initialize TTS and Speech services
  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    // Configure TTS
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    
    _tts.setCompletionHandler(() {
      _isSpeaking = false;
      if (_onCompleteCallback != null) {
        _onCompleteCallback!();
        _onCompleteCallback = null;
      }
    });
    
    // Initialize Speech to Text
    await _speech.initialize();
    
    _isInitialized = true;
  }
  
  /// Speak text using TTS with optional completion callback
  static Future<void> speak(String text, {Function()? onComplete}) async {
    await initialize();
    _isSpeaking = true;
    _onCompleteCallback = onComplete;
    await _tts.speak(text);
  }
  
  /// Stop speaking
  static Future<void> stop() async {
    _isSpeaking = false;
    await _tts.stop();
  }
  
  /// Check if currently speaking
  static bool get isSpeaking => _isSpeaking;
  
  /// Start listening for speech
  /// Set listenContinuously to true to keep listening until manually stopped
  static Future<void> startListening({
    required Function(String) onResult,
    Function()? onListening,
    Function()? onDone,
    bool listenContinuously = false,
  }) async {
    await initialize();
    
    if (!_speech.isAvailable) {
      throw Exception('Speech recognition not available');
    }
    
    await _speech.listen(
      onResult: (result) {
        onResult(result.recognizedWords);
        // Only call onDone if NOT listening continuously and we get a final result
        if (!listenContinuously && result.finalResult && onDone != null) {
          onDone();
        }
      },
      listenFor: listenContinuously ? const Duration(minutes: 5) : const Duration(seconds: 30),
      pauseFor: listenContinuously ? const Duration(minutes: 1) : const Duration(seconds: 5),
      partialResults: true,
      localeId: 'en_US',
      cancelOnError: false,
      listenMode: listenContinuously ? stt.ListenMode.dictation : stt.ListenMode.confirmation,
    );
    
    if (onListening != null) {
      onListening();
    }
  }
  
  /// Stop listening
  static Future<void> stopListening() async {
    await _speech.stop();
  }
  
  /// Check if currently listening
  static bool get isListening => _speech.isListening;
  
  /// Check if speech recognition is available
  static Future<bool> isAvailable() async {
    await initialize();
    return _speech.isAvailable;
  }
}
