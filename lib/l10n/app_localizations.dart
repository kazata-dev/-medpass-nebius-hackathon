import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ms.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('ms')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'MedPass'**
  String get appTitle;

  /// No description provided for @doctorViewBtn.
  ///
  /// In en, this message translates to:
  /// **'Doctor View'**
  String get doctorViewBtn;

  /// No description provided for @settingsBtn.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsBtn;

  /// No description provided for @nextMedication.
  ///
  /// In en, this message translates to:
  /// **'NEXT MEDICATION'**
  String get nextMedication;

  /// No description provided for @takenBtn.
  ///
  /// In en, this message translates to:
  /// **'TAKEN'**
  String get takenBtn;

  /// No description provided for @snoozeBtn.
  ///
  /// In en, this message translates to:
  /// **'Snooze 15 Min'**
  String get snoozeBtn;

  /// No description provided for @allergyAlert.
  ///
  /// In en, this message translates to:
  /// **'ALLERGIES'**
  String get allergyAlert;

  /// No description provided for @noKnownAllergy.
  ///
  /// In en, this message translates to:
  /// **'NO KNOWN ALLERGIES ALLERGY (NKDA)'**
  String get noKnownAllergy;

  /// No description provided for @exportPdfBtn.
  ///
  /// In en, this message translates to:
  /// **'Export PDF / Share Report'**
  String get exportPdfBtn;

  /// No description provided for @showQrBtn.
  ///
  /// In en, this message translates to:
  /// **'Show Clinical QR Code'**
  String get showQrBtn;

  /// No description provided for @afterMeal.
  ///
  /// In en, this message translates to:
  /// **'After Meal'**
  String get afterMeal;

  /// No description provided for @beforeMeal.
  ///
  /// In en, this message translates to:
  /// **'Before Meal'**
  String get beforeMeal;

  /// No description provided for @noActiveMedsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Active Medication Schedule'**
  String get noActiveMedsTitle;

  /// No description provided for @noActiveMedsDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap below to scan a clinic medication label or add a new schedule.'**
  String get noActiveMedsDesc;

  /// No description provided for @scanAddMedBtn.
  ///
  /// In en, this message translates to:
  /// **'SCAN / ADD MEDICATION'**
  String get scanAddMedBtn;

  /// No description provided for @noUpcomingAppt.
  ///
  /// In en, this message translates to:
  /// **'No upcoming clinic or pharmacy appointments.'**
  String get noUpcomingAppt;

  /// No description provided for @tapToAddAppt.
  ///
  /// In en, this message translates to:
  /// **'Tap to add clinic / refill date'**
  String get tapToAddAppt;

  /// No description provided for @addMedTitle.
  ///
  /// In en, this message translates to:
  /// **'Add / Scan Medication'**
  String get addMedTitle;

  /// No description provided for @scanLabelBtn.
  ///
  /// In en, this message translates to:
  /// **'SCAN LABEL'**
  String get scanLabelBtn;

  /// No description provided for @scanQrBtn.
  ///
  /// In en, this message translates to:
  /// **'SCAN QR'**
  String get scanQrBtn;

  /// No description provided for @genericNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Medication / Active Ingredient *'**
  String get genericNameLabel;

  /// No description provided for @brandNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand Name (Optional)'**
  String get brandNameLabel;

  /// No description provided for @dosageAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Dosage per Intake *'**
  String get dosageAmountLabel;

  /// No description provided for @mealTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Meal Relation'**
  String get mealTimeLabel;

  /// No description provided for @frequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Frequency (Clinical Code)'**
  String get frequencyLabel;

  /// No description provided for @agencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Clinic / Hospital / Pharmacy Source'**
  String get agencyLabel;

  /// No description provided for @alarmTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary Alarm Time'**
  String get alarmTimeLabel;

  /// No description provided for @saveScheduleBtn.
  ///
  /// In en, this message translates to:
  /// **'CONFIRM & SAVE SCHEDULE'**
  String get saveScheduleBtn;

  /// No description provided for @clinicalSummaryShort.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get clinicalSummaryShort;

  /// No description provided for @addApptTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Appointment / Refill'**
  String get addApptTitle;

  /// No description provided for @apptTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Appointment Type'**
  String get apptTypeLabel;

  /// No description provided for @typeDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor Consultation'**
  String get typeDoctor;

  /// No description provided for @typePharmacy.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy Medication Refill'**
  String get typePharmacy;

  /// No description provided for @typeLab.
  ///
  /// In en, this message translates to:
  /// **'Blood / Lab Test'**
  String get typeLab;

  /// No description provided for @typeDialysis.
  ///
  /// In en, this message translates to:
  /// **'Dialysis Session'**
  String get typeDialysis;

  /// No description provided for @facilityNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Hospital / Clinic / Pharmacy Name *'**
  String get facilityNameLabel;

  /// No description provided for @departmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Department / Clinic Unit (Optional)'**
  String get departmentLabel;

  /// No description provided for @apptDateTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Appointment Date & Time'**
  String get apptDateTimeLabel;

  /// No description provided for @fastingSwitchLabel.
  ///
  /// In en, this message translates to:
  /// **'Fasting Required Before Visit'**
  String get fastingSwitchLabel;

  /// No description provided for @apptNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (e.g. Bring green book / urine sample)'**
  String get apptNotesLabel;

  /// No description provided for @saveApptBtn.
  ///
  /// In en, this message translates to:
  /// **'SAVE APPOINTMENT REMINDER'**
  String get saveApptBtn;

  /// No description provided for @defaultDosageValue.
  ///
  /// In en, this message translates to:
  /// **'1 Tablet'**
  String get defaultDosageValue;

  /// No description provided for @defaultProfileName.
  ///
  /// In en, this message translates to:
  /// **'Primary User'**
  String get defaultProfileName;

  /// No description provided for @familyProfilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Family Profiles'**
  String get familyProfilesTitle;

  /// No description provided for @addMemberBtn.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addMemberBtn;

  /// No description provided for @selectActiveProfile.
  ///
  /// In en, this message translates to:
  /// **'SELECT ACTIVE PROFILE:'**
  String get selectActiveProfile;

  /// No description provided for @allergyShort.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get allergyShort;

  /// No description provided for @noneText.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneText;

  /// No description provided for @conditionsShort.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get conditionsShort;

  /// No description provided for @addFamilyProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Family Member'**
  String get addFamilyProfileTitle;

  /// No description provided for @editClinicalInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Clinical Info'**
  String get editClinicalInfoTitle;

  /// No description provided for @patientFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Patient Full Name *'**
  String get patientFullNameLabel;

  /// No description provided for @dobLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dobLabel;

  /// No description provided for @weightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get weightLabel;

  /// No description provided for @genderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get genderLabel;

  /// No description provided for @maleOption.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get maleOption;

  /// No description provided for @femaleOption.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get femaleOption;

  /// No description provided for @allergiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get allergiesLabel;

  /// No description provided for @chronicHistoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Chronic Conditions (For Doctor View):'**
  String get chronicHistoryLabel;

  /// No description provided for @emergencyPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Emergency / Caregiver Phone'**
  String get emergencyPhoneLabel;

  /// No description provided for @saveProfileBtn.
  ///
  /// In en, this message translates to:
  /// **'SAVE PATIENT PROFILE'**
  String get saveProfileBtn;

  /// No description provided for @elderlyLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Elderly Lock Mode'**
  String get elderlyLockTitle;

  /// No description provided for @elderlyLockDesc.
  ///
  /// In en, this message translates to:
  /// **'Hides add/edit buttons on the home screen to prevent accidental changes. Long-press the MedPass title on the home screen to unlock.'**
  String get elderlyLockDesc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'ms'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'ms':
      return AppLocalizationsMs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
