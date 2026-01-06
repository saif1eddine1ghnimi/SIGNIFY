import 'package:flutter_tts/flutter_tts.dart';

class SpeechService {
  static final FlutterTts _flutterTts = FlutterTts();
  static bool _isInitialized = false;

  static Future<void> init() async {
    try {
      await _flutterTts.setLanguage('en-US');
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
      
      _isInitialized = true;
      print('✅ TTS initialized successfully');
    } catch (e) {
      print('❌ TTS initialization error: $e');
      _isInitialized = false;
    }
  }

  static Future<void> speak(String text) async {
    if (!_isInitialized || text.isEmpty) return;
    
    try {
      await _flutterTts.speak(text);
      print('🔊 Speaking: $text');
    } catch (e) {
      print('❌ Speech error: $e');
    }
  }

  static Future<void> setVolume(double volume) async {
    if (!_isInitialized) return;
    await _flutterTts.setVolume(volume);
  }

  static Future<void> stop() async {
    if (!_isInitialized) return;
    await _flutterTts.stop();
  }
}