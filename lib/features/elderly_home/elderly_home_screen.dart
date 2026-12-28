import 'dart:io';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../l10n/app_localizations.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/clinical_constants.dart';
import '../../core/database/database_helper.dart';
import '../../core/services/alarm_service.dart';
import '../../core/services/tts_service.dart';
import '../../models/profile_model.dart';
import '../../models/medication_model.dart';
import '../../models/intake_log_model.dart';
import '../../models/appointment_model.dart';
import '../doctor_view/doctor_summary_screen.dart';
import '../medication_add/add_medication_screen.dart';
import '../caregiver/caregiver_profiles_screen.dart';
import '../caregiver/add_appointment_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ElderlyHomeScreen extends StatefulWidget {
  const ElderlyHomeScreen({super.key});

  @override
  State<ElderlyHomeScreen> createState() => _ElderlyHomeScreenState();
}

class _ElderlyHomeScreenState extends State<ElderlyHomeScreen> {
  final _uuid = const Uuid();
  ProfileModel? _currentProfile;
  List<MedicationModel> _medications = [];
  List<AppointmentModel> _appointments = [];
  int _selectedMedIndex = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String _tr(String en, String ms, String ar) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'ms') return ms;
    if (code == 'ar') return ar;
    return en;
  }

  Future<void> _loadData({String? preferredProfileId}) async {
    setState(() => _isLoading = true);
    try {
      var profiles = await DatabaseHelper.instance
          .getAllProfiles()
          .timeout(const Duration(seconds: 4));

      // 1. CIPTA PROFIL LALAI DAHULU JIKA PANGKALAN DATA MASIH KOSONG
      if (profiles.isEmpty) {
        final now = DateTime.now().toIso8601String();
        final defaultName = mounted
            ? AppLocalizations.of(context)!.defaultProfileName
            : 'Primary User';
        final defaultProfile = ProfileModel(
          id: _uuid.v4(),
          fullName: defaultName,
          uiMode: 'ELDERLY_SIMPLE',
          createdAt: now,
          updatedAt: now,
        );
        await DatabaseHelper.instance.insertProfile(defaultProfile);
        profiles = [defaultProfile];
      }

      // 2. BARU PILIH PROFIL AKTIF (SEKARANG PROFILES DIJAMIN TIDAK KOSONG)
      final prefs = await SharedPreferences.getInstance();
      final savedId = prefs.getString('active_profile_id');
      final targetId = preferredProfileId ?? _currentProfile?.id ?? savedId;

      final activeProfile = profiles.firstWhere(
        (p) => p.id == targetId,
        orElse: () => profiles.first,
      );
      await prefs.setString('active_profile_id', activeProfile.id);

      final meds = await DatabaseHelper.instance
          .getActiveMedicationsByProfile(activeProfile.id);
      final appts = await DatabaseHelper.instance
          .getUpcomingAppointments(activeProfile.id);

      if (!mounted) return;
      setState(() {
        _currentProfile = activeProfile;
        _medications = meds;
        if (_selectedMedIndex >= meds.length) {
          _selectedMedIndex = 0;
        }
        _appointments = appts;
      });
    } catch (e) {
      debugPrint('Error loading data: $e');
      if (_currentProfile == null && mounted) {
        final now = DateTime.now().toIso8601String();
        _currentProfile = ProfileModel(
          id: _uuid.v4(),
          fullName: 'Primary User',
          uiMode: 'ELDERLY_SIMPLE',
          createdAt: now,
          updatedAt: now,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _openCaregiverSettings() async {
    if (_currentProfile == null) return;
    final updatedProfile = await Navigator.push<ProfileModel>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            CaregiverProfilesScreen(currentProfile: _currentProfile!),
      ),
    );
    if (updatedProfile != null) {
      setState(() => _currentProfile = updatedProfile);
      await _loadData(preferredProfileId: updatedProfile.id);
    } else {
      await _loadData(preferredProfileId: _currentProfile!.id);
    }
  }

  Future<void> _confirmDeleteMedication(MedicationModel med) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_tr('Delete Record', 'Padam Rekod', 'حذف السجل')),
        content: Text(
          _tr(
            'Remove "${med.genericName}" from this schedule?',
            'Padam "${med.genericName}" daripada jadual ini?',
            'هل تريد حذف "${med.genericName}" من هذا الجدول؟',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_tr('Cancel', 'Batal', 'إلغاء')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.alertRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(_tr('Delete', 'Padam', 'حذف')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final db = await DatabaseHelper.instance.database;
      await db.delete('medications', where: 'id = ?', whereArgs: [med.id]);
      await AlarmService.instance
          .cancelAlarm(med.id.hashCode.abs() % 2147483647);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _tr('Record deleted.', 'Rekod dipadam.', 'تم حذف السجل.'),
          ),
          backgroundColor: AppTheme.alertRed,
        ),
      );
      _loadData(preferredProfileId: _currentProfile?.id);
    }
  }

  Future<void> _markAsTaken(MedicationModel med) async {
    if (_currentProfile == null) return;
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();

    String? nextSafeIso;
    if (med.scheduleType == 'INTERVAL_HOURS' && med.intervalHours != null) {
      nextSafeIso =
          now.add(Duration(hours: med.intervalHours!)).toIso8601String();
    }

    final log = IntakeLogModel(
      id: _uuid.v4(),
      medicationId: med.id,
      profileId: _currentProfile!.id,
      scheduledTime: med.alarmTimes.isNotEmpty ? med.alarmTimes.first : null,
      actualTakenTime: now.toIso8601String(),
      status: 'TAKEN',
      loggedBy: 'SELF',
      nextSafeDoseTime: nextSafeIso,
    );

    await DatabaseHelper.instance
        .recordMedicationIntake(log, deductStockBy: 1.0);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✓ ${med.genericName} — ${l10n.takenBtn}',
            style: const TextStyle(fontSize: 18)),
        backgroundColor: AppTheme.actionGreen,
        duration: const Duration(seconds: 3),
      ),
    );
    _loadData(preferredProfileId: _currentProfile?.id);
  }

  Future<void> _snoozeMedication(MedicationModel med) async {
    final l10n = AppLocalizations.of(context)!;
    await AlarmService.instance.scheduleSnoozeAlarm(
      alarmId: med.id.hashCode.abs() % 100000,
      title: med.genericName,
      body:
          '${med.dosageAmount} (${ClinicalConstants.getMealText(med.mealRelation, Localizations.localeOf(context).languageCode)})',
      minutes: 15,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text('⏰ ${l10n.snoozeBtn}', style: const TextStyle(fontSize: 18)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final bool isLocked = _currentProfile?.isSettingsLocked ?? false;
    final MedicationModel? currentMed =
        _medications.isNotEmpty ? _medications[_selectedMedIndex] : null;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: Text(
          l10n.appTitle,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
        ),
        actions: [
          // Butang Kunci / Buka Kunci yang Jelas untuk Pengguna Baru
          if (isLocked)
            Padding(
              padding: const EdgeInsets.only(right: 6.0),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.amber.shade800,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: _openCaregiverSettings,
                icon: const Icon(Icons.lock_open_rounded, size: 17),
                label: Text(
                  _tr('Unlock', 'Buka Kunci', 'فتح القفل'),
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 6.0),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryNavy,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                visualDensity: VisualDensity.compact,
              ),
              onPressed: () {
                if (_currentProfile == null) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DoctorSummaryScreen(
                      profile: _currentProfile!,
                      medications: _medications,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.medical_information, size: 18),
              label: Text(
                l10n.doctorViewBtn,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (!isLocked) ...[
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.people_alt,
                  size: 26, color: AppTheme.primaryNavy),
              tooltip: l10n.familyProfilesTitle,
              onPressed: _openCaregiverSettings,
            ),
            const SizedBox(width: 6),
            IconButton(
              padding: const EdgeInsets.only(right: 10),
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.add_circle,
                  size: 28, color: AppTheme.primaryTeal),
              tooltip: l10n.settingsBtn,
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AddMedicationScreen(profileId: _currentProfile!.id),
                  ),
                );
                _loadData(preferredProfileId: _currentProfile?.id);
              },
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cip Nama Profil Aktif (Tekan untuk tukar profil keluarga)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  onTap: _openCaregiverSettings,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppTheme.primaryTeal.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.person_pin,
                            color: AppTheme.primaryTeal, size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _currentProfile?.fullName ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryNavy,
                            ),
                          ),
                        ),
                        if (!isLocked) ...[
                          const SizedBox(width: 8),
                          Text(
                            _tr('Switch Profile ›', 'Tukar Profil ›',
                                'تغيير الملف ›'),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryTeal,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

// Penukar Item jika terdapat lebih daripada 1 jadual ubat
              if (_medications.length > 1)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton.filledTonal(
                        onPressed: _selectedMedIndex > 0
                            ? () => setState(() => _selectedMedIndex--)
                            : null,
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            size: 18),
                      ),
                      Text(
                        '${_selectedMedIndex + 1} / ${_medications.length}',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryNavy),
                      ),
                      IconButton.filledTonal(
                        onPressed: _selectedMedIndex < _medications.length - 1
                            ? () => setState(() => _selectedMedIndex++)
                            : null,
                        icon: const Icon(Icons.arrow_forward_ios_rounded,
                            size: 18),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: currentMed == null
                    ? _buildEmptyState(l10n)
                    : _buildHeroMedicationCard(
                        currentMed, l10n, langCode, isLocked),
              ),
              const SizedBox(height: 14),
              _buildUpcomingAppointmentBanner(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade300, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.medication_liquid,
              size: 80, color: AppTheme.primaryTeal),
          const SizedBox(height: 16),
          Text(
            l10n.noActiveMedsTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.noActiveMedsDesc,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, color: Colors.black87),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryTeal,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (_currentProfile == null) return;
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      AddMedicationScreen(profileId: _currentProfile!.id),
                ),
              );
              _loadData(preferredProfileId: _currentProfile?.id);
            },
            icon: const Icon(Icons.camera_alt, size: 28),
            label: Text(l10n.scanAddMedBtn),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroMedicationCard(MedicationModel med, AppLocalizations l10n,
      String langCode, bool isLocked) {
    final nextTime = med.alarmTimes.isNotEmpty ? med.alarmTimes.first : 'PRN';
    final mealInstruction =
        ClinicalConstants.getMealText(med.mealRelation, langCode);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.primaryTeal, width: 2.5),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryTeal.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '⏰ $nextTime',
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.primaryTeal),
                ),
              ),
              Row(
                children: [
                  IconButton.filledTonal(
                    iconSize: 28,
                    onPressed: () {
                      TtsService.instance.speakInstruction(
                        '${med.genericName}, ${med.dosageAmount}, $mealInstruction',
                        languageCode: langCode,
                      );
                    },
                    icon: const Icon(Icons.volume_up,
                        color: AppTheme.primaryNavy),
                  ),
// Butang Padam Rekod (Hanya muncul apabila skrin tidak dikunci)
                  if (!isLocked) ...[
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.red.shade50,
                      ),
                      iconSize: 26,
                      onPressed: () => _confirmDeleteMedication(med),
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: AppTheme.alertRed),
                    ),
                  ],
                ],
              ),
            ],
          ),
          if (med.labelImagePath != null &&
              File(med.labelImagePath!).existsSync())
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                File(med.labelImagePath!),
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            )
          else
            Container(
              height: 90,
              width: 90,
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.medication,
                  size: 54, color: AppTheme.primaryTeal),
            ),
          Column(
            children: [
              Text(
                med.genericName,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark),
              ),
              if (med.brandName != null && med.brandName!.isNotEmpty)
                Text(
                  '(${med.brandName})',
                  style: const TextStyle(
                      fontSize: 18,
                      color: Colors.black54,
                      fontWeight: FontWeight.w600),
                ),
              const SizedBox(height: 8),
              Text(
                '👉 ${med.dosageAmount}  •  $mealInstruction',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryNavy),
              ),
            ],
          ),
          Column(
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.actionGreen,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 68),
                ),
                onPressed: () => _markAsTaken(med),
                icon: const Icon(Icons.check_circle, size: 30),
                label: Text(l10n.takenBtn,
                    style: const TextStyle(
                        fontSize: 21, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => _snoozeMedication(med),
                child: Text(
                  l10n.snoozeBtn,
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.black54),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingAppointmentBanner() {
    final l10n = AppLocalizations.of(context)!;
    final nextAppt = _appointments.isNotEmpty ? _appointments.first : null;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        if (_currentProfile == null || _currentProfile!.isSettingsLocked) {
          return;
        }
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                AddAppointmentScreen(profileId: _currentProfile!.id),
          ),
        );
        _loadData(preferredProfileId: _currentProfile?.id);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.primaryNavy.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: AppTheme.primaryNavy.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_month,
                size: 30, color: AppTheme.primaryNavy),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                nextAppt != null
                    ? '${nextAppt.facilityName}\n${nextAppt.appointmentDatetime.substring(0, 16)}'
                    : '${l10n.noUpcomingAppt}\n(${l10n.tapToAddAppt})',
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark),
              ),
            ),
            const Icon(Icons.add_circle_outline, color: AppTheme.primaryNavy),
          ],
        ),
      ),
    );
  }
}
