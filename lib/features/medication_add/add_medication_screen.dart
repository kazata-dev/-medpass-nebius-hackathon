import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_theme.dart';
import '../../core/database/database_helper.dart';
import '../../core/services/alarm_service.dart';
import '../../core/services/nemotron_ai_service.dart';
import '../../core/services/ocr_service.dart';
import '../../models/medication_model.dart';
import '../../l10n/app_localizations.dart';

class AddMedicationScreen extends StatefulWidget {
  final String profileId;

  const AddMedicationScreen({super.key, required this.profileId});

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();
  final _imagePicker = ImagePicker();

  final _genericController = TextEditingController();
  final _brandController = TextEditingController();
  final _dosageAmountController = TextEditingController();
  final _agencyController = TextEditingController();

  String _mealRelation = 'AFTER_MEAL';
  String _frequencyCode = 'BD';
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);
  String? _savedLabelImagePath;
  String _inputSource = 'MANUAL';
  bool _isScanning = false;
  bool _isAiAnalyzing = false;
  String? _aiSimpleExplanation;

  String _tr(String en, String ms, String ar) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'ms') return ms;
    if (code == 'ar') return ar;
    return en;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dosageAmountController.text.isEmpty) {
      _dosageAmountController.text =
          AppLocalizations.of(context)!.defaultDosageValue;
    }
  }

  // ============================================================================
  // 1. IMBASAN KAMERA OCR (OFFLINE)
  // ============================================================================
  Future<void> _scanWithCameraOcr() async {
    setState(() => _isScanning = true);
    final result = await OcrService.instance.captureAndExtractLabel();
    setState(() => _isScanning = false);

    if (result != null) {
      setState(() {
        _savedLabelImagePath = result.savedImagePath;
        _inputSource = 'OCR_CAMERA';
        if (result.detectedFacility != null) {
          _agencyController.text = result.detectedFacility!;
        }
        final firstLine = result.extractedText.split('\n').firstWhere(
              (l) => l.trim().length > 3,
              orElse: () => '',
            );
        if (_genericController.text.isEmpty && firstLine.isNotEmpty) {
          _genericController.text = firstLine.trim();
        }
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _tr(
              'Label captured. Verify details before saving.',
              'Label disimpan. Sahkan maklumat sebelum simpan.',
              'تم حفظ الملصق. يرجى التحقق قبل الحفظ.',
            ),
          ),
          backgroundColor: AppTheme.primaryNavy,
        ),
      );
    }
  }

  // ============================================================================
  // 1B. IMBASAN PINTAR NVIDIA NEMOTRON 3.5 SUPER VL (OPT-IN AI)
  // ============================================================================
  Future<void> _scanWithNemotronVisionAi() async {
    final bool? consent = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.auto_awesome, color: AppTheme.primaryTeal),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _tr(
                  'Nemotron Vision AI (Opt-In)',
                  'AI Penglihatan Nemotron (Pilihan)',
                  'ذكاء Nemotron البصري (اختياري)',
                ),
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Text(
          _tr(
            'Privacy Notice: Only the medication label photo will be sent to NVIDIA Nemotron 3.5 Super VL on Nebius Token Factory to auto-fill dosage and explain usage. Your personal profile remains 100% offline on this device. Proceed?',
            'Notis Privasi: Hanya gambar label ubat akan dihantar ke NVIDIA Nemotron 3.5 Super VL untuk mengisi dos dan menerangkan kegunaan. Profil peribadi anda kekal 100% luar talian. Teruskan?',
            'إشعار الخصوصية: سيتم إرسال صورة ملصق الدواء فقط إلى NVIDIA Nemotron 3.5 Super VL. تبقى بياناتك الشخصية غير متصلة بالإنترنت بنسبة 100%. متابعة؟',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_tr('Cancel', 'Batal', 'إلغاء')),
          ),
          FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: AppTheme.primaryTeal),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(_tr('Continue', 'Teruskan', 'متابعة')),
          ),
        ],
      ),
    );

    if (consent != true) return;

    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading:
                  const Icon(Icons.camera_alt, color: AppTheme.primaryNavy),
              title: Text(_tr('Take Photo of Medication Label',
                  'Ambil Gambar Label Ubat', 'التقاط صورة لملصق الدواء')),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading:
                  const Icon(Icons.photo_library, color: AppTheme.primaryTeal),
              title: Text(_tr('Choose from Gallery', 'Pilih dari Galeri',
                  'اختر من المعرض')),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final XFile? pickedFile = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1280,
    );

    if (pickedFile == null) return;

    setState(() {
      _isAiAnalyzing = true;
      _savedLabelImagePath = pickedFile.path;
    });

    try {
      final aiResult =
          await NemotronAiService.analyzeLabelForForm(File(pickedFile.path));
      if (!mounted) return;

      setState(() {
        _inputSource = 'NEMOTRON_VISION_AI';
        if (aiResult.genericName.isNotEmpty) {
          _genericController.text = aiResult.genericName;
        }
        if (aiResult.brandName.isNotEmpty) {
          _brandController.text = aiResult.brandName;
        }
        if (aiResult.dosageAmount.isNotEmpty) {
          _dosageAmountController.text = aiResult.dosageAmount;
        }
        _mealRelation = aiResult.mealRelation;
        _frequencyCode = aiResult.frequencyCode;
        if (aiResult.facility.isNotEmpty) {
          _agencyController.text = aiResult.facility;
        }
        _aiSimpleExplanation = aiResult.simpleExplanation;
      });

      _showMessage(
        _tr(
          'Nemotron AI filled the details! Please review before saving.',
          'AI Nemotron telah mengisi butiran! Sila semak sebelum simpan.',
          'قام ذكاء Nemotron بملء التفاصيل! يرجى المراجعة قبل الحفظ.',
        ),
      );
    } catch (e) {
      _showMessage('AI Vision Error: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isAiAnalyzing = false);
      }
    }
  }

  // ============================================================================
  // 2. IMBASAN KOD QR
  // ============================================================================
  Future<void> _openQrScanner() async {
    final String? scannedRaw = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => _QrScannerOverlayPage(
          title: _tr('Scan QR Code', 'Imbas Kod QR', 'مسح رمز QR'),
          hint: _tr(
            'Align QR code within the frame to import schedule.',
            'Halakan kod QR dalam bingkai untuk mengimport jadual.',
            'وجه رمز QR داخل الإطار لاستيراد الجدول.',
          ),
        ),
      ),
    );

    if (scannedRaw == null || scannedRaw.trim().isEmpty) return;

    try {
      final cleanedRaw = scannedRaw
          .trim()
          .replaceAll('“', '"')
          .replaceAll('”', '"')
          .replaceAll('’', "'");

      String patientName = _tr('QR Record', 'Rekod QR', 'سجل QR');
      List<Map<String, String>> parsedMeds = [];

      if (cleanedRaw.startsWith('MEDPASS CARE SUMMARY')) {
        for (final line in cleanedRaw.split('\n')) {
          final trimmed = line.trim();
          if (trimmed.startsWith('Patient:')) {
            patientName = trimmed.substring(8).trim();
          } else if (RegExp(r'^\d+\.\s+').hasMatch(trimmed)) {
            final itemText = trimmed.replaceFirst(RegExp(r'^\d+\.\s+'), '');
            final parts = itemText.split('|').map((e) => e.trim()).toList();
            if (parts.isNotEmpty && parts[0].isNotEmpty) {
              parsedMeds.add({
                'generic': parts[0],
                'dose': parts.length > 1
                    ? parts[1]
                    : AppLocalizations.of(context)!.defaultDosageValue,
                'freq': parts.length > 2 ? parts[2] : 'BD',
              });
            }
          }
        }
      } else {
        final decoded = jsonDecode(cleanedRaw);
        if (decoded is Map<String, dynamic> && decoded['medications'] is List) {
          patientName = (decoded['patient'] ?? patientName).toString();
          for (final item in decoded['medications']) {
            if (item is Map && (item['generic'] ?? '').toString().isNotEmpty) {
              parsedMeds.add({
                'generic': item['generic'].toString().trim(),
                'dose': (item['dose'] ??
                        AppLocalizations.of(context)!.defaultDosageValue)
                    .toString(),
                'freq': (item['freq'] ?? 'BD').toString(),
              });
            }
          }
        }
      }
      if (parsedMeds.isNotEmpty) {
        if (!mounted) return;
        final bool? confirm = await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(
              _tr('Import Schedule', 'Import Jadual', 'استيراد الجدول'),
            ),
            content: Text(
              _tr(
                'Import ${parsedMeds.length} item(s) from "$patientName"?',
                'Import ${parsedMeds.length} rekod daripada "$patientName"?',
                'استيراد ${parsedMeds.length} عنصر من "$patientName"؟',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(_tr('Cancel', 'Batal', 'إلغاء')),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryTeal),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(_tr('Import', 'Import', 'استيراد')),
              ),
            ],
          ),
        );
        if (confirm == true) {
          await _importMedicationsFromQrList(parsedMeds);
        }
      } else {
        setState(() {
          _genericController.text = cleanedRaw;
          _inputSource = 'QR_IMPORT';
        });
        _showMessage(
          _tr(
            'QR data applied. Set time and tap Save.',
            'Data QR dimasukkan. Tetapkan masa dan tekan Simpan.',
            'تم إدراج بيانات QR. حدد الوقت واضغط حفظ.',
          ),
        );
      }
    } catch (_) {
      setState(() {
        _genericController.text = scannedRaw.trim();
        _inputSource = 'QR_IMPORT';
      });
      _showMessage(
        _tr(
          'QR data applied. Set time and tap Save.',
          'Data QR dimasukkan. Tetapkan masa dan tekan Simpan.',
          'تم إدراج بيانات QR. حدد الوقت واضغط حفظ.',
        ),
      );
    }
  }

  Future _importMedicationsFromQrList(List medsList) async {
    final now = DateTime.now();
    int importedCount = 0;
    for (final item in medsList) {
      if (item is! Map) continue;
      final generic = (item['generic'] ?? '').toString().trim();
      if (generic.isEmpty) continue;
      final medId = _uuid.v4();
      final freq = (item['freq'] ?? 'BD').toString();
      final dose =
          (item['dose'] ?? AppLocalizations.of(context)!.defaultDosageValue)
              .toString();
      final med = MedicationModel(
        id: medId,
        profileId: widget.profileId,
        genericName: generic,
        dosageForm: 'TABLET',
        dosageAmount: dose,
        mealRelation: 'AFTER_MEAL',
        frequencyCode: freq,
        scheduleType: 'DAILY',
        startDate: now.toIso8601String().substring(0, 10),
        inputSource: 'QR_IMPORT',
        createdAt: now.toIso8601String(),
        updatedAt: now.toIso8601String(),
        alarmTimes: const ['08:00'],
      );
      await DatabaseHelper.instance.insertMedicationWithSchedules(med);
      final int alarmIntId = medId.hashCode.abs() % 2147483647;
      await AlarmService.instance.scheduleDailyMedicationAlarm(
        alarmId: alarmIntId,
        title: '${_tr('Reminder', 'Peringatan', 'تذكير')}: ${med.genericName}',
        body:
            '${med.dosageAmount} (${AppLocalizations.of(context)!.afterMeal})',
        timeHHMM: '08:00',
      );
      importedCount++;
    }
    if (!mounted) return;
    _showMessage(
      _tr(
        '$importedCount item(s) imported.',
        '$importedCount rekod berjaya diimport.',
        'تم استيراد $importedCount عنصر.',
      ),
    );
    Navigator.pop(context);
  }

  void _showMessage(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppTheme.alertRed : AppTheme.actionGreen,
      ),
    );
  }

// ============================================================================
// 3. SIMPAN REKOD
// ============================================================================
  Future _saveMedication() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      final now = DateTime.now();
      final timeStr =
          '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';
      final medId = _uuid.v4();
      final med = MedicationModel(
        id: medId,
        profileId: widget.profileId,
        genericName: _genericController.text.trim(),
        brandName: _brandController.text.trim().isEmpty
            ? null
            : _brandController.text.trim(),
        dosageForm: 'TABLET',
        dosageAmount: _dosageAmountController.text.trim(),
        mealRelation: _mealRelation,
        frequencyCode: _frequencyCode,
        scheduleType: 'DAILY',
        startDate: now.toIso8601String().substring(0, 10),
        dispensingAgency: _agencyController.text.trim().isEmpty
            ? null
            : _agencyController.text.trim(),
        inputSource: _inputSource,
        labelImagePath: _savedLabelImagePath,
        createdAt: now.toIso8601String(),
        updatedAt: now.toIso8601String(),
        alarmTimes: [timeStr],
      );
      await DatabaseHelper.instance.insertMedicationWithSchedules(med);
      try {
        final int alarmIntId = medId.hashCode.abs() % 2147483647;
        await AlarmService.instance.scheduleDailyMedicationAlarm(
          alarmId: alarmIntId,
          title:
              '${_tr('Reminder', 'Peringatan', 'تذكير')}: ${med.genericName}',
          body: '${med.dosageAmount} (${_mealRelationLabel(_mealRelation)})',
          timeHHMM: timeStr,
        );
      } catch (alarmErr) {
        debugPrint('Alarm skipped: $alarmErr');
      }
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      _showMessage('Error: $e', isError: true);
    }
  }

  String _mealRelationLabel(String code) {
    final l10n = AppLocalizations.of(context)!;
    switch (code) {
      case 'BEFORE_MEAL':
        return l10n.beforeMeal;
      case 'AFTER_MEAL':
        return l10n.afterMeal;
      case 'WITH_MEAL':
        return _tr('With Meal', 'Semasa Makan', 'مع الطعام');
      default:
        return _tr('Any Time', 'Bila-bila Masa', 'في أي وقت');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.addMedTitle)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryNavy,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 64),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: (_isScanning || _isAiAnalyzing)
                        ? null
                        : _scanWithCameraOcr,
                    icon: const Icon(Icons.camera_alt, size: 24),
                    label: Text(
                      _isScanning ? '...' : l10n.scanLabelBtn,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryTeal,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 64),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: _isAiAnalyzing ? null : _openQrScanner,
                    icon: const Icon(Icons.qr_code_scanner, size: 24),
                    label: Text(
                      l10n.scanQrBtn,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
// BUTANG PILIHAN NVIDIA NEMOTRON 3.5 SUPER VL
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryNavy,
                side: const BorderSide(color: AppTheme.primaryTeal, width: 2),
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _isAiAnalyzing ? null : _scanWithNemotronVisionAi,
              icon: _isAiAnalyzing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome, color: AppTheme.primaryTeal),
              label: Text(
                _isAiAnalyzing
                    ? _tr(
                        'Analyzing with Nemotron Vision AI...',
                        'Menganalisis dengan AI Nemotron...',
                        'جاري التحليل بواسطة Nemotron AI...',
                      )
                    : _tr(
                        'SMART SCAN · NEMOTRON VISION AI (OPT-IN)',
                        'IMBASAN PINTAR · NEMOTRON VISION AI',
                        'مسح ذكي · NEMOTRON VISION AI',
                      ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (_aiSimpleExplanation != null &&
                _aiSimpleExplanation!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.primaryTeal.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.primaryTeal),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.medical_information,
                            color: AppTheme.primaryTeal, size: 20),
                        const SizedBox(width: 6),
                        Text(
                          _tr(
                            'Nemotron AI Simple Guide',
                            'Panduan Ringkas AI Nemotron',
                            'دليل مبسط من Nemotron AI',
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _aiSimpleExplanation!,
                      style: const TextStyle(fontSize: 15, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
            if (_savedLabelImagePath != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(_savedLabelImagePath!),
                    height: 150, fit: BoxFit.cover),
              ),
            ],
            const SizedBox(height: 20),
            TextFormField(
              controller: _genericController,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                labelText: l10n.genericNameLabel,
                hintText: 'Metformin 500mg / Paracetamol',
                border: const OutlineInputBorder(),
              ),
              validator: (val) =>
                  (val == null || val.trim().isEmpty) ? '' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _brandController,
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                labelText: l10n.brandNameLabel,
                hintText: 'Panadol / Glucophage',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _dosageAmountController,
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                labelText: l10n.dosageAmountLabel,
                hintText: '1 Tablet / 5 ml',
                border: const OutlineInputBorder(),
              ),
              validator: (val) =>
                  (val == null || val.trim().isEmpty) ? '' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField(
              value: _mealRelation,
              decoration: InputDecoration(
                labelText: l10n.mealTimeLabel,
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(
                  value: 'BEFORE_MEAL',
                  child: Text(l10n.beforeMeal),
                ),
                DropdownMenuItem(
                  value: 'AFTER_MEAL',
                  child: Text(l10n.afterMeal),
                ),
                DropdownMenuItem(
                  value: 'WITH_MEAL',
                  child: Text(_tr('With Meal', 'Semasa Makan', 'مع الطعام')),
                ),
                DropdownMenuItem(
                  value: 'ANY',
                  child: Text(_tr('Any Time', 'Bila-bila Masa', 'في أي وقت')),
                ),
              ],
              onChanged: (val) => setState(() => _mealRelation = val!),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField(
              value: _frequencyCode,
              decoration: InputDecoration(
                labelText: l10n.frequencyLabel,
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(
                  value: 'OD',
                  child: Text(_tr(
                      'OD — 1x Daily', 'OD — 1x Sehari', 'OD — مرة يومياً')),
                ),
                DropdownMenuItem(
                  value: 'BD',
                  child: Text(_tr(
                      'BD — 2x Daily', 'BD — 2x Sehari', 'BD — مرتين يومياً')),
                ),
                DropdownMenuItem(
                  value: 'TDS',
                  child: Text(_tr('TDS — 3x Daily', 'TDS — 3x Sehari',
                      'TDS — 3 مرات يومياً')),
                ),
                DropdownMenuItem(
                  value: 'QID',
                  child: Text(_tr('QID — 4x Daily', 'QID — 4x Sehari',
                      'QID — 4 مرات يومياً')),
                ),
                DropdownMenuItem(
                  value: 'PRN',
                  child: Text(_tr('PRN — As Needed', 'PRN — Bila Perlu',
                      'PRN — عند الحاجة')),
                ),
              ],
              onChanged: (val) => setState(() => _frequencyCode = val!),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _agencyController,
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                labelText: l10n.agencyLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade400),
              ),
              leading: const Icon(Icons.alarm,
                  size: 32, color: AppTheme.primaryTeal),
              title: Text(l10n.alarmTimeLabel,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(_selectedTime.format(context),
                  style: const TextStyle(fontSize: 20)),
              onTap: () async {
                final picked = await showTimePicker(
                    context: context, initialTime: _selectedTime);
                if (picked != null) setState(() => _selectedTime = picked);
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.actionGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: _saveMedication,
              icon: const Icon(Icons.save, size: 28),
              label: Text(l10n.saveScheduleBtn),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// SKRIN OVERLAY PENGIMBAS KOD QR
// ============================================================================
class _QrScannerOverlayPage extends StatefulWidget {
  final String title;
  final String hint;
  const _QrScannerOverlayPage({
    required this.title,
    required this.hint,
  });
  @override
  State<_QrScannerOverlayPage> createState() => _QrScannerOverlayPageState();
}

class _QrScannerOverlayPageState extends State<_QrScannerOverlayPage> {
  final MobileScannerController _controller = MobileScannerController();
  bool _hasPopped = false;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => _controller.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: (BarcodeCapture capture) {
              if (_hasPopped) return;
              for (final barcode in capture.barcodes) {
                final String? rawValue = barcode.rawValue;
                if (rawValue != null && rawValue.isNotEmpty) {
                  _hasPopped = true;
                  Navigator.pop(context, rawValue);
                  break;
                }
              }
            },
          ),
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.primaryTeal, width: 4),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: Card(
              color: Colors.black87,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  widget.hint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
