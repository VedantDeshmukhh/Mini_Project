class Caretaker {
  final String _userId;
  final String _name;
  final String _phone1;
  final String _phone2;

  Caretaker({
    required String userId,
    required String name,
    required String phone1,
    String phone2 = '',
  })  : _userId = userId,
        _name = name,
        _phone1 = phone1,
        _phone2 = phone2;

  String get userId => _userId;
  String get name => _name;
  String get phone1 => _phone1;
  String get phone2 => _phone2;

  void sendAlert(String message) {

    print('[CaretakerAlert] Sending to $_phone1: $message');
    if (_phone2.isNotEmpty) {

      print('[CaretakerAlert] Sending to $_phone2: $message');
    }
  }

  @override
  String toString() => 'Caretaker(name: $_name, phone1: $_phone1, phone2: $_phone2)';
}