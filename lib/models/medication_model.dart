import 'dart:convert';

class MedicationModel {
  final String id;
  final String profileId;
  final String genericName; // Bahan aktif (cth: 'Metformin HCl 500mg')
  final String? brandName; // Jenama (cth: 'Glucophage')
  final String
      dosageForm; // 'TABLET', 'CAPSULE', 'SYRUP', 'INHALER', 'INJECTION', 'DROPS'
  final String dosageAmount; // Cth: '1 Biji', '0.5 Biji', '5 ml'
  final String
      mealRelation; // 'BEFORE_MEAL', 'WITH_MEAL', 'AFTER_MEAL', 'EMPTY_STOMACH', 'ANY'
  final String? frequencyCode; // 'OD', 'BD', 'TDS', 'QID', 'ON', 'PRN'
  final String
      scheduleType; // 'DAILY', 'INTERVAL_HOURS', 'SPECIFIC_DAYS', 'CYCLE_DAYS', 'PRN'

  // Tetapan jadual kompleks
  final int? intervalHours;
  final List<String> specificDays; // Cth: ['MON', 'WED', 'FRI']
  final int? cycleTakeDays;
  final int? cycleRestDays;

  // Tempoh & Stok
  final String startDate; // YYYY-MM-DD
  final String? endDate;
  final double? remainingStock;

  // Bukti Klinikal & Sumber Input
  final String? dispensingAgency; // Cth: 'Klinik Kesihatan Bukit Gambir'
  final String? dispensedDate;
  final String inputSource; // 'MANUAL', 'OCR_CAMERA', 'QR_IMPORT'
  final String? labelImagePath; // Gambar pelekat arahan
  final String? boxPillImagePath; // Gambar kotak bahan aktif / rupa pil
  final String? notes;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  // Senarai slot waktu penggera (dimuatkan secara berasingan atau melalui join)
  final List<String> alarmTimes; // Cth: ['08:00', '20:00']

  MedicationModel({
    required this.id,
    required this.profileId,
    required this.genericName,
    this.brandName,
    required this.dosageForm,
    required this.dosageAmount,
    this.mealRelation = 'ANY',
    this.frequencyCode,
    required this.scheduleType,
    this.intervalHours,
    this.specificDays = const [],
    this.cycleTakeDays,
    this.cycleRestDays,
    required this.startDate,
    this.endDate,
    this.remainingStock,
    this.dispensingAgency,
    this.dispensedDate,
    this.inputSource = 'MANUAL',
    this.labelImagePath,
    this.boxPillImagePath,
    this.notes,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    this.alarmTimes = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'profile_id': profileId,
      'generic_name': genericName,
      'brand_name': brandName,
      'dosage_form': dosageForm,
      'dosage_amount': dosageAmount,
      'meal_relation': mealRelation,
      'frequency_code': frequencyCode,
      'schedule_type': scheduleType,
      'interval_hours': intervalHours,
      'specific_days': jsonEncode(specificDays),
      'cycle_take_days': cycleTakeDays,
      'cycle_rest_days': cycleRestDays,
      'start_date': startDate,
      'end_date': endDate,
      'remaining_stock': remainingStock,
      'dispensing_agency': dispensingAgency,
      'dispensed_date': dispensedDate,
      'input_source': inputSource,
      'label_image_path': labelImagePath,
      'box_pill_image_path': boxPillImagePath,
      'notes': notes,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory MedicationModel.fromMap(Map<String, dynamic> map,
      {List<String> alarmTimes = const []}) {
    return MedicationModel(
      id: map['id'],
      profileId: map['profile_id'],
      genericName: map['generic_name'],
      brandName: map['brand_name'],
      dosageForm: map['dosage_form'],
      dosageAmount: map['dosage_amount'],
      mealRelation: map['meal_relation'] ?? 'ANY',
      frequencyCode: map['frequency_code'],
      scheduleType: map['schedule_type'],
      intervalHours: map['interval_hours'],
      specificDays: map['specific_days'] != null
          ? List<String>.from(jsonDecode(map['specific_days']))
          : [],
      cycleTakeDays: map['cycle_take_days'],
      cycleRestDays: map['cycle_rest_days'],
      startDate: map['start_date'],
      endDate: map['end_date'],
      remainingStock: map['remaining_stock']?.toDouble(),
      dispensingAgency: map['dispensing_agency'],
      dispensedDate: map['dispensed_date'],
      inputSource: map['input_source'] ?? 'MANUAL',
      labelImagePath: map['label_image_path'],
      boxPillImagePath: map['box_pill_image_path'],
      notes: map['notes'],
      isActive: (map['is_active'] ?? 1) == 1,
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
      alarmTimes: alarmTimes,
    );
  }
}
