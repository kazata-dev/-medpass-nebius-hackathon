import 'dart:io';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../l10n/app_localizations.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/clinical_constants.dart';
import '../../core/services/nemotron_ai_service.dart';
import '../../core/services/pdf_export_service.dart';
import '../../models/profile_model.dart';
import '../../models/medication_model.dart';

class DoctorSummaryScreen extends StatefulWidget {
  final ProfileModel profile;
  final List<MedicationModel> medications;

  const DoctorSummaryScreen({
    super.key,
    required this.profile,
    required this.medications,
  });

  @override
  State<DoctorSummaryScreen> createState() => _DoctorSummaryScreenState();
}

class _DoctorSummaryScreenState extends State<DoctorSummaryScreen> {
  String _clinicalLang = 'en';
  bool _isCheckingAi = false;
  String? _aiClinicalSummary;

  // Kamus terjemahan segera khusus untuk skrin Paparan Doktor / Ahli Farmasi
  static const Map<String, Map<String, String>> _uiText = {
    'en': {
      'disclaimer': 'Care PASSPORT • USER-REPORTED MEDICATION RECORD',
      'allergy_prefix': 'ALLERGIES',
      'nkda': 'NO KNOWN ALLERGIES (NKDA)',
      'age': 'Age',
      'yrs': 'yrs',
      'gender': 'Gender',
      'weight': 'Weight',
      'active_meds': 'ACTIVE MEDICATIONS',
      'no_meds': 'No active medications recorded yet.',
      'brand': 'Brand',
      'source': 'Source',
      'label_btn': 'Label',
      'export_pdf': 'EXPORT PDF / SHARE REPORT',
      'show_qr': 'SHOW CLINICAL QR CODE',
      'ai_check_btn': 'AI CLINICAL INTERACTION CHECK',
      'ai_checking': 'ANALYZING WITH NEMOTRON AI...',
      'ai_card_title': 'Nemotron AI Clinical Safety Note',
      'ai_consent_title': 'Opt-In Clinical AI Check',
      'ai_consent_body':
          'Only your anonymized medication list and allergies will be sent to NVIDIA Nemotron 3.5 Super VL on Nebius Token Factory. Your name, age, and personal identity remain 100% offline. Continue?',
      'proceed': 'Proceed',
      'cancel': 'Cancel',
      'close': 'Close',
    },
    'ms': {
      'disclaimer': 'PASPORT PERUBATAN • REKOD UBAT INPUT PENGGUNA',
      'allergy_prefix': 'ALAHAN UBAT',
      'nkda': 'TIADA ALAHAN UBAT DIKETAHUI (NKDA)',
      'age': 'Umur',
      'yrs': 'thn',
      'gender': 'Jantina',
      'weight': 'Berat',
      'active_meds': 'SENARAI UBAT AKTIF',
      'no_meds': 'Tiada ubat aktif direkodkan buat masa ini.',
      'brand': 'Jenama',
      'source': 'Sumber',
      'label_btn': 'Label',
      'export_pdf': 'EKSPORT PDF / KONGSI LAPORAN',
      'show_qr': 'TUNJUK KOD QR KLINIKAL',
      'ai_check_btn': 'SEMAKAN INTERAKSI KLINIKAL AI',
      'ai_checking': 'MENGANALISIS DENGAN AI NEMOTRON...',
      'ai_card_title': 'Nota Keselamatan Klinikal AI Nemotron',
      'ai_consent_title': 'Semakan AI Klinikal (Pilihan)',
      'ai_consent_body':
          'Hanya senarai ubat tanpa nama dan rekod alahan akan dihantar ke NVIDIA Nemotron 3.5 Super VL. Nama, umur, dan identiti peribadi kekal 100% luar talian. Teruskan?',
      'proceed': 'Teruskan',
      'cancel': 'Batal',
      'close': 'Tutup',
    },
    'ar': {
      'disclaimer': 'الجواز الطبي • سجل الأدوية المدخل من قبل المريض',
      'allergy_prefix': 'حساسية الأدوية',
      'nkda': 'لا توجد حساسية معروفة للأدوية (NKDA)',
      'age': 'العمر',
      'yrs': 'سنة',
      'gender': 'الجنس',
      'weight': 'الوزن',
      'active_meds': 'الأدوية النشطة الحالية',
      'no_meds': 'لا توجد أدوية نشطة مسجلة حالياً.',
      'brand': 'الاسم التجاري',
      'source': 'المصدر',
      'label_btn': 'الملصق',
      'export_pdf': 'تصدير PDF / مشاركة التقرير',
      'show_qr': 'عرض رمز QR الطبي',
      'ai_check_btn': 'فحص التفاعلات الدوائية بالذكاء الاصطناعي',
      'ai_checking': 'جاري التحليل بواسطة NEMOTRON AI...',
      'ai_card_title': 'ملاحظة السلامة السريرية من Nemotron AI',
      'ai_consent_title': 'فحص سريري اختياري بالذكاء الاصطناعي',
      'ai_consent_body':
          'سيتم إرسال قائمة الأدوية والحساسية مجهولة الهوية فقط إلى NVIDIA Nemotron 3.5 Super VL. تبقى بياناتك الشخصية غير متصلة بالإنترنت بنسبة 100%. متابعة؟',
      'proceed': 'متابعة',
      'cancel': 'إغلاق',
      'close': 'إغلاق',
    },
  };

  String _t(String key) => _uiText[_clinicalLang]?[key] ?? _uiText['en']![key]!;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }

  Future<void> _runClinicalAiCheck() async {
    if (widget.medications.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t('no_meds'))),
      );
      return;
    }

    final bool? consent = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.auto_awesome, color: AppTheme.primaryTeal),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _t('ai_consent_title'),
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Text(_t('ai_consent_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_t('cancel')),
          ),
          FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: AppTheme.primaryTeal),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(_t('proceed')),
          ),
        ],
      ),
    );

    if (consent != true) return;

    setState(() => _isCheckingAi = true);

    try {
      // Hantar hanya maklumat ubat & dos tanpa nama/identiti pesakit
      final medSummaries = widget.medications
          .map((m) =>
              '${m.genericName} (${m.dosageAmount}, ${m.frequencyCode}, ${m.mealRelation})')
          .toList();

      final result = await NemotronAiService.checkClinicalInteractions(
        medSummaries,
        widget.profile.allergies ?? '',
      );

      if (!mounted) return;
      setState(() => _aiClinicalSummary = result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('AI Check Error: $e'),
          backgroundColor: AppTheme.alertRed,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isCheckingAi = false);
      }
    }
  }

  void _showOriginalImageDialog(String title, String imagePath) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(title, style: const TextStyle(fontSize: 16)),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context)),
              ],
            ),
            InteractiveViewer(
              child: Image.file(File(imagePath), fit: BoxFit.contain),
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileQrDialog() {
    final cleanMeds = widget.medications
        .where((m) => !m.genericName.trim().startsWith('{'))
        .take(6)
        .toList();

    final buffer = StringBuffer()
      ..writeln('MEDPASS CARE SUMMARY')
      ..writeln('Patient: ${widget.profile.fullName}')
      ..writeln('Allergies: ${widget.profile.allergies ?? 'NKDA'}')
      ..writeln('Medications:');

    if (cleanMeds.isEmpty) {
      buffer.writeln('- None');
    } else {
      for (int i = 0; i < cleanMeds.length; i++) {
        final m = cleanMeds[i];
        final name = m.genericName.length > 28
            ? '${m.genericName.substring(0, 28)}...'
            : m.genericName;
        final freq = m.frequencyCode ?? m.scheduleType;
        buffer.writeln('${i + 1}. $name | ${m.dosageAmount} | $freq');
      }
    }

    final qrPayload = buffer.toString().trim();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('MedPass Clinical QR'),
        content: SizedBox(
          width: 260,
          height: 260,
          child: Center(
            child: QrImageView(
                data: qrPayload, version: QrVersions.auto, size: 240),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(_t('close'))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasAllergy = widget.profile.allergies != null &&
        widget.profile.allergies!.trim().isNotEmpty;
    final isArabic = _clinicalLang == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.clinicalSummaryShort,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          SegmentedButton<String>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 6),
            ),
            segments: const [
              ButtonSegment(value: 'en', label: Text('EN')),
              ButtonSegment(value: 'ms', label: Text('BM')),
              ButtonSegment(value: 'ar', label: Text('AR')),
            ],
            selected: {_clinicalLang},
            onSelectionChanged: (val) =>
                setState(() => _clinicalLang = val.first),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
// Penafian Telus
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              color: Colors.grey.shade200,
              child: Text(
                _t('disclaimer'),
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4),
              ),
            ),
            const SizedBox(height: 10),
// 1. Zon Amaran Alahan
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: hasAllergy ? AppTheme.alertRed : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color:
                        hasAllergy ? AppTheme.alertRed : Colors.grey.shade400,
                    width: 1.5),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: hasAllergy ? Colors.white : Colors.black87,
                      size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      hasAllergy
                          ? '${_t('allergy_prefix')}: ${widget.profile.allergies!.toUpperCase()}'
                          : _t('nkda'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: hasAllergy ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
// 2. Maklumat Pesakit & Penyakit Kronik
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.profile.fullName.toUpperCase(),
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_t('age')}: ${widget.profile.calculatedAge ?? "-"} ${_t('yrs')}  •  ${_t('gender')}: ${widget.profile.gender ?? "-"}  •  ${_t('weight')}: ${widget.profile.weightKg ?? "-"} kg',
                      style:
                          const TextStyle(fontSize: 15, color: Colors.black87),
                    ),
                    if (widget.profile.chronicConditions.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: widget.profile.chronicConditions
                            .map((c) => Chip(
                                  label: Text(c,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  backgroundColor: Colors.teal.shade50,
                                ))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
// 3. Senarai Ubat Aktif
            Text(
              '${_t('active_meds')} (${widget.medications.length})',
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryNavy),
            ),
            const SizedBox(height: 8),
            if (widget.medications.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  _t('no_meds'),
                  style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black54,
                      fontStyle: FontStyle.italic),
                ),
              ),
            ...widget.medications.map((med) {
              final freqText = ClinicalConstants.getFrequencyText(
                  med.frequencyCode, _clinicalLang);
              final mealText = ClinicalConstants.getMealText(
                  med.mealRelation, _clinicalLang);
              final hasPhoto = med.labelImagePath != null &&
                  File(med.labelImagePath!).existsSync();
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  med.genericName,
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900),
                                ),
                                if (med.brandName != null &&
                                    med.brandName!.isNotEmpty)
                                  Text(
                                      '${_t('brand')}: ${med.brandName} (${med.dosageForm})',
                                      style: const TextStyle(
                                          fontSize: 14, color: Colors.black54)),
                              ],
                            ),
                          ),
                          if (hasPhoto)
                            OutlinedButton.icon(
                              onPressed: () => _showOriginalImageDialog(
                                  med.genericName, med.labelImagePath!),
                              icon: const Icon(Icons.photo_camera, size: 18),
                              label: Text(_t('label_btn')),
                            ),
                        ],
                      ),
                      const Divider(),
                      Text(
                        '${med.dosageAmount}  —  $freqText  —  $mealText',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryTeal),
                      ),
                      if (med.dispensingAgency != null &&
                          med.dispensingAgency!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${_t('source')}: ${med.dispensingAgency}',
                            style: const TextStyle(
                                fontSize: 13, color: Colors.black54),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
// Kad Keputusan AI Klinikal (Muncul selepas semakan selesai)
            if (_aiClinicalSummary != null &&
                _aiClinicalSummary!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.primaryTeal.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.primaryTeal, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome,
                            color: AppTheme.primaryTeal, size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _t('ai_card_title'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.primaryNavy,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _aiClinicalSummary!,
                      style: const TextStyle(fontSize: 15, height: 1.45),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
// 4. Butang Eksport PDF, Tunjuk QR & Semakan Klinikal AI
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryTeal,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                PdfExportService.instance.generateAndShareClinicalReport(
                  profile: widget.profile,
                  medications: widget.medications,
                  langCode: _clinicalLang,
                );
              },
              icon: const Icon(Icons.picture_as_pdf),
              label: Text(_t('export_pdf')),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 58)),
              onPressed: _showProfileQrDialog,
              icon: const Icon(Icons.qr_code_2),
              label: Text(_t('show_qr'),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 58),
                foregroundColor: AppTheme.primaryNavy,
                side: const BorderSide(color: AppTheme.primaryTeal, width: 2),
              ),
              onPressed: _isCheckingAi ? null : _runClinicalAiCheck,
              icon: _isCheckingAi
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome, color: AppTheme.primaryTeal),
              label: Text(
                _isCheckingAi ? _t('ai_checking') : _t('ai_check_btn'),
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
