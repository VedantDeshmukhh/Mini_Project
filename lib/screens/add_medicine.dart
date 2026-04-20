import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/ai_service.dart';
import '../models/medicine.dart';
import '../models/reminder.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';

class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();

  final _auth = AuthService();
  final _db = DatabaseService();
  final _ai = AiService();

  String _selectedType = AppConstants.afterFood;
  int _frequency = 1;
  bool _isCustom = false;
  int _customFrequency = 4;

  List<TimeOfDay> _doseTimes = [TimeOfDay.now()];
  bool _isLoading = false;
  String _aiSuggestion = '';

  int get _activeFrequency => _isCustom ? _customFrequency : _frequency;

  void _onFrequencyChanged(int freq, {bool custom = false}) {
    setState(() {
      _isCustom = custom;
      if (!custom) _frequency = freq;

      while (_doseTimes.length < _activeFrequency) {
        _doseTimes.add(TimeOfDay.now());
      }
      _doseTimes = _doseTimes.take(_activeFrequency).toList();
    });
  }

  void _onTypeChanged(String? value) {
    if (value == null) return;
    setState(() {
      _selectedType = value;
      _aiSuggestion = _ai.getSuggestionMessage(value);

      final suggested = _ai.suggestTimes(value);
      for (int i = 0; i < _doseTimes.length; i++) {
        if (i < suggested.length) {
          _doseTimes[i] = _parseTime(suggested[i]);
        }
      }
    });
  }

  TimeOfDay _parseTime(String timeStr) {
    try {
      final parts = timeStr.split(':');
      int hour = int.parse(parts[0]);
      final minPart = parts[1].split(' ');
      int minute = int.parse(minPart[0]);
      final period = minPart[1].toUpperCase();
      if (period == 'PM' && hour != 12) hour += 12;
      if (period == 'AM' && hour == 12) hour = 0;
      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return TimeOfDay.now();
    }
  }

  Future<void> _pickTime(int index) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _doseTimes[index],
    );
    if (picked != null) setState(() => _doseTimes[index] = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final userId = _auth.currentUserId!;
      final medicineId = _db.newMedicineId();

      final medicine = Medicine(
        id: medicineId,
        userId: userId,
        name: _nameController.text.trim(),
        dosage: _dosageController.text.trim(),
        type: _selectedType,
        frequency: _activeFrequency,
      );
      await _db.addMedicine(medicine);

      final reminders = _doseTimes.map((t) {
        final timeStr = t.format(context);
        return Reminder(
          id: _db.newReminderId(),
          medicineId: medicineId,
          time: timeStr,
        );
      }).toList();
      await _db.addReminders(reminders);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Medicine "${medicine.name}" added with ${reminders.length} reminder(s)'),
          backgroundColor: Colors.green.shade700,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FC),
        elevation: 0,
        title: const Text('Add Medicine',
            style: TextStyle(
                fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
        leading: const BackButton(color: Color(0xFF1A1A2E)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              _label('Medicine Name'),
              _field(_nameController, 'e.g. Paracetamol 500mg',
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null),
              const SizedBox(height: 16),

              _label('Dosage Amount'),
              _field(_dosageController, 'e.g. 1 tablet, 5ml, 2 capsules',
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null),
              const SizedBox(height: 16),

              _label('When to Take'),
              _card(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  items: [
                    AppConstants.beforeFood,
                    AppConstants.afterFood,
                    AppConstants.withFood,
                  ]
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: _onTypeChanged,
                ),
              ),
              const SizedBox(height: 16),

              _label('Dosage Frequency'),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _freqOption('Once daily (1x)', 1),
                    _freqOption('Twice daily (2x)', 2),
                    _freqOption('Three times daily (3x)', 3),
                    _freqOption('Custom', -1, isCustom: true),
                    if (_isCustom)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: [
                            const Text('Times per day: ',
                                style: TextStyle(fontSize: 13)),
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: _customFrequency > 1
                                  ? () {
                                      _customFrequency--;
                                      _onFrequencyChanged(0, custom: true);
                                    }
                                  : null,
                            ),
                            Text('$_customFrequency',
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () {
                                _customFrequency++;
                                _onFrequencyChanged(0, custom: true);
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              _label('Reminder Times (${_activeFrequency} dose${_activeFrequency > 1 ? 's' : ''})'),
              _card(
                child: Column(
                  children: List.generate(_doseTimes.length, (i) {
                    final t = _doseTimes[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.alarm,
                            color: Colors.blue.shade600, size: 18),
                      ),
                      title: Text(
                        'Dose ${i + 1}',
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        t.format(context),
                        style: TextStyle(
                            color: Colors.blue.shade700,
                            fontWeight: FontWeight.bold),
                      ),
                      trailing: TextButton(
                        onPressed: () => _pickTime(i),
                        child: const Text('Change'),
                      ),
                    );
                  }),
                ),
              ),

              if (_aiSuggestion.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.tips_and_updates_outlined,
                          color: Colors.blue.shade700, size: 18),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          'AI Tip: $_aiSuggestion',
                          style: TextStyle(
                              fontSize: 13, color: Colors.blue.shade900),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 28),
              CustomButton(
                label: 'Save Medicine',
                onPressed: _save,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _freqOption(String label, int value, {bool isCustom = false}) {
    final selected =
        isCustom ? _isCustom : (!_isCustom && _frequency == value);
    return GestureDetector(
      onTap: () => isCustom
          ? _onFrequencyChanged(0, custom: true)
          : _onFrequencyChanged(value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: selected ? Colors.blue.shade700 : Colors.grey,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Color(0xFF1A1A2E))),
      );

  Widget _card({required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2))
          ],
        ),
        child: child,
      );

  Widget _field(TextEditingController ctrl, String hint,
      {String? Function(String?)? validator}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: TextFormField(
        controller: ctrl,
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle:
              TextStyle(color: Colors.grey.shade400, fontSize: 14),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
    );
  }
}