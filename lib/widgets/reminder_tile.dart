import 'package:flutter/material.dart';
import '../models/reminder.dart';

class ReminderTile extends StatelessWidget {
  final Reminder reminder;
  final VoidCallback? onMarkTaken;
  final VoidCallback? onMarkMissed;

  const ReminderTile({
    super.key,
    required this.reminder,
    this.onMarkTaken,
    this.onMarkMissed,
  });

  Color _statusColor() {
    switch (reminder.status) {
      case ReminderStatus.taken:
        return Colors.green;
      case ReminderStatus.missed:
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(Icons.alarm, color: _statusColor()),
      title: Text(
        reminder.time,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
      subtitle: Text(
        'Status: ${reminder.statusLabel}',
        style: TextStyle(color: _statusColor(), fontSize: 13),
      ),
      trailing: reminder.status == ReminderStatus.pending
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: onMarkTaken,
                  child: const Text('Taken',
                      style: TextStyle(color: Colors.green, fontSize: 12)),
                ),
                TextButton(
                  onPressed: onMarkMissed,
                  child: const Text('Missed',
                      style: TextStyle(color: Colors.red, fontSize: 12)),
                ),
              ],
            )
          : null,
    );
  }
}