import 'dart:convert';

class ProfileModel {
  final String id;
  final String fullName;
  final String? dateOfBirth; // YYYY-MM-DD
  final String? gender; // 'MALE', 'FEMALE'
  final double? weightKg;
  final String? allergies; // Cth: 'Penicillin, NSAIDs'
  final List<String>
      chronicConditions; // Cth: ['Diabetes Type 2', 'Hypertension']
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final String uiMode; // 'STANDARD', 'ELDERLY_SIMPLE', 'CAREGIVER_MONITOR'
  final bool isSettingsLocked;
  final String createdAt;
  final String updatedAt;

  ProfileModel({
    required this.id,
    required this.fullName,
    this.dateOfBirth,
    this.gender,
    this.weightKg,
    this.allergies,
    this.chronicConditions = const [],
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.uiMode = 'STANDARD',
    this.isSettingsLocked = false,
    required this.createdAt,
    required this.updatedAt,
  });

  // Kira umur secara automatik untuk paparan klinikal doktor
  int? get calculatedAge {
    if (dateOfBirth == null || dateOfBirth!.isEmpty) return null;
    try {
      final dob = DateTime.parse(dateOfBirth!);
      final today = DateTime.now();
      int age = today.year - dob.year;
      if (today.month < dob.month ||
          (today.month == dob.month && today.day < dob.day)) {
        age--;
      }
      return age;
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'date_of_birth': dateOfBirth,
      'gender': gender,
      'weight_kg': weightKg,
      'allergies': allergies,
      'chronic_conditions': jsonEncode(chronicConditions),
      'emergency_contact_name': emergencyContactName,
      'emergency_contact_phone': emergencyContactPhone,
      'ui_mode': uiMode,
      'is_settings_locked': isSettingsLocked ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map['id'],
      fullName: map['full_name'],
      dateOfBirth: map['date_of_birth'],
      gender: map['gender'],
      weightKg: map['weight_kg']?.toDouble(),
      allergies: map['allergies'],
      chronicConditions: map['chronic_conditions'] != null
          ? List<String>.from(jsonDecode(map['chronic_conditions']))
          : [],
      emergencyContactName: map['emergency_contact_name'],
      emergencyContactPhone: map['emergency_contact_phone'],
      uiMode: map['ui_mode'] ?? 'STANDARD',
      isSettingsLocked: (map['is_settings_locked'] ?? 0) == 1,
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }
}
