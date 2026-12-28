// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'MedPass';

  @override
  String get doctorViewBtn => 'عرض للطبيب';

  @override
  String get settingsBtn => 'الإعدادات';

  @override
  String get nextMedication => 'الدواء القادم';

  @override
  String get takenBtn => 'تم التناول';

  @override
  String get snoozeBtn => 'تذكير بعد ١٥ دقيقة';

  @override
  String get allergyAlert => 'حساسية الأدوية';

  @override
  String get noKnownAllergy => 'لا توجد حساسية معروفة للأدوية';

  @override
  String get exportPdfBtn => 'تصدير PDF / مشاركة التقرير';

  @override
  String get showQrBtn => 'عرض رمز QR الطبي';

  @override
  String get afterMeal => 'بعد الأكل';

  @override
  String get beforeMeal => 'قبل الأكل';

  @override
  String get noActiveMedsTitle => 'لا يوجد جدول أدوية نشط';

  @override
  String get noActiveMedsDesc =>
      'اضغط أدناه لمسح ملصق الدواء أو إضافة جدول جديد.';

  @override
  String get scanAddMedBtn => 'مسح / إضافة دواء';

  @override
  String get noUpcomingAppt => 'لا توجد مواعيد قادمة في العيادة أو الصيدلية.';

  @override
  String get tapToAddAppt => 'اضغط لإضافة موعد عيادة أو صرف دواء';

  @override
  String get addMedTitle => 'إضافة / مسح دواء';

  @override
  String get scanLabelBtn => 'مسح الملصق';

  @override
  String get scanQrBtn => 'مسح QR';

  @override
  String get genericNameLabel => 'اسم الدواء / المادة الفعالة *';

  @override
  String get brandNameLabel => 'الاسم التجاري (اختياري)';

  @override
  String get dosageAmountLabel => 'الجرعة لكل مرة *';

  @override
  String get mealTimeLabel => 'وقت الوجبة';

  @override
  String get frequencyLabel => 'التكرار (الرمز الطبي)';

  @override
  String get agencyLabel => 'العيادة / المستشفى / الصيدلية';

  @override
  String get alarmTimeLabel => 'وقت المنبه الرئيسي';

  @override
  String get saveScheduleBtn => 'تأكيد وحفظ الجدول';

  @override
  String get clinicalSummaryShort => 'الملخص';

  @override
  String get addApptTitle => 'إضافة موعد عيادة / صرف دواء';

  @override
  String get apptTypeLabel => 'نوع الموعد';

  @override
  String get typeDoctor => 'استشارة طبيب';

  @override
  String get typePharmacy => 'صرف أدوية متكررة';

  @override
  String get typeLab => 'فحص دم / مختبر';

  @override
  String get typeDialysis => 'جلسة غسيل كلى';

  @override
  String get facilityNameLabel => 'اسم المستشفى / العيادة *';

  @override
  String get departmentLabel => 'القسم (اختياري)';

  @override
  String get apptDateTimeLabel => 'تاريخ ووقت الموعد';

  @override
  String get fastingSwitchLabel => 'يتطلب الصيام قبل الموعد';

  @override
  String get apptNotesLabel => 'ملاحظات إضافية';

  @override
  String get saveApptBtn => 'حفظ تذكير الموعد';

  @override
  String get defaultDosageValue => '١ قرص';

  @override
  String get defaultProfileName => 'المستخدم الرئيسي';

  @override
  String get familyProfilesTitle => 'ملفات العائلة';

  @override
  String get addMemberBtn => 'إضافة';

  @override
  String get selectActiveProfile => 'اختر الملف النشط:';

  @override
  String get allergyShort => 'الحساسية';

  @override
  String get noneText => 'لا يوجد';

  @override
  String get conditionsShort => 'الأمراض';

  @override
  String get addFamilyProfileTitle => 'إضافة فرد من العائلة';

  @override
  String get editClinicalInfoTitle => 'تحديث المعلومات الطبية';

  @override
  String get patientFullNameLabel => 'الاسم الكامل للمريض *';

  @override
  String get dobLabel => 'تاريخ الميلاد';

  @override
  String get weightLabel => 'الوزن (كجم)';

  @override
  String get genderLabel => 'الجنس';

  @override
  String get maleOption => 'ذكر';

  @override
  String get femaleOption => 'أنثى';

  @override
  String get allergiesLabel => 'Allergies';

  @override
  String get chronicHistoryLabel => 'الأمراض المزمنة (لعرضها للطبيب):';

  @override
  String get emergencyPhoneLabel => 'رقم هاتف الطوارئ / مقدم الرعاية';

  @override
  String get saveProfileBtn => 'حفظ ملف المريض';

  @override
  String get elderlyLockTitle => 'وضع قفل كبار السن';

  @override
  String get elderlyLockDesc =>
      'يخفي أزرار الإضافة والتعديل لمنع الحذف بالخطأ. اضغط مطولاً على عنوان MedPass لفتح القفل.';
}
