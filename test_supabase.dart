import 'package:supabase/supabase.dart';

void main() async {
  print('Testing Supabase Connection & Registration...');

  const supabaseUrl = 'https://uezwkyseyifhdyqhenti.supabase.co';
  const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9'
      '.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVlendreXNleWlmaGR5cWhlbnRpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzYzMzA4NTAsImV4cCI6MjA5MTkwNjg1MH0'
      '.sUN0JffeoniVM_UXNSQYxMOo4YImLMw9F_MNUinO_hA';

  final client = SupabaseClient(supabaseUrl, supabaseAnonKey);

  try {
    final email = 'test_patient_${DateTime.now().millisecondsSinceEpoch}@example.com';
    final password = 'TestPassword123!';

    print('1. Registering user: $email');
    final authResponse = await client.auth.signUp(email: email, password: password);
    
    if (authResponse.user == null) {
      print('FAILED: User is null after sign up.');
      return;
    }
    
    final userId = authResponse.user!.id;
    print('✅ User registered successfully. ID: $userId');

    print('2. Storing patient details to "users" table...');
    final patientData = {
      'id': userId,
      'full_name': 'Test User',
      'age': 30,
      'phone': '1234567890',
      'email': email,
      'caretaker_phone1': '0987654321',
      'caretaker_phone2': '',
    };
    
    await client.from('users').upsert(patientData);
    print('✅ Details saved successfully to database!');

  } catch (e, stack) {
    print('\n❌ TEST FAILED with Error: $e');
    print(stack);
  }
}
