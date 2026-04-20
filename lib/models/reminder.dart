enum ReminderStatus { pending, taken, missed }

class Reminder {
  final String _id;
  final String _medicineId;
  String _time;
  ReminderStatus _status;

  Reminder({
    required String id,
    required String medicineId,
    required String time,
    ReminderStatus status = ReminderStatus.pending,
  })  : _id = id,
        _medicineId = medicineId,
        _time = time,
        _status = status;

  String get id => _id;
  String get medicineId => _medicineId;
  String get time => _time;
  ReminderStatus get status => _status;

  set time(String value) => _time = value;
  set status(ReminderStatus value) => _status = value;

  String get statusLabel {
    switch (_status) {
      case ReminderStatus.taken:
        return 'Taken';
      case ReminderStatus.missed:
        return 'Missed';
      default:
        return 'Pending';
    }
  }

  Map<String, dynamic> toMap() => {
        'id': _id,
        'medicine_id': _medicineId,
        'time': _time,
        'status': _status.name,
      };

  factory Reminder.fromMap(Map<String, dynamic> map) => Reminder(
        id: map['id'] ?? '',
        medicineId: map['medicine_id'] ?? '',
        time: map['time'] ?? '',
        status: ReminderStatus.values.firstWhere(
          (e) => e.name == (map['status'] ?? 'pending'),
          orElse: () => ReminderStatus.pending,
        ),
      );

  @override
  String toString() => 'Reminder(time: $_time, status: ${_status.name})';
}