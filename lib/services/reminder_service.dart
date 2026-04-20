abstract class ReminderService {

  Future<void> sendReminder(String medicineName, String time);

  Future<void> cancelReminder(String reminderId);
}