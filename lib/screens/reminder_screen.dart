import 'package:flutter/material.dart';
import '../models/medicine.dart';
import '../models/reminder.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../services/smartwatch_service.dart';
import '../models/caretaker.dart';
import '../widgets/custom_button.dart';
import '../widgets/reminder_tile.dart';

class ReminderScreen extends StatefulWidget {
  final Medicine medicine;
  const ReminderScreen({super.key, required this.medicine});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final _dbService = DatabaseService();
  final _notificationService = NotificationService();
  final _watchService = SmartwatchService();

  List<Reminder> _reminders = [];
  bool _loading = true;
  TimeOfDay _selectedTime = TimeOfDay.now();

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    final reminders = await _dbService.getReminders(widget.medicine.id);
    if (!mounted) return;
    setState(() {
      _reminders = reminders;
      _loading = false;
    });
  }

  Future<void> _addReminder() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked == null || !mounted) return;

    setState(() => _selectedTime = picked);

    final timeStr = picked.format(context);
    final reminder = Reminder(
      id: _dbService.newReminderId(),
      medicineId: widget.medicine.id,
      time: timeStr,
    );

    await _dbService.addReminder(reminder);

    await _notificationService.sendReminder(widget.medicine.name, timeStr);

    _watchService.sendVibration(
        'Reminder set for ${widget.medicine.name} at $timeStr');

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(
              'Reminder set for ${widget.medicine.name} at $timeStr')),
    );
    _loadReminders();
  }

  Future<void> _markTaken(Reminder r) async {
    await _dbService.updateReminderStatus(r.id, ReminderStatus.taken);
    _loadReminders();
  }

  Future<void> _markMissed(Reminder r, String caretaker1,
      String caretaker2) async {
    await _dbService.updateReminderStatus(r.id, ReminderStatus.missed);

    final caretaker = Caretaker(
      userId: widget.medicine.userId,
      name: 'Caretaker',
      phone1: caretaker1,
      phone2: caretaker2,
    );
    caretaker.sendAlert(
        '⚠️ ${widget.medicine.name} dose at ${r.time} was MISSED!');

    _loadReminders();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Marked as missed. Caretaker alerted!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Reminders — ${widget.medicine.name}',
          style: const TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold, fontSize: 15),
        ),
        leading: const BackButton(color: Colors.black),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [

                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.medication, color: Colors.blue),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.medicine.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          Text(
                            '${widget.medicine.dosage}  •  ${widget.medicine.type}',
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 13),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: CustomButton(
                    label: '+ Add Reminder Time',
                    onPressed: _addReminder,
                  ),
                ),
                const SizedBox(height: 12),

                const Divider(),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Scheduled Reminders',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                ),

                Expanded(
                  child: _reminders.isEmpty
                      ? const Center(
                          child: Text(
                            'No reminders set yet.\nTap "+ Add Reminder Time" above.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _reminders.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1),
                          itemBuilder: (_, i) {
                            final r = _reminders[i];
                            return ReminderTile(
                              reminder: r,
                              onMarkTaken: () => _markTaken(r),
                              onMarkMissed: () => _markMissed(
                                  r,
                                  '',
                                  ''),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}