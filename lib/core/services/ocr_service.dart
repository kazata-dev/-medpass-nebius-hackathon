import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

class OcrScanResult {
  final String savedImagePath;
  final String extractedText;
  final String? detectedFacility;
  final String? detectedDosage;

  OcrScanResult({
    required this.savedImagePath,
    required this.extractedText,
    this.detectedFacility,
    this.detectedDosage,
  });
}

class OcrService {
  static final OcrService instance = OcrService._init();
  final ImagePicker _picker = ImagePicker();
  final _uuid = const Uuid();

  OcrService._init();

  /// Tangkap gambar dari kamera, simpan ke storan dalaman kekal & ekstrak teks
  Future<OcrScanResult?> captureAndExtractLabel(
      {ImageSource source = ImageSource.camera}) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: source,
      imageQuality:
          85, // Mampatkan sedikit supaya ringan tetapi tulisan kekal tajam untuk doktor zoom
    );

    if (pickedFile == null) return null;

    // Salin fail gambar ke direktori dokumen kekal aplikasi
    final appDir = await getApplicationDocumentsDirectory();
    final fileName = 'med_img_${_uuid.v4()}.jpg';
    final savedFile =
        await File(pickedFile.path).copy(p.join(appDir.path, fileName));

    // Jalankan Google ML Kit OCR (Offline)
    final inputImage = InputImage.fromFile(savedFile);
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final RecognizedText recognizedText =
        await textRecognizer.processImage(inputImage);
    await textRecognizer.close();

    final rawText = recognizedText.text;

    return OcrScanResult(
      savedImagePath: savedFile.path,
      extractedText: rawText,
      detectedFacility: _guessFacilityName(rawText),
      detectedDosage: _guessDosageStrength(rawText),
    );
  }

  /// Cuba kesan nama klinik / hospital dari teks label
  String? _guessFacilityName(String text) {
    final lines = text.split('\n');
    for (final line in lines) {
      final lower = line.toLowerCase();
      if (lower.contains('klinik') ||
          lower.contains('hospital') ||
          lower.contains('farmasi') ||
          lower.contains('pharmacy') ||
          lower.contains('clinic')) {
        return line.trim();
      }
    }
    return null;
  }

  /// Cuba kesan kekuatan dos (cth: 500mg, 5 mg, 100mcg)
  String? _guessDosageStrength(String text) {
    final regExp =
        RegExp(r'\b\d+(\.\d+)?\s*(mg|mcg|g|ml|%)\b', caseSensitive: false);
    final match = regExp.firstMatch(text);
    return match?.group(0);
  }
}
