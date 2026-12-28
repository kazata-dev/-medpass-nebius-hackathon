class AppointmentModel {
  final String id;
  final String profileId;
  final String
      appointmentType; // 'DOCTOR_CONSULT', 'PHARMACY_REFILL', 'LAB_TEST', 'DIALYSIS'
  final String facilityName;
  final String? departmentName;
  final String appointmentDatetime; // ISO8601
  final bool fastingRequired;
  final int reminderHoursBefore;
  final String? notes;
  final bool isCompleted;
  final String createdAt;

  AppointmentModel({
    required this.id,
    required this.profileId,
    required this.appointmentType,
    required this.facilityName,
    this.departmentName,
    required this.appointmentDatetime,
    this.fastingRequired = false,
    this.reminderHoursBefore = 24,
    this.notes,
    this.isCompleted = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'profile_id': profileId,
      'appointment_type': appointmentType,
      'facility_name': facilityName,
      'department_name': departmentName,
      'appointment_datetime': appointmentDatetime,
      'fasting_required': fastingRequired ? 1 : 0,
      'reminder_hours_before': reminderHoursBefore,
      'notes': notes,
      'is_completed': isCompleted ? 1 : 0,
      'created_at': createdAt,
    };
  }

  factory AppointmentModel.fromMap(Map<String, dynamic> map) {
    return AppointmentModel(
      id: map['id'],
      profileId: map['profile_id'],
      appointmentType: map['appointment_type'],
      facilityName: map['facility_name'],
      departmentName: map['department_name'],
      appointmentDatetime: map['appointment_datetime'],
      fastingRequired: (map['fasting_required'] ?? 0) == 1,
      reminderHoursBefore: map['reminder_hours_before'] ?? 24,
      notes: map['notes'],
      isCompleted: (map['is_completed'] ?? 0) == 1,
      createdAt: map['created_at'],
    );
  }
}
