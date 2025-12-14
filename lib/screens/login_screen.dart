import 'package:flutter/material.dart';
import '../models.dart';
import 'home_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _credential = TextEditingController();
  final _password = TextEditingController();
  UserRole _role = UserRole.resident;
  String _errorMsg = '';
  bool _showPassword = false;

  @override
  void dispose() {
    _credential.dispose();
    _password.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (_credential.text.trim().isEmpty) {
      setState(() => _errorMsg = 'Please enter username, contact, or email');
      return;
    }
    if (_password.text.isEmpty) {
      setState(() => _errorMsg = 'Please enter your password');
      return;
    }
    setState(() => _errorMsg = '');
    final user = User(
      name: _credential.text.trim(),
      role: _role,
    );
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen(user: user)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.blue.shade700, Colors.blue.shade400],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo/Title
                Icon(Icons.location_city, size: 64, color: Colors.white),
                SizedBox(height: 20),
                Text(
                  'Barangay BorrowHub',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  'Digital Borrowing Management System',
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 50),

                // White Card
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 8,
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Username/Contact/Email Input
                        TextField(
                          controller: _credential,
                          decoration: InputDecoration(
                            labelText: 'Username / Contact / Email',
                            labelStyle: TextStyle(color: Colors.blue.shade600),
                            prefixIcon: Icon(Icons.person, color: Colors.blue.shade600),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
                            ),
                          ),
                          onChanged: (_) => setState(() => _errorMsg = ''),
                        ),
                        SizedBox(height: 16),

                        // Password Input
                        TextField(
                          controller: _password,
                          obscureText: !_showPassword,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            labelStyle: TextStyle(color: Colors.blue.shade600),
                            prefixIcon: Icon(Icons.lock, color: Colors.blue.shade600),
                            suffixIcon: GestureDetector(
                              onTap: () => setState(() => _showPassword = !_showPassword),
                              child: Icon(
                                _showPassword ? Icons.visibility : Icons.visibility_off,
                                color: Colors.blue.shade600,
                              ),
                            ),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
                            ),
                            errorText: _errorMsg.isEmpty ? null : _errorMsg,
                          ),
                          onChanged: (_) => setState(() => _errorMsg = ''),
                        ),
                        SizedBox(height: 20),

                        // Role Selection
                        Text(
                          'Select your role',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                        ),
                        SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _role = UserRole.resident),
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  decoration: BoxDecoration(
                                    color: _role == UserRole.resident ? Colors.blue.shade50 : Colors.grey.shade100,
                                    border: Border.all(
                                      color: _role == UserRole.resident ? Colors.blue.shade600 : Colors.grey.shade300,
                                      width: _role == UserRole.resident ? 2 : 1,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.home,
                                        size: 32,
                                        color: _role == UserRole.resident ? Colors.blue.shade600 : Colors.grey.shade600,
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Resident',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: _role == UserRole.resident ? Colors.blue.shade600 : Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _role = UserRole.admin),
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  decoration: BoxDecoration(
                                    color: _role == UserRole.admin ? Colors.blue.shade50 : Colors.grey.shade100,
                                    border: Border.all(
                                      color: _role == UserRole.admin ? Colors.blue.shade600 : Colors.grey.shade300,
                                      width: _role == UserRole.admin ? 2 : 1,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.admin_panel_settings,
                                        size: 32,
                                        color: _role == UserRole.admin ? Colors.blue.shade600 : Colors.grey.shade600,
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Admin',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: _role == UserRole.admin ? Colors.blue.shade600 : Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 28),

                        // Continue Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _handleLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade600,
                              padding: EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(
                              'Continue',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ),
                        ),
                        SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("Don't have an account? "),
                            GestureDetector(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SignupScreen())),
                              child: Text('Sign up', style: TextStyle(color: Colors.blue.shade600, fontWeight: FontWeight.bold)),
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
