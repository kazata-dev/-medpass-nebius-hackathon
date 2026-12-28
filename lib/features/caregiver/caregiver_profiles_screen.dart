import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../l10n/app_localizations.dart';
import '../../core/constants/app_theme.dart';
import '../../core/database/database_helper.dart';
import '../../models/profile_model.dart';

class CaregiverProfilesScreen extends StatefulWidget {
  final ProfileModel currentProfile;

  const CaregiverProfilesScreen({super.key, required this.currentProfile});

  @override
  State<CaregiverProfilesScreen> createState() =>
      _CaregiverProfilesScreenState();
}

class _CaregiverProfilesScreenState extends State<CaregiverProfilesScreen> {
  final _uuid = const Uuid();
  List<ProfileModel> _profiles = [];
  late ProfileModel _selectedProfile;
  bool _isLoading = true;

  final List<String> _commonConditions = [
    'Diabetes Type 2',
    'Hypertension',
    'Asthma',
    'Gout',
    'CKD (Kidney)',
    'Heart Disease',
    'Thalassemia / Anemia',
  ];

  @override
  void initState() {
    super.initState();
    _selectedProfile = widget.currentProfile;
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    setState(() => _isLoading = true);
    final list = await DatabaseHelper.instance.getAllProfiles();
    setState(() {
      _profiles = list;
      _selectedProfile = list.firstWhere(
        (p) => p.id == _selectedProfile.id,
        orElse: () => list.first,
      );
      _isLoading = false;
    });
  }

  Future<void> _toggleElderlyLock(bool lockValue) async {
    final l10n = AppLocalizations.of(context)!;
    final updated = ProfileModel(
      id: _selectedProfile.id,
      fullName: _selectedProfile.fullName,
      dateOfBirth: _selectedProfile.dateOfBirth,
      gender: _selectedProfile.gender,
      weightKg: _selectedProfile.weightKg,
      allergies: _selectedProfile.allergies,
      chronicConditions: _selectedProfile.chronicConditions,
      emergencyContactName: _selectedProfile.emergencyContactName,
      emergencyContactPhone: _selectedProfile.emergencyContactPhone,
      uiMode: lockValue ? 'ELDERLY_SIMPLE' : 'STANDARD',
      isSettingsLocked: lockValue,
      createdAt: _selectedProfile.createdAt,
      updatedAt: DateTime.now().toIso8601String(),
    );

    await DatabaseHelper.instance.insertProfile(updated);
    await _loadProfiles();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text('🔒 ${l10n.elderlyLockTitle}: ${lockValue ? "ON" : "OFF"}'),
        backgroundColor:
            lockValue ? AppTheme.primaryNavy : AppTheme.primaryTeal,
      ),
    );
  }

  void _openProfileEditor({ProfileModel? existingProfile}) {
    final l10n = AppLocalizations.of(context)!;
    final isNew = existingProfile == null;
    final nameCtrl =
        TextEditingController(text: existingProfile?.fullName ?? '');
    final dobCtrl =
        TextEditingController(text: existingProfile?.dateOfBirth ?? '');
    final weightCtrl = TextEditingController(
      text: existingProfile?.weightKg != null
          ? existingProfile!.weightKg.toString()
          : '',
    );
    final allergyCtrl =
        TextEditingController(text: existingProfile?.allergies ?? '');
    final emergencyPhoneCtrl = TextEditingController(
        text: existingProfile?.emergencyContactPhone ?? '');

    String gender = existingProfile?.gender ?? 'MALE';
    List<String> selectedConditions =
        List<String>.from(existingProfile?.chronicConditions ?? []);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: ListView(
                shrinkWrap: true,
                children: [
                  Text(
                    isNew
                        ? l10n.addFamilyProfileTitle
                        : l10n.editClinicalInfoTitle,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.patientFullNameLabel,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: dobCtrl,
                          readOnly: true,
                          decoration: InputDecoration(
                            labelText: l10n.dobLabel,
                            hintText: 'YYYY-MM-DD',
                            suffixIcon: const Icon(Icons.calendar_today),
                            border: const OutlineInputBorder(),
                          ),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime(1965, 1, 1),
                              firstDate: DateTime(1920),
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              setModalState(() {
                                dobCtrl.text =
                                    picked.toIso8601String().substring(0, 10);
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: weightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: InputDecoration(
                            labelText: l10n.weightLabel,
                            hintText: '62.5',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: gender,
                    decoration: InputDecoration(
                        labelText: l10n.genderLabel,
                        border: const OutlineInputBorder()),
                    items: [
                      DropdownMenuItem(
                          value: 'MALE', child: Text(l10n.maleOption)),
                      DropdownMenuItem(
                          value: 'FEMALE', child: Text(l10n.femaleOption)),
                    ],
                    onChanged: (val) => setModalState(() => gender = val!),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: allergyCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.allergiesLabel,
                      filled: true,
                      fillColor: Colors.red.shade50,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.chronicHistoryLabel,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: _commonConditions.map((condition) {
                      final isSelected = selectedConditions.contains(condition);
                      return FilterChip(
                        label: Text(condition),
                        selected: isSelected,
                        selectedColor: Colors.teal.shade100,
                        onSelected: (bool selected) {
                          setModalState(() {
                            if (selected) {
                              selectedConditions.add(condition);
                            } else {
                              selectedConditions.remove(condition);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: emergencyPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: l10n.emergencyPhoneLabel,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryTeal,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      if (nameCtrl.text.trim().isEmpty) return;
                      final now = DateTime.now().toIso8601String();
                      final profileToSave = ProfileModel(
                        id: existingProfile?.id ?? _uuid.v4(),
                        fullName: nameCtrl.text.trim(),
                        dateOfBirth: dobCtrl.text.trim().isEmpty
                            ? null
                            : dobCtrl.text.trim(),
                        gender: gender,
                        weightKg: double.tryParse(weightCtrl.text.trim()),
                        allergies: allergyCtrl.text.trim().isEmpty
                            ? null
                            : allergyCtrl.text.trim(),
                        chronicConditions: selectedConditions,
                        emergencyContactPhone:
                            emergencyPhoneCtrl.text.trim().isEmpty
                                ? null
                                : emergencyPhoneCtrl.text.trim(),
                        uiMode: existingProfile?.uiMode ?? 'STANDARD',
                        isSettingsLocked:
                            existingProfile?.isSettingsLocked ?? false,
                        createdAt: existingProfile?.createdAt ?? now,
                        updatedAt: now,
                      );
                      await DatabaseHelper.instance
                          .insertProfile(profileToSave);
                      if (!mounted) return;
                      Navigator.pop(context);
                      setState(() => _selectedProfile = profileToSave);
                      _loadProfiles();
                    },
                    icon: const Icon(Icons.check),
                    label: Text(l10n.saveProfileBtn),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.pop(context, _selectedProfile);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.familyProfilesTitle),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, _selectedProfile),
          ),
          actions: [
            TextButton.icon(
              onPressed: () => _openProfileEditor(),
              icon: const Icon(Icons.person_add),
              label: Text(l10n.addMemberBtn,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.selectActiveProfile,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryNavy),
            ),
            const SizedBox(height: 8),
            ..._profiles.map((prof) {
              final isSelected = prof.id == _selectedProfile.id;
              return Card(
                elevation: 0,
                color: isSelected ? Colors.teal.shade50 : AppTheme.surfaceWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: isSelected
                        ? AppTheme.primaryTeal
                        : Colors.grey.shade300,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isSelected
                        ? AppTheme.primaryTeal
                        : Colors.grey.shade300,
                    foregroundColor: isSelected ? Colors.white : Colors.black87,
                    child: const Icon(Icons.person),
                  ),
                  title: Text(prof.fullName,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 18)),
                  subtitle: Text(
                    '${l10n.allergyShort}: ${prof.allergies ?? l10n.noneText} • ${l10n.conditionsShort}: ${prof.chronicConditions.length}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit, color: AppTheme.primaryNavy),
                    onPressed: () => _openProfileEditor(existingProfile: prof),
                  ),
                  onTap: () => setState(() => _selectedProfile = prof),
                ),
              );
            }),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceWhite,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: AppTheme.primaryNavy.withValues(alpha: 0.3),
                    width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.lock_person,
                          size: 28, color: AppTheme.primaryNavy),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.elderlyLockTitle,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                      ),
                      Switch(
                        value: _selectedProfile.isSettingsLocked,
                        activeColor: AppTheme.primaryTeal,
                        onChanged: _toggleElderlyLock,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.elderlyLockDesc,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
