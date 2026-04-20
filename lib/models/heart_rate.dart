class HeartRate {
  final String _id;
  final String _userId;
  final int _bpm;
  final DateTime _timestamp;

  HeartRate({
    required String id,
    required String userId,
    required int bpm,
    required DateTime timestamp,
  })  : _id = id,
        _userId = userId,
        _bpm = bpm,
        _timestamp = timestamp;

  String get id => _id;
  String get userId => _userId;
  int get bpm => _bpm;
  DateTime get timestamp => _timestamp;

  String get healthStatus {
    if (_bpm < 60) return 'Low';
    if (_bpm <= 100) return 'Normal';
    return 'High';
  }

  Map<String, dynamic> toMap() => {
        'id': _id,
        'user_id': _userId,
        'bpm': _bpm,
        'timestamp': _timestamp.toIso8601String(),
      };

  factory HeartRate.fromMap(Map<String, dynamic> map) => HeartRate(
        id: map['id'] ?? '',
        userId: map['user_id'] ?? '',
        bpm: map['bpm'] ?? 72,
        timestamp: DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(),
      );

  @override
  String toString() => 'HeartRate(bpm: $_bpm, status: $healthStatus)';
}