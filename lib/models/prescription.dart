class Prescription {
  final String _id;
  final String _userId;
  final String _imageUrl;
  String _extractedText;

  Prescription({
    required String id,
    required String userId,
    required String imageUrl,
    String extractedText = '',
  })  : _id = id,
        _userId = userId,
        _imageUrl = imageUrl,
        _extractedText = extractedText;

  String get id => _id;
  String get userId => _userId;
  String get imageUrl => _imageUrl;
  String get extractedText => _extractedText;

  set extractedText(String value) => _extractedText = value;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'user_id': _userId,
        'image_url': _imageUrl,
        'extracted_text': _extractedText,
      };

  factory Prescription.fromMap(Map<String, dynamic> map) => Prescription(
        id: map['id'] ?? '',
        userId: map['user_id'] ?? '',
        imageUrl: map['image_url'] ?? '',
        extractedText: map['extracted_text'] ?? '',
      );

  @override
  String toString() => 'Prescription(userId: $_userId, text: $_extractedText)';
}