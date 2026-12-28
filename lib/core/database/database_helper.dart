import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uuid/uuid.dart';
import '../../models/profile_model.dart';
import '../../models/medication_model.dart';
import '../../models/intake_log_model.dart';
import '../../models/appointment_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  final _uuid = const Uuid();

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('medpass_v1.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        // Wajib diaktifkan supaya ON DELETE CASCADE berfungsi dalam SQLite
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Jadual Profil Pesakit
    await db.execute('''
      CREATE TABLE profiles (
        id TEXT PRIMARY KEY,
        full_name TEXT NOT NULL,
        date_of_birth TEXT,
        gender TEXT,
        weight_kg REAL,
        allergies TEXT,
        chronic_conditions TEXT,
        emergency_contact_name TEXT,
        emergency_contact_phone TEXT,
        ui_mode TEXT DEFAULT 'STANDARD',
        is_settings_locked INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // 2. Jadual Rekod Ubat & Bukti Visual
    await db.execute('''
      CREATE TABLE medications (
        id TEXT PRIMARY KEY,
        profile_id TEXT NOT NULL,
        generic_name TEXT NOT NULL,
        brand_name TEXT,
        dosage_form TEXT NOT NULL,
        dosage_amount TEXT NOT NULL,
        meal_relation TEXT DEFAULT 'ANY',
        frequency_code TEXT,
        schedule_type TEXT NOT NULL,
        interval_hours INTEGER,
        specific_days TEXT,
        cycle_take_days INTEGER,
        cycle_rest_days INTEGER,
        start_date TEXT NOT NULL,
        end_date TEXT,
        remaining_stock REAL,
        dispensing_agency TEXT,
        dispensed_date TEXT,
        input_source TEXT DEFAULT 'MANUAL',
        label_image_path TEXT,
        box_pill_image_path TEXT,
        notes TEXT,
        is_active INTEGER DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES profiles (id) ON DELETE CASCADE
      )
    ''');

    // 3. Jadual Slot Waktu Penggera
    await db.execute('''
      CREATE TABLE medication_schedules (
        id TEXT PRIMARY KEY,
        medication_id TEXT NOT NULL,
        alarm_time TEXT NOT NULL,
        system_alarm_id INTEGER UNIQUE,
        is_enabled INTEGER DEFAULT 1,
        FOREIGN KEY (medication_id) REFERENCES medications (id) ON DELETE CASCADE
      )
    ''');

    // 4. Jadual Log Kepatuhan Pengambilan Ubat
    await db.execute('''
      CREATE TABLE intake_logs (
        id TEXT PRIMARY KEY,
        medication_id TEXT NOT NULL,
        profile_id TEXT NOT NULL,
        scheduled_time TEXT,
        actual_taken_time TEXT NOT NULL,
        status TEXT NOT NULL,
        logged_by TEXT DEFAULT 'SELF',
        next_safe_dose_time TEXT,
        FOREIGN KEY (medication_id) REFERENCES medications (id) ON DELETE CASCADE
      )
    ''');

    // 5. Jadual Janji Temu Klinik & Refill Farmasi
    await db.execute('''
      CREATE TABLE appointments (
        id TEXT PRIMARY KEY,
        profile_id TEXT NOT NULL,
        appointment_type TEXT NOT NULL,
        facility_name TEXT NOT NULL,
        department_name TEXT,
        appointment_datetime TEXT NOT NULL,
        fasting_required INTEGER DEFAULT 0,
        reminder_hours_before INTEGER DEFAULT 24,
        notes TEXT,
        is_completed INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES profiles (id) ON DELETE CASCADE
      )
    ''');

    // 6. Jadual Bacaan Vital & Simptom (Suhu, Gula, Tekanan Darah)
    await db.execute('''
      CREATE TABLE health_vitals (
        id TEXT PRIMARY KEY,
        profile_id TEXT NOT NULL,
        vital_type TEXT NOT NULL,
        value_primary REAL,
        value_secondary REAL,
        unit TEXT,
        context TEXT,
        recorded_at TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES profiles (id) ON DELETE CASCADE
      )
    ''');
  }

  // ============================================================================
  // OPERASI PROFIL (PROFILES)
  // ============================================================================
  Future<void> insertProfile(ProfileModel profile) async {
    final db = await database;
    final count = await db.update(
      'profiles',
      profile.toMap(),
      where: 'id = ?',
      whereArgs: [profile.id],
    );
    if (count == 0) {
      await db.insert('profiles', profile.toMap());
    }
  }

  Future<List<ProfileModel>> getAllProfiles() async {
    final db = await instance.database;
    final result = await db.query('profiles', orderBy: 'created_at ASC');
    return result.map((map) => ProfileModel.fromMap(map)).toList();
  }

  // ============================================================================
  // OPERASI UBAT & JADUAL PENGGERA (MEDICATIONS + SCHEDULES)
  // ============================================================================

  Future<void> insertMedicationWithSchedules(MedicationModel med) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      await txn.insert('medications', med.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
      // Padam jadual lama jika kemas kini
      await txn.delete('medication_schedules',
          where: 'medication_id = ?', whereArgs: [med.id]);

      for (int i = 0; i < med.alarmTimes.length; i++) {
        // Jana ID integer unik untuk Android Exact AlarmManager
        final int alarmIntId = (med.id.hashCode + i).abs() % 2147483647;
        await txn.insert('medication_schedules', {
          'id': _uuid.v4(),
          'medication_id': med.id,
          'alarm_time': med.alarmTimes[i],
          'system_alarm_id': alarmIntId,
          'is_enabled': 1,
        });
      }
    });
  }

  Future<List<MedicationModel>> getActiveMedicationsByProfile(
      String profileId) async {
    final db = await instance.database;
    final medMaps = await db.query(
      'medications',
      where: 'profile_id = ? AND is_active = 1',
      whereArgs: [profileId],
      orderBy: 'created_at DESC',
    );

    List<MedicationModel> medications = [];
    for (var map in medMaps) {
      final scheduleMaps = await db.query(
        'medication_schedules',
        where: 'medication_id = ? AND is_enabled = 1',
        whereArgs: [map['id']],
        orderBy: 'alarm_time ASC',
      );
      final times = scheduleMaps.map((s) => s['alarm_time'] as String).toList();
      medications.add(MedicationModel.fromMap(map, alarmTimes: times));
    }
    return medications;
  }

  // ============================================================================
  // OPERASI LOG PENGAMBILAN & KEPATUHAN (INTAKE LOGS)
  // ============================================================================

  Future<void> recordMedicationIntake(IntakeLogModel log,
      {double? deductStockBy}) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      await txn.insert('intake_logs', log.toMap());

      // Tolak baki stok ubat secara automatik jika status = TAKEN
      if (log.status == 'TAKEN' && deductStockBy != null && deductStockBy > 0) {
        await txn.rawUpdate('''
          UPDATE medications 
          SET remaining_stock = MAX(0, COALESCE(remaining_stock, 0) - ?) 
          WHERE id = ? AND remaining_stock IS NOT NULL
        ''', [deductStockBy, log.medicationId]);
      }
    });
  }

  Future<List<IntakeLogModel>> getRecentLogsForDoctor(String profileId,
      {int days = 7}) async {
    final db = await instance.database;
    final cutoffDate =
        DateTime.now().subtract(Duration(days: days)).toIso8601String();
    final result = await db.query(
      'intake_logs',
      where: 'profile_id = ? AND actual_taken_time >= ?',
      whereArgs: [profileId, cutoffDate],
      orderBy: 'actual_taken_time DESC',
    );
    return result.map((map) => IntakeLogModel.fromMap(map)).toList();
  }

  // ============================================================================
  // OPERASI JANJI TEMU KLINIK & FARMASI (APPOINTMENTS)
  // ============================================================================

  Future<void> insertAppointment(AppointmentModel appointment) async {
    final db = await instance.database;
    await db.insert('appointments', appointment.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<AppointmentModel>> getUpcomingAppointments(
      String profileId) async {
    final db = await instance.database;
    final nowIso = DateTime.now().toIso8601String();
    final result = await db.query(
      'appointments',
      where:
          'profile_id = ? AND is_completed = 0 AND appointment_datetime >= ?',
      whereArgs: [profileId, nowIso],
      orderBy: 'appointment_datetime ASC',
    );
    return result.map((map) => AppointmentModel.fromMap(map)).toList();
  }
}
