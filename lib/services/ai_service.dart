import '../utils/constants.dart';

class AiService {

  List<String> suggestTimes(String medicineType) {
    return AppConstants.suggestedTimes[medicineType] ??
        ['08:00 AM', '02:00 PM', '08:00 PM'];
  }

  String getSuggestionMessage(String medicineType) {
    switch (medicineType) {
      case AppConstants.beforeFood:
        return 'Take this medicine before meals.';
      case AppConstants.afterFood:
        return 'Take this medicine after meals.';
      case AppConstants.withFood:
        return 'Take this medicine with food.';
      default:
        return 'Follow your doctor\'s instructions.';
    }
  }

  String chat(String message) {
    final m = message.toLowerCase().trim();

    if (_matches(m, ['hello', 'hi', 'hey', 'good morning', 'good evening'])) {
      return 'Hello! I am your Smart Health Assistant. How can I help you today? '
          'You can ask me about medicine timing, symptoms, or when to see a doctor.';
    }

    if (_matches(m, ['when to take', 'medicine time', 'dosage time', 'tablet time'])) {
      return 'For "Before Food" medicines: take 30 minutes before a meal.\n'
          'For "After Food" medicines: take 15-30 minutes after completing a meal.\n'
          'For "With Food" medicines: take while eating.\n\n'
          'If you miss a dose, take it as soon as you remember. '
          'If it is almost time for the next dose, skip the missed one.';
    }

    if (_matches(m, ['miss', 'missed', 'forgot', 'skip', 'skipped'])) {
      return 'If you missed a dose:\n'
          '- Take it as soon as you remember.\n'
          '- If it is close to your next dose time, skip the missed one.\n'
          '- Never double the dose to make up for a missed one.\n\n'
          'For critical medicines like blood pressure or diabetes, '
          'consult your doctor if you miss multiple doses.';
    }

    if (_matches(m, ['doctor', 'consult', 'hospital', 'clinic', 'physician'])) {
      return 'You should consult a doctor if you experience:\n'
          '- Chest pain or breathing difficulty.\n'
          '- Fever above 103 F (39.4 C) for more than 2 days.\n'
          '- Severe headache, dizziness, or loss of consciousness.\n'
          '- Medicine side effects that worry you.\n'
          '- Unusual or prolonged symptoms.\n\n'
          'Tap "Find Doctor Near Me" below to locate a nearby clinic.';
    }

    if (_matches(m, ['headache', 'head pain', 'migraine'])) {
      return 'For mild headaches:\n'
          '- Rest in a quiet, dark room.\n'
          '- Stay hydrated (drink water).\n'
          '- A paracetamol tablet (500mg) after food can help.\n\n'
          'See a doctor if the headache is severe, sudden, or accompanied '
          'by fever, vomiting, or vision changes.';
    }

    if (_matches(m, ['fever', 'temperature', 'hot', 'chills'])) {
      return 'For fever:\n'
          '- Paracetamol (as directed on the package) helps reduce fever.\n'
          '- Stay hydrated and rest.\n'
          '- Use a cool, damp cloth on your forehead.\n\n'
          'Consult a doctor if:\n'
          '- Fever exceeds 103 F (39.4 C).\n'
          '- Fever lasts more than 3 days.\n'
          '- Accompanied by rash, stiff neck, or breathing difficulty.';
    }

    if (_matches(m, ['blood pressure', 'bp', 'hypertension', 'hypotension'])) {
      return 'For blood pressure management:\n'
          '- Take your BP medicine at the same time every day, even if you feel fine.\n'
          '- Reduce salt intake.\n'
          '- Exercise regularly (30 min walk daily is recommended).\n'
          '- Avoid stress and smoking.\n\n'
          'Never stop BP medicine without consulting your doctor, even if readings improve.';
    }

    if (_matches(m, ['diabetes', 'sugar', 'insulin', 'glucose', 'diabetic'])) {
      return 'For diabetes management:\n'
          '- Take medicines or insulin exactly as prescribed.\n'
          '- Monitor blood sugar regularly.\n'
          '- Eat meals at regular times; do not skip meals.\n'
          '- Avoid sugary drinks and refined carbs.\n'
          '- If blood sugar is very low (< 70 mg/dL): drink fruit juice, take glucose tablets.\n\n'
          'Consult your doctor immediately if sugar is too high or too low consistently.';
    }

    if (_matches(m, ['side effect', 'allergy', 'reaction', 'rash', 'nausea', 'vomit'])) {
      return 'Common medicine side effects:\n'
          '- Nausea: Try taking the medicine with food.\n'
          '- Rash or itching: Stop the medicine and consult a doctor.\n'
          '- Dizziness: Avoid driving; rest and stay hydrated.\n'
          '- Vomiting: Stay hydrated; consult a doctor if it persists.\n\n'
          'For serious reactions (swelling of face/throat, difficulty breathing), '
          'seek emergency medical care immediately.';
    }

    if (_matches(m, ['heart rate', 'heartbeat', 'pulse', 'bpm', 'heart'])) {
      return 'Normal resting heart rate for adults: 60-100 BPM.\n\n'
          'See a doctor if:\n'
          '- Resting HR is consistently below 50 or above 100.\n'
          '- You feel palpitations, chest pain, or shortness of breath.\n\n'
          'Use the Heart Rate tab to monitor your readings. '
          'Regular exercise can lower your resting heart rate.';
    }

    if (_matches(m, ['paracetamol', 'acetaminophen', 'ibuprofen', 'aspirin'])) {
      return 'General guidelines for common pain relievers:\n'
          '- Paracetamol: 500mg-1g every 4-6 hours after food. Max 4g/day.\n'
          '- Ibuprofen: 200-400mg every 6-8 hours with food. Avoid on empty stomach.\n'
          '- Aspirin: Not recommended for children under 16. For adults: 75-325mg as directed.\n\n'
          'Do not mix these without doctor advice.';
    }

    return 'I am unable to find specific advice for that query.\n\n'
        'Some things I can help with:\n'
        '- "When should I take my medicine?"\n'
        '- "What to do if I missed a dose?"\n'
        '- "Advice on fever / headache / blood pressure / diabetes"\n'
        '- "When should I consult a doctor?"\n\n'
        'For personalized medical advice, always consult a licensed doctor.';
  }

  bool _matches(String message, List<String> keywords) {
    return keywords.any((k) => message.contains(k));
  }
}