import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../secrets.dart';

class NemotronMedicationResult {
  final String genericName;
  final String brandName;
  final String dosageAmount;
  final String mealRelation;
  final String frequencyCode;
  final String facility;
  final String simpleExplanation;

  NemotronMedicationResult({
    required this.genericName,
    required this.brandName,
    required this.dosageAmount,
    required this.mealRelation,
    required this.frequencyCode,
    required this.facility,
    required this.simpleExplanation,
  });
}

class NemotronAiService {
  static Future<NemotronMedicationResult> analyzeLabelForForm(
      File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);

    http.Response? response;

    // Auto-retry up to 2 times if cloud server returns 503 (busy) or 429 (rate limit)
    for (int attempt = 1; attempt <= 2; attempt++) {
      response = await http.post(
        Uri.parse(AppSecrets.baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${AppSecrets.apiKey}',
        },
        body: jsonEncode({
          'model': AppSecrets.modelId,
          'messages': [
            {
              'role': 'system',
              'content': 'You are a clinical medication vision assistant inside MedPass. '
                  'Analyze the medication label image and return ONLY a valid JSON object with these exact keys: '
                  '"generic_name" (string, e.g. "Metformin 500mg"), '
                  '"brand_name" (string or empty), '
                  '"dosage_amount" (string, e.g. "1 Tablet"), '
                  '"meal_relation" (must be one of: "BEFORE_MEAL", "AFTER_MEAL", "WITH_MEAL", "ANY"), '
                  '"frequency_code" (must be one of: "OD", "BD", "TDS", "QID", "PRN"), '
                  '"facility" (clinic/hospital/pharmacy name if visible, else empty), '
                  '"simple_explanation" (2 short elderly-friendly sentences explaining what this medicine is for and one safety tip). '
                  'Do not include markdown formatting or extra text outside the JSON.'
            },
            {
              'role': 'user',
              'content': [
                {
                  'type': 'text',
                  'text':
                      'Extract the medication details and provide a simple explanation in JSON format.'
                },
                {
                  'type': 'image_url',
                  'image_url': {
                    'url': 'data:image/jpeg;base64,$base64Image',
                  }
                }
              ]
            }
          ],
          'max_tokens': 500,
          'temperature': 0.2,
        }),
      );

      if (response.statusCode != 503 && response.statusCode != 429) {
        break;
      }

      if (attempt < 2) {
        await Future.delayed(const Duration(seconds: 2));
      }
    }

    if (response!.statusCode == 200) {
      final data = jsonDecode(response.body);
      String rawContent = data['choices'][0]['message']['content'] ?? '{}';
      rawContent =
          rawContent.replaceAll('```json', '').replaceAll('```', '').trim();
      final parsed = jsonDecode(rawContent) as Map<String, dynamic>;

      const validMeals = ['BEFORE_MEAL', 'AFTER_MEAL', 'WITH_MEAL', 'ANY'];
      const validFreqs = ['OD', 'BD', 'TDS', 'QID', 'PRN'];

      final meal =
          (parsed['meal_relation'] ?? 'AFTER_MEAL').toString().toUpperCase();
      final freq = (parsed['frequency_code'] ?? 'BD').toString().toUpperCase();

      return NemotronMedicationResult(
        genericName: (parsed['generic_name'] ?? '').toString().trim(),
        brandName: (parsed['brand_name'] ?? '').toString().trim(),
        dosageAmount: (parsed['dosage_amount'] ?? '1 Tablet').toString().trim(),
        mealRelation: validMeals.contains(meal) ? meal : 'AFTER_MEAL',
        frequencyCode: validFreqs.contains(freq) ? freq : 'BD',
        facility: (parsed['facility'] ?? '').toString().trim(),
        simpleExplanation:
            (parsed['simple_explanation'] ?? '').toString().trim(),
      );
    } else if (response.statusCode == 503) {
      throw Exception(
          'Cloud AI safety screening is temporarily busy (503). Please try again in a moment.');
    } else {
      final redirectUrl = response.headers['location'] ?? 'No redirect URL';
      throw Exception(
          'Nemotron API Error (${response.statusCode}) | Redirect: $redirectUrl | Body: ${response.body}');
    }
  }

  /// Menyemak potensi interaksi & keserasian senarai ubat tanpa data peribadi pesakit
  static Future<String> checkClinicalInteractions(
      List<String> medicationList, String allergies) async {
    if (medicationList.isEmpty) {
      return 'No active medications listed to review.';
    }

    final medsText = medicationList.join(', ');
    final allergyText =
        allergies.trim().isEmpty ? 'None reported' : allergies.trim();

    final response = await http.post(
      Uri.parse(AppSecrets.baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${AppSecrets.apiKey}',
      },
      body: jsonEncode({
        'model': AppSecrets.modelId,
        'messages': [
          {
            'role': 'system',
            'content':
                'You are a clinical medication safety assistant inside MedPass. '
                    'Review the anonymized list of active medications and allergies for a clinician or caregiver. '
                    'Provide a clear, concise 3-bullet summary covering: '
                    '(1) Potential drug-to-drug or allergy interactions, '
                    '(2) Timing/food spacing tips, and '
                    '(3) Key questions to verify with the prescribing doctor. '
                    'Keep it professional, objective, and under 130 words.'
          },
          {
            'role': 'user',
            'content':
                'Active Medications: $medsText\nKnown Allergies: $allergyText\n\nPlease provide a clinical safety check.'
          }
        ],
        'max_tokens': 400,
        'temperature': 0.2,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'] ??
          'No clinical summary generated.';
    } else if (response.statusCode == 503) {
      throw Exception(
          'Cloud AI service is temporarily busy (503). Please try again shortly.');
    } else {
      throw Exception('Nemotron API Error (${response.statusCode})');
    }
  }
}
