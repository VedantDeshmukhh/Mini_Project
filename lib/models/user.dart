class User {

  String _id;
  String _fullName;
  int _age;
  String _phone;
  String _email;
  String _caretakerPhone1;
  String _caretakerPhone2;

  User({
    required String id,
    required String fullName,
    required int age,
    required String phone,
    required String email,
    required String caretakerPhone1,
    String caretakerPhone2 = '',
  })  : _id = id,
        _fullName = fullName,
        _age = age,
        _phone = phone,
        _email = email,
        _caretakerPhone1 = caretakerPhone1,
        _caretakerPhone2 = caretakerPhone2;

  String get id => _id;
  String get fullName => _fullName;
  int get age => _age;
  String get phone => _phone;
  String get email => _email;
  String get caretakerPhone1 => _caretakerPhone1;
  String get caretakerPhone2 => _caretakerPhone2;

  set fullName(String value) => _fullName = value;
  set age(int value) => _age = value;
  set phone(String value) => _phone = value;
  set caretakerPhone1(String value) => _caretakerPhone1 = value;
  set caretakerPhone2(String value) => _caretakerPhone2 = value;

  Map<String, dynamic> toMap() {
    return {
      'id': _id,
      'full_name': _fullName,
      'age': _age,
      'phone': _phone,
      'email': _email,
      'caretaker_phone1': _caretakerPhone1,
      'caretaker_phone2': _caretakerPhone2,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? '',
      fullName: map['full_name'] ?? '',
      age: map['age'] ?? 0,
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      caretakerPhone1: map['caretaker_phone1'] ?? '',
      caretakerPhone2: map['caretaker_phone2'] ?? '',
    );
  }

  @override
  String toString() =>
      'User(id: $_id, name: $_fullName, email: $_email)';
}