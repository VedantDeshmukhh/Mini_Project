import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/user.dart';
import '../models/patient.dart';
import '../widgets/custom_button.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = AuthService();
  final _db = DatabaseService();
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _care1Ctrl = TextEditingController();
  final _care2Ctrl = TextEditingController();

  User? _user;
  bool _loading = true;
  bool _editing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uid = _auth.currentUserId;
    if (uid == null) return;
    final user = await _db.getUser(uid);
    if (!mounted) return;
    setState(() {
      _user = user;
      _loading = false;
      if (user != null) {
        _nameCtrl.text = user.fullName;
        _ageCtrl.text = '${user.age}';
        _phoneCtrl.text = user.phone;
        _care1Ctrl.text = user.caretakerPhone1;
        _care2Ctrl.text = user.caretakerPhone2;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final uid = _auth.currentUserId!;
      final updated = Patient(
        id: uid,
        fullName: _nameCtrl.text.trim(),
        age: int.tryParse(_ageCtrl.text.trim()) ?? _user?.age ?? 0,
        phone: _phoneCtrl.text.trim(),
        email: _user?.email ?? _auth.currentUserEmail ?? '',
        caretakerPhone1: _care1Ctrl.text.trim(),
        caretakerPhone2: _care2Ctrl.text.trim(),
      );
      await _db.upsertUser(updated);
      if (!mounted) return;
      setState(() {
        _user = updated;
        _editing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Profile updated'),
            backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Sign Out',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sign Out',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _auth.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _phoneCtrl.dispose();
    _care1Ctrl.dispose();
    _care2Ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FC),
        elevation: 0,
        title: const Text('Profile & Settings',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFF1A1A2E))),
        actions: [
          if (!_editing)
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Color(0xFF1A1A2E)),
              tooltip: 'Edit Profile',
              onPressed: () => setState(() => _editing = true),
            )
          else
            IconButton(
              icon: const Icon(Icons.close, color: Color(0xFF1A1A2E)),
              onPressed: () {
                setState(() => _editing = false);
                _load();
              },
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Center(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.blue.shade50,
                            child: Text(
                              (_user?.fullName.isNotEmpty == true)
                                  ? _user!.fullName[0].toUpperCase()
                                  : 'U',
                              style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade700),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _user?.email ?? _auth.currentUserEmail ?? '',
                            style: TextStyle(
                                color: Colors.grey.shade500, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    _sectionHeader('Personal Information'),
                    _profileField(
                      label: 'Full Name',
                      controller: _nameCtrl,
                      icon: Icons.person_outline,
                      enabled: _editing,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                    ),
                    _profileField(
                      label: 'Age',
                      controller: _ageCtrl,
                      icon: Icons.cake_outlined,
                      enabled: _editing,
                      keyboardType: TextInputType.number,
                    ),
                    _profileField(
                      label: 'Phone Number',
                      controller: _phoneCtrl,
                      icon: Icons.phone_outlined,
                      enabled: _editing,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),

                    _sectionHeader('Caretaker Numbers'),
                    const Text(
                      'These contacts will receive alerts when you miss a dose.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 10),
                    _profileField(
                      label: 'Caretaker 1 (Required)',
                      controller: _care1Ctrl,
                      icon: Icons.person_add_outlined,
                      enabled: _editing,
                      keyboardType: TextInputType.phone,
                      validator: (v) =>
                          v == null || v.length < 10 ? 'Enter valid number' : null,
                    ),
                    _profileField(
                      label: 'Caretaker 2 (Optional)',
                      controller: _care2Ctrl,
                      icon: Icons.person_add_alt_1_outlined,
                      enabled: _editing,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 24),

                    if (_editing)
                      CustomButton(
                        label: 'Save Changes',
                        onPressed: _save,
                        isLoading: _saving,
                      ),

                    const SizedBox(height: 16),

                    if (!_editing) ...[
                      _sectionHeader('App Settings'),
                      _settingsTile(
                          icon: Icons.notifications_outlined,
                          label: 'Notifications',
                          subtitle: 'Manage reminder alerts'),
                      _settingsTile(
                          icon: Icons.security_outlined,
                          label: 'Privacy Policy',
                          subtitle: 'How we use your data'),
                      _settingsTile(
                          icon: Icons.info_outline,
                          label: 'App Version',
                          subtitle: '1.0.0'),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: _logout,
                          icon: const Icon(Icons.logout, color: Colors.red),
                          label: const Text('Sign Out',
                              style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.w600)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _sectionHeader(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4),
        child: Text(text,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF1A1A2E))),
      );

  Widget _profileField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool enabled,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20, color: Colors.grey.shade500),
          filled: true,
          fillColor: enabled ? Colors.white : Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade100),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
    );
  }

  Widget _settingsTile(
      {required IconData icon,
      required String label,
      required String subtitle}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 2),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.blue.shade600, size: 18),
      ),
      title: Text(label,
          style: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Text(subtitle,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
      trailing:
          const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
    );
  }
}