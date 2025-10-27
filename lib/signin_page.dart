import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:askmydok/signup_page.dart';
import 'package:askmydok/home_page.dart';
import 'package:askmydok/patientprofileform_page.dart';
import 'package:askmydok/services/auth_service.dart';
import 'package:askmydok/forget_password_page.dart';

class DoctorLoginPage extends StatefulWidget {
  const DoctorLoginPage({super.key});

  @override
  _DoctorLoginPageState createState() => _DoctorLoginPageState();
}

class _DoctorLoginPageState extends State<DoctorLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final primaryBlue = const Color(0xFF013BCE);
  bool _isLoading = false;

  bool _isPasswordVisible = false;

  final String _apiUrl = "https://receptionist.askmydok.com/app_backend/login.php";

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _logIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _isLoading = true; });

    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'email': emailController.text, 'password': passwordController.text}),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['status'] == 'success') {
        final userData = responseData['data'];
        final int userId = userData['id'];
        final String userName = userData['name'];
        final String userEmail = userData['email'];
        final bool isProfileComplete = responseData['is_profile_complete'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setInt('userId', userId);
        await prefs.setString('userName', userName);
        await prefs.setString('userEmail', userEmail);

        if (userData['phone'] != null) {
          await prefs.setString('userPhone', userData['phone']);
        }

        AuthService.instance.login(userId, userName, userEmail);

        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => isProfileComplete
                  ? const HomePage()
                  : const PatientProfileFormPage(),
            ),
                (Route<dynamic> route) => false,
          );
        }
      } else {
        _showSnackBar(responseData['message'] ?? 'Login failed.', isError: true);
      }
    } catch (e) {
      _showSnackBar('An error occurred: $e', isError: true);
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: isError ? Colors.redAccent : Colors.green));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset('assets/icons/logo.jpeg', height: 80),
                  const SizedBox(height: 30),
                  Text(
                    'Patient Login',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primaryBlue),
                  ),
                  const SizedBox(height: 24),

                  // --- 2. REPLACED THE GENERIC PASSWORD FIELD WITH A SPECIFIC ONE ---
                  _buildField("Email", emailController),
                  // The password field is now built here directly to include the visibility toggle
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: TextFormField(
                      controller: passwordController,
                      obscureText: !_isPasswordVisible, // Controlled by our state variable
                      validator: (value) => (value == null || value.trim().isEmpty) ? 'Password cannot be empty' : null,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        filled: true,
                        fillColor:  Color.fromRGBO(17, 70, 203, 0.2),
                        border: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.black , style: BorderStyle.solid),
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                        ),
                        // This is the icon button for toggling visibility
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            // Update the state to show/hide password
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                        ),
                      ),
                    ),
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => const ForgotPasswordPage(),
                        ));
                      },
                      child: Text(
                        "Forgot Password?",
                        style: TextStyle(
                          color: primaryBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ElevatedButton(
                    onPressed: _isLoading ? null : _logIn,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: const Text("Log In", style: TextStyle(fontSize: 18)),
                  ),
                  const SizedBox(height: 16),

                  TextButton(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const SignupPage())),
                    child: const Text(
                      "Don't have an account? Sign Up",
                      style: TextStyle(color: Color(0xFF00D9C0), fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextFormField(
        controller: controller,
        validator: (value) => (value == null || value.trim().isEmpty) ? '$label cannot be empty' : null,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor:  Color.fromRGBO(17, 70, 203, 0.2),
          border: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black , style: BorderStyle.solid),
            borderRadius: BorderRadius.all(Radius.circular(15)),
          ),
        ),
      ),
    );
  }
}