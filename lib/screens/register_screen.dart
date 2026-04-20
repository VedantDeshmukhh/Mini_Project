import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/patient.dart';
import '../widgets/custom_button.dart';
import '../main_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  final _dbService = DatabaseService();

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _caretaker1Controller = TextEditingController();
  final _caretaker2Controller = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      print('Starting Registration for: ${_emailController.text.trim()}');

      final response = await _authService.register(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      if (response.user == null) {
        print('Registration Failed: Auth user is null');
        throw Exception('Registration failed: No user returned');
      }

      print('Auth Success: User ID is ${response.user!.id}');

      final patient = Patient(
        id: response.user!.id,
        fullName: _nameController.text.trim(),
        age: int.tryParse(_ageController.text.trim()) ?? 0,
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        caretakerPhone1: _caretaker1Controller.text.trim(),
        caretakerPhone2: _caretaker2Controller.text.trim(),
      );

      print('Saving profile to database...');
      await _dbService.upsertUser(patient);
      print('Database Success: Profile saved!');

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    } on AuthException catch (e) {
      print('Supabase Auth Error: ${e.message} (Code: ${e.statusCode})');
      _showError(e.message);
    } catch (e) {
      print('CRITICAL Registration Error: $e');
      _showError('Registration failed. Try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _caretaker1Controller.dispose();
    _caretaker2Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Create Account',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        leading: const BackButton(color: Colors.black),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildField('Full Name', _nameController, 'Enter full name',
                    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null),
                _buildField('Age', _ageController, 'Enter age',
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        (v == null || int.tryParse(v) == null) ? 'Enter valid age' : null),
                _buildField('Phone Number', _phoneController, 'Enter phone number',
                    keyboardType: TextInputType.phone,
                    validator: (v) => (v == null || v.length < 10) ? 'Enter valid phone' : null),
                _buildField('Email', _emailController, 'Enter email',
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) =>
                        (v == null || !v.contains('@')) ? 'Enter valid email' : null),

                const SizedBox(height: 4),
                const Text('Password', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: _inputDecoration('Min 6 characters').copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.length < 6) ? 'Min 6 characters' : null,
                ),
                const SizedBox(height: 20),

                const Divider(),
                const Text(
                  'Caretaker Numbers',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Add up to 2 caretaker phone numbers. '
                  'They will receive alerts if you miss a dose.',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 12),
                _buildField(
                  'Caretaker 1 Phone *',
                  _caretaker1Controller,
                  'Required caretaker number',
                  keyboardType: TextInputType.phone,
                  validator: (v) =>
                      (v == null || v.length < 10) ? 'Enter valid phone' : null,
                ),
                _buildField(
                  'Caretaker 2 Phone (Optional)',
                  _caretaker2Controller,
                  'Second caretaker number',
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 28),

                CustomButton(
                  label: 'Register',
                  onPressed: _register,
                  isLoading: _isLoading,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: _inputDecoration(hint),
          validator: validator,
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      );
}