class Medicine {
  final String _id;
  final String _userId;
  String _name;
  String _dosage;
  String _type;
  int _frequency;

  Medicine({
    required String id,
    required String userId,
    required String name,
    required String dosage,
    required String type,
    int frequency = 1,
  })  : _id = id,
        _userId = userId,
        _name = name,
        _dosage = dosage,
        _type = type,
        _frequency = frequency;

  String get id => _id;
  String get userId => _userId;
  String get name => _name;
  String get dosage => _dosage;
  String get type => _type;
  int get frequency => _frequency;

  set name(String value) => _name = value;
  set dosage(String value) => _dosage = value;
  set type(String value) => _type = value;
  set frequency(int value) => _frequency = value;

  String get frequencyLabel {
    switch (_frequency) {
      case 1:
        return 'Once daily';
      case 2:
        return 'Twice daily';
      case 3:
        return 'Three times daily';
      default:
        return 'Custom ($_frequency times)';
    }
  }

  Map<String, dynamic> toMap() => {
        'id': _id,
        'user_id': _userId,
        'name': _name,
        'dosage': _dosage,
        'type': _type,
        'frequency': _frequency,
      };

  factory Medicine.fromMap(Map<String, dynamic> map) => Medicine(
        id: map['id'] ?? '',
        userId: map['user_id'] ?? '',
        name: map['name'] ?? '',
        dosage: map['dosage'] ?? '',
        type: map['type'] ?? 'After Food',
        frequency: map['frequency'] ?? 1,
      );

  @override
  String toString() => 'Medicine(name: $_name, dosage: $_dosage, freq: $_frequency)';
}