import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  static final TtsService instance = TtsService._init();
  final FlutterTts _flutterTts = FlutterTts();

  TtsService._init();

  Future<void> init() async {
    await _flutterTts
        .setSpeechRate(0.45); // Kelajuan perlahan dan jelas untuk warga emas
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  Future<void> speakInstruction(String text,
      {String languageCode = 'ms'}) async {
    String locale = 'ms-MY';
    if (languageCode == 'en') locale = 'en-US';
    if (languageCode == 'ar') locale = 'ar-SA';

    await _flutterTts.setLanguage(locale);
    await _flutterTts.stop();
    await _flutterTts.speak(text);
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }
}
