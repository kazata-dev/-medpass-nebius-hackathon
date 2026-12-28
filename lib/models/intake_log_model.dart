class IntakeLogModel {
  final String id;
  final String medicationId;
  final String profileId;
  final String? scheduledTime;
  final String actualTakenTime; // ISO8601
  final String status; // 'TAKEN', 'SKIPPED', 'SNOOZED'
  final String loggedBy; // 'SELF', 'CAREGIVER_MOTHER', 'CAREGIVER_FATHER', dll.
  final String?
      nextSafeDoseTime; // ISO8601 untuk pemasa jarak selamat kanak-kanak/antibiotik

  IntakeLogModel({
    required this.id,
    required this.medicationId,
    required this.profileId,
    this.scheduledTime,
    required this.actualTakenTime,
    required this.status,
    this.loggedBy = 'SELF',
    this.nextSafeDoseTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medication_id': medicationId,
      'profile_id': profileId,
      'scheduled_time': scheduledTime,
      'actual_taken_time': actualTakenTime,
      'status': status,
      'logged_by': loggedBy,
      'next_safe_dose_time': nextSafeDoseTime,
    };
  }

  factory IntakeLogModel.fromMap(Map<String, dynamic> map) {
    return IntakeLogModel(
      id: map['id'],
      medicationId: map['medication_id'],
      profileId: map['profile_id'],
      scheduledTime: map['scheduled_time'],
      actualTakenTime: map['actual_taken_time'],
      status: map['status'],
      loggedBy: map['logged_by'] ?? 'SELF',
      nextSafeDoseTime: map['next_safe_dose_time'],
    );
  }
}
