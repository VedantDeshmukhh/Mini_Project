import 'user.dart';

class Patient extends User {

  List<String> _medicineIds;

  Patient({
    required super.id,
    required super.fullName,
    required super.age,
    required super.phone,
    required super.email,
    required super.caretakerPhone1,
    super.caretakerPhone2,
    List<String>? medicineIds,
  }) : _medicineIds = medicineIds ?? [];

  List<String> get medicineIds => List.unmodifiable(_medicineIds);

  void addMedicine(String medicineId) {
    if (!_medicineIds.contains(medicineId)) {
      _medicineIds.add(medicineId);
    }
  }

  void removeMedicine(String medicineId) {
    _medicineIds.remove(medicineId);
  }

  @override
  String toString() =>
      'Patient(id: $id, name: $fullName, medicines: ${_medicineIds.length})';

  @override
  Map<String, dynamic> toMap() {
    final map = super.toMap();
    return map;
  }

  factory Patient.fromMap(Map<String, dynamic> map) {
    return Patient(
      id: map['id'] ?? '',
      fullName: map['full_name'] ?? '',
      age: map['age'] ?? 0,
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      caretakerPhone1: map['caretaker_phone1'] ?? '',
      caretakerPhone2: map['caretaker_phone2'] ?? '',
    );
  }
}