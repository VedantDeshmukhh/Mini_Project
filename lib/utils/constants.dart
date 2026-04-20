class AppConstants {
  AppConstants._();

  static const String appName = 'Smart Medicine Reminder';

  static const String beforeFood = 'Before Food';
  static const String afterFood = 'After Food';
  static const String withFood = 'With Food';

  static const Map<String, List<String>> suggestedTimes = {
    'Before Food': ['08:00 AM', '01:00 PM', '07:00 PM'],
    'After Food': ['09:00 AM', '02:00 PM', '08:30 PM'],
    'With Food': ['08:30 AM', '01:30 PM', '08:00 PM'],
  };

  static const String usersTable = 'users';
  static const String medicinesTable = 'medicines';
  static const String remindersTable = 'reminders';
  static const String heartRatesTable = 'heart_rates';
  static const String prescriptionsTable = 'prescriptions';
}