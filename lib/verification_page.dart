// lib/verification_page.dart (NEW FILE)

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:askmydok/signin_page.dart'; // Or your correct login page import

class VerificationPage extends StatefulWidget {
  final String email; // Receive the email from the signup page
  const VerificationPage({super.key, required this.email});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<void> _verifyCode() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("https://receptionist.askmydok.com/app_backend/verify_email.php"),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'email': widget.email,
          'code': _codeController.text.trim(),
        }),
      );
      final responseData = jsonDecode(response.body);

      if (mounted) {
        if (response.statusCode == 200 && responseData['status'] == 'success') {
          _showSnackBar(responseData['message'], isError: false);
          // Navigate to the login page and clear the history
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const DoctorLoginPage()), // Ensure this is the correct login page
                (route) => false,
          );
        } else {
          _showSnackBar(responseData['message'] ?? 'Verification failed.', isError: true);
        }
      }
    } catch (e) {
      _showSnackBar('An error occurred: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.redAccent : Colors.green,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verify Your Email")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.mark_email_read_outlined, size: 80, color: Colors.blue),
                const SizedBox(height: 20),
                Text('A verification code has been sent to\n${widget.email}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 30),
                TextFormField(
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  style: const TextStyle(fontSize: 22, letterSpacing: 10),
                  decoration: const InputDecoration(labelText: '6-Digit Code', counterText: ""),
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return 'Please enter the 6-digit code.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),
                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                  onPressed: _verifyCode,
                  child: const Text('Verify and Complete'),
                ),
                // TODO: Add a "Resend Code" button here that calls a new API endpoint.
              ],
            ),
          ),
        ),
      ),
    );
  }
}