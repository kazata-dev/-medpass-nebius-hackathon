// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MedPass';

  @override
  String get doctorViewBtn => 'Doctor View';

  @override
  String get settingsBtn => 'Settings';

  @override
  String get nextMedication => 'NEXT MEDICATION';

  @override
  String get takenBtn => 'TAKEN';

  @override
  String get snoozeBtn => 'Snooze 15 Min';

  @override
  String get allergyAlert => 'ALLERGIES';

  @override
  String get noKnownAllergy => 'NO KNOWN ALLERGIES ALLERGY (NKDA)';

  @override
  String get exportPdfBtn => 'Export PDF / Share Report';

  @override
  String get showQrBtn => 'Show Clinical QR Code';

  @override
  String get afterMeal => 'After Meal';

  @override
  String get beforeMeal => 'Before Meal';

  @override
  String get noActiveMedsTitle => 'No Active Medication Schedule';

  @override
  String get noActiveMedsDesc =>
      'Tap below to scan a clinic medication label or add a new schedule.';

  @override
  String get scanAddMedBtn => 'SCAN / ADD MEDICATION';

  @override
  String get noUpcomingAppt => 'No upcoming clinic or pharmacy appointments.';

  @override
  String get tapToAddAppt => 'Tap to add clinic / refill date';

  @override
  String get addMedTitle => 'Add / Scan Medication';

  @override
  String get scanLabelBtn => 'SCAN LABEL';

  @override
  String get scanQrBtn => 'SCAN QR';

  @override
  String get genericNameLabel => 'Medication / Active Ingredient *';

  @override
  String get brandNameLabel => 'Brand Name (Optional)';

  @override
  String get dosageAmountLabel => 'Dosage per Intake *';

  @override
  String get mealTimeLabel => 'Meal Relation';

  @override
  String get frequencyLabel => 'Frequency (Clinical Code)';

  @override
  String get agencyLabel => 'Clinic / Hospital / Pharmacy Source';

  @override
  String get alarmTimeLabel => 'Primary Alarm Time';

  @override
  String get saveScheduleBtn => 'CONFIRM & SAVE SCHEDULE';

  @override
  String get clinicalSummaryShort => 'Summary';

  @override
  String get addApptTitle => 'Add Appointment / Refill';

  @override
  String get apptTypeLabel => 'Appointment Type';

  @override
  String get typeDoctor => 'Doctor Consultation';

  @override
  String get typePharmacy => 'Pharmacy Medication Refill';

  @override
  String get typeLab => 'Blood / Lab Test';

  @override
  String get typeDialysis => 'Dialysis Session';

  @override
  String get facilityNameLabel => 'Hospital / Clinic / Pharmacy Name *';

  @override
  String get departmentLabel => 'Department / Clinic Unit (Optional)';

  @override
  String get apptDateTimeLabel => 'Appointment Date & Time';

  @override
  String get fastingSwitchLabel => 'Fasting Required Before Visit';

  @override
  String get apptNotesLabel => 'Notes (e.g. Bring green book / urine sample)';

  @override
  String get saveApptBtn => 'SAVE APPOINTMENT REMINDER';

  @override
  String get defaultDosageValue => '1 Tablet';

  @override
  String get defaultProfileName => 'Primary User';

  @override
  String get familyProfilesTitle => 'Family Profiles';

  @override
  String get addMemberBtn => 'Add';

  @override
  String get selectActiveProfile => 'SELECT ACTIVE PROFILE:';

  @override
  String get allergyShort => 'Allergies';

  @override
  String get noneText => 'None';

  @override
  String get conditionsShort => 'Conditions';

  @override
  String get addFamilyProfileTitle => 'Add Family Member';

  @override
  String get editClinicalInfoTitle => 'Update Clinical Info';

  @override
  String get patientFullNameLabel => 'Patient Full Name *';

  @override
  String get dobLabel => 'Date of Birth';

  @override
  String get weightLabel => 'Weight (kg)';

  @override
  String get genderLabel => 'Gender';

  @override
  String get maleOption => 'Male';

  @override
  String get femaleOption => 'Female';

  @override
  String get allergiesLabel => 'Allergies';

  @override
  String get chronicHistoryLabel => 'Chronic Conditions (For Doctor View):';

  @override
  String get emergencyPhoneLabel => 'Emergency / Caregiver Phone';

  @override
  String get saveProfileBtn => 'SAVE PATIENT PROFILE';

  @override
  String get elderlyLockTitle => 'Elderly Lock Mode';

  @override
  String get elderlyLockDesc =>
      'Hides add/edit buttons on the home screen to prevent accidental changes. Long-press the MedPass title on the home screen to unlock.';
}
