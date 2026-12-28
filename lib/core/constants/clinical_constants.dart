class ClinicalConstants {
  // Singkatan kekerapan standard hospital/farmasi
  static const Map<String, Map<String, String>> frequencyLabels = {
    'OD': {
      'en': 'OD (Once Daily)',
      'ms': 'OD (1x Sehari)',
      'ar': 'OD (مرة واحدة يومياً)',
    },
    'BD': {
      'en': 'BD (Twice Daily)',
      'ms': 'BD (2x Sehari)',
      'ar': 'BD (مرتين يومياً)',
    },
    'TDS': {
      'en': 'TDS (Three Times Daily)',
      'ms': 'TDS (3x Sehari)',
      'ar': 'TDS (ثلاث مرات يومياً)',
    },
    'QID': {
      'en': 'QID (Four Times Daily)',
      'ms': 'QID (4x Sehari)',
      'ar': 'QID (أربع مرات يومياً)',
    },
    'ON': {
      'en': 'ON (Every Night)',
      'ms': 'ON (Setiap Malam)',
      'ar': 'ON (كل ليلة)',
    },
    'PRN': {
      'en': 'PRN (As Needed)',
      'ms': 'PRN (Bila Perlu Sahaja)',
      'ar': 'PRN (عند الحاجة)',
    },
  };

  // Konteks hubungan waktu makan
  static const Map<String, Map<String, String>> mealRelationLabels = {
    'BEFORE_MEAL': {
      'en': 'Before Meal',
      'ms': 'Sebelum Makan',
      'ar': 'قبل الأكل',
    },
    'WITH_MEAL': {
      'en': 'With Meal',
      'ms': 'Semasa Makan',
      'ar': 'مع الأكل',
    },
    'AFTER_MEAL': {
      'en': 'After Meal',
      'ms': 'Selepas Makan',
      'ar': 'بعد الأكل',
    },
    'EMPTY_STOMACH': {
      'en': 'Empty Stomach',
      'ms': 'Perut Kosong',
      'ar': 'على معدة فارغة',
    },
    'ANY': {
      'en': 'Any Time',
      'ms': 'Bila-bila Masa',
      'ar': 'في أي وقت',
    },
  };

  static String getFrequencyText(String? code, String langCode) {
    if (code == null || !frequencyLabels.containsKey(code)) return code ?? '';
    return frequencyLabels[code]![langCode] ?? frequencyLabels[code]!['en']!;
  }

  static String getMealText(String code, String langCode) {
    if (!mealRelationLabels.containsKey(code)) return code;
    return mealRelationLabels[code]![langCode] ??
        mealRelationLabels[code]!['en']!;
  }
}
