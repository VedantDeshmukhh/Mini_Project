class ScannerService {

  Future<Map<String, String>> extractFromImage(String imagePath) async {

    await Future.delayed(const Duration(seconds: 2));

    return {
      'name': 'Paracetamol 500mg',
      'dosage': '1 tablet',
      'type': 'After Food',
      'extracted_text':
          'Rx: Paracetamol 500mg — 1 tablet after food, 3 times daily. '
              'Prescribed by Dr. Sharma. Duration: 5 days.',
    };
  }
}