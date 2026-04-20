import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'package:uuid/uuid.dart';
import '../models/user.dart';
import '../models/medicine.dart';
import '../models/reminder.dart';
import '../models/heart_rate.dart';
import '../models/prescription.dart';
import '../utils/constants.dart';

class DatabaseService {
  final SupabaseClient _client = Supabase.instance.client;
  final _uuid = const Uuid();

  Future<void> upsertUser(User user) async {
    await _client.from(AppConstants.usersTable).upsert(user.toMap());
  }

  Future<User?> getUser(String userId) async {
    final data = await _client
        .from(AppConstants.usersTable)
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (data == null) return null;
    return User.fromMap(data);
  }

  Future<void> addMedicine(Medicine medicine) async {
    await _client.from(AppConstants.medicinesTable).insert(medicine.toMap());
  }

  Future<List<Medicine>> getMedicines(String userId) async {
    final data = await _client
        .from(AppConstants.medicinesTable)
        .select()
        .eq('user_id', userId);
    return (data as List).map((e) => Medicine.fromMap(e)).toList();
  }

  Future<void> deleteMedicine(String medicineId) async {
    await _client
        .from(AppConstants.medicinesTable)
        .delete()
        .eq('id', medicineId);
  }

  String newMedicineId() => _uuid.v4();

  Future<void> addReminder(Reminder reminder) async {
    await _client.from(AppConstants.remindersTable).insert(reminder.toMap());
  }

  Future<void> addReminders(List<Reminder> reminders) async {
    if (reminders.isEmpty) return;
    final maps = reminders.map((r) => r.toMap()).toList();
    await _client.from(AppConstants.remindersTable).insert(maps);
  }

  Future<List<Reminder>> getReminders(String medicineId) async {
    final data = await _client
        .from(AppConstants.remindersTable)
        .select()
        .eq('medicine_id', medicineId)
        .order('time', ascending: true);
    return (data as List).map((e) => Reminder.fromMap(e)).toList();
  }

  Future<List<Map<String, dynamic>>> getAllRemindersWithMedicine(
      String userId) async {
    final data = await _client
        .from(AppConstants.remindersTable)
        .select('*, medicines!inner(name, user_id)')
        .eq('medicines.user_id', userId)
        .order('time', ascending: true);
    return (data as List).cast<Map<String, dynamic>>();
  }

  Future<void> updateReminderStatus(
      String reminderId, ReminderStatus status) async {
    await _client
        .from(AppConstants.remindersTable)
        .update({'status': status.name}).eq('id', reminderId);
  }

  Future<void> deleteRemindersForMedicine(String medicineId) async {
    await _client
        .from(AppConstants.remindersTable)
        .delete()
        .eq('medicine_id', medicineId);
  }

  String newReminderId() => _uuid.v4();

  Future<HeartRate> logHeartRate(String userId) async {
    final bpm = 55 + Random().nextInt(60);
    final hr = HeartRate(
      id: _uuid.v4(),
      userId: userId,
      bpm: bpm,
      timestamp: DateTime.now(),
    );
    await _client.from(AppConstants.heartRatesTable).insert(hr.toMap());
    return hr;
  }

  Future<List<HeartRate>> getHeartRates(String userId) async {
    final data = await _client
        .from(AppConstants.heartRatesTable)
        .select()
        .eq('user_id', userId)
        .order('timestamp', ascending: false)
        .limit(10);
    return (data as List).map((e) => HeartRate.fromMap(e)).toList();
  }

  Future<void> savePrescription(Prescription prescription) async {
    await _client
        .from(AppConstants.prescriptionsTable)
        .insert(prescription.toMap());
  }

  Future<List<Prescription>> getPrescriptions(String userId) async {
    final data = await _client
        .from(AppConstants.prescriptionsTable)
        .select()
        .eq('user_id', userId)
        .order('id', ascending: false);
    return (data as List).map((e) => Prescription.fromMap(e)).toList();
  }

  String newId() => _uuid.v4();
}