import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../l10n/app_localizations.dart';
import '../../core/constants/app_theme.dart';
import '../../core/database/database_helper.dart';
import '../../models/appointment_model.dart';

class AddAppointmentScreen extends StatefulWidget {
  final String profileId;

  const AddAppointmentScreen({super.key, required this.profileId});

  @override
  State<AddAppointmentScreen> createState() => _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  final _facilityController = TextEditingController();
  final _departmentController = TextEditingController();
  final _notesController = TextEditingController();

  String _appointmentType = 'DOCTOR_CONSULT';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 30);
  bool _fastingRequired = false;

  Future<void> _saveAppointment() async {
    if (!_formKey.currentState!.validate()) return;

    final combinedDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final appt = AppointmentModel(
      id: _uuid.v4(),
      profileId: widget.profileId,
      appointmentType: _appointmentType,
      facilityName: _facilityController.text.trim(),
      departmentName: _departmentController.text.trim().isEmpty
          ? null
          : _departmentController.text.trim(),
      appointmentDatetime: combinedDateTime.toIso8601String(),
      fastingRequired: _fastingRequired,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdAt: DateTime.now().toIso8601String(),
    );

    await DatabaseHelper.instance.insertAppointment(appt);

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.addApptTitle)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              value: _appointmentType,
              decoration: InputDecoration(
                  labelText: l10n.apptTypeLabel,
                  border: const OutlineInputBorder()),
              items: [
                DropdownMenuItem(
                    value: 'DOCTOR_CONSULT', child: Text(l10n.typeDoctor)),
                DropdownMenuItem(
                    value: 'PHARMACY_REFILL', child: Text(l10n.typePharmacy)),
                DropdownMenuItem(value: 'LAB_TEST', child: Text(l10n.typeLab)),
                DropdownMenuItem(
                    value: 'DIALYSIS', child: Text(l10n.typeDialysis)),
              ],
              onChanged: (val) => setState(() => _appointmentType = val!),
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _facilityController,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                labelText: l10n.facilityNameLabel,
                border: const OutlineInputBorder(),
              ),
              validator: (val) =>
                  (val == null || val.trim().isEmpty) ? '*' : null,
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _departmentController,
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                labelText: l10n.departmentLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Pemilih Tarikh & Masa Janji Temu
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade400),
              ),
              leading: const Icon(Icons.event_available,
                  size: 32, color: AppTheme.primaryNavy),
              title: Text(l10n.apptDateTimeLabel,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                '${_selectedDate.toIso8601String().substring(0, 10)}  •  ${_selectedTime.format(context)}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              onTap: () async {
                final pickedDate = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 730)),
                );
                if (pickedDate != null && mounted) {
                  final pickedTime = await showTimePicker(
                      context: context, initialTime: _selectedTime);
                  setState(() {
                    _selectedDate = pickedDate;
                    if (pickedTime != null) _selectedTime = pickedTime;
                  });
                }
              },
            ),
            const SizedBox(height: 14),

            SwitchListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              title: Text(l10n.fastingSwitchLabel,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              value: _fastingRequired,
              activeColor: AppTheme.alertRed,
              onChanged: (val) => setState(() => _fastingRequired = val),
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _notesController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: l10n.apptNotesLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryNavy,
                foregroundColor: Colors.white,
              ),
              onPressed: _saveAppointment,
              icon: const Icon(Icons.check_circle, size: 28),
              label: Text(l10n.saveApptBtn),
            ),
          ],
        ),
      ),
    );
  }
}
