import 'package:flutter/material.dart';
import '../models.dart';
import 'home_screen.dart';

class SignupScreen extends StatefulWidget {
  @override
  _SignupScreenState createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _username = TextEditingController();
  final _name = TextEditingController();
  DateTime? _dob;
  String _barangay = 'Barangay Sirawan';
  final _address = TextEditingController();
  final _contact = TextEditingController();
  final _email = TextEditingController();
  UserRole _role = UserRole.resident;
  String _error = '';

  @override
  void dispose() {
    _username.dispose();
    _name.dispose();
    _address.dispose();
    _contact.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final initial = DateTime(now.year - 18, now.month, now.day);
    final res = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (res != null) setState(() => _dob = res);
  }

  void _handleSignup() {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Name is required');
      return;
    }
    if (_email.text.trim().isEmpty) {
      setState(() => _error = 'Email is required');
      return;
    }

    final user = User(
      name: _name.text.trim(),
      address: _role == UserRole.resident ? _address.text.trim() : '',
      contact: _contact.text.trim(),
      email: _email.text.trim(),
      barangay: _barangay,
      dateOfBirth: _dob,
      role: _role,
    );
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen(user: user)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sign Up')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_error.isNotEmpty) ...[
              Text(_error, style: TextStyle(color: Colors.red)),
              SizedBox(height: 8),
            ],

            TextField(
              controller: _username,
              decoration: InputDecoration(labelText: 'Username', border: OutlineInputBorder()),
            ),
            SizedBox(height: 12),

            TextField(
              controller: _name,
              decoration: InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
            ),
            SizedBox(height: 12),

            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _pickDob,
                  child: Text(_dob == null ? 'Date of Birth' : '${_dob!.month}/${_dob!.day}/${_dob!.year}'),
                ),
              ),
              SizedBox(width: 12),
              DropdownButton<String>(
                value: _barangay,
                items: ['Barangay Sirawan', 'Barangay North', 'Barangay East'].map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                onChanged: (v) => setState(() => _barangay = v ?? _barangay),
              ),
            ]),
            SizedBox(height: 12),

            if (_role == UserRole.resident) ...[
              TextField(
                controller: _address,
                decoration: InputDecoration(labelText: 'Address', border: OutlineInputBorder()),
              ),
              SizedBox(height: 12),
            ],

            TextField(
              controller: _contact,
              decoration: InputDecoration(labelText: 'Contact Number', border: OutlineInputBorder()),
              keyboardType: TextInputType.phone,
            ),
            SizedBox(height: 12),

            TextField(
              controller: _email,
              decoration: InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 16),

            Text('Select Role', style: TextStyle(fontWeight: FontWeight.bold)),
            Row(children: [
              Radio<UserRole>(value: UserRole.resident, groupValue: _role, onChanged: (v) => setState(() => _role = v!)),
              Text('Resident'),
              SizedBox(width: 12),
              Radio<UserRole>(value: UserRole.admin, groupValue: _role, onChanged: (v) => setState(() => _role = v!)),
              Text('Admin'),
            ]),

            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(onPressed: _handleSignup, child: Text('Sign Up')),
            ),

            SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('Already have account? '),
              GestureDetector(onTap: () => Navigator.pop(context), child: Text('Log in', style: TextStyle(color: Colors.blue))),
            ])
          ],
        ),
      ),
    );
  }
}
