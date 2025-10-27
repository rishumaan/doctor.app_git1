import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';


const kGradientStartColor = Color(0xFF173D9E);
const kGradientEndColor = Color(0xFF1146CB);
const kAccentColor = Color.fromARGB(255, 74, 233, 197);
const kBackgroundColor = Color(0xFFF4F7FF);
const kTextColor = Color(0xFF333333);
const kSubtleTextColor = Color(0xFF666666);
const kDefaultPadding = 16.0;

class HelpScreen extends StatefulWidget {
  const HelpScreen({Key? key}) : super(key: key);

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _sending = false;

  // <<< MODIFIED: This function now sends a real network request
  Future<void> _sendMessage() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _sending = true);

    try {
      // 1. Get the logged-in user's ID
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId');

      if (userId == null) {
        throw Exception("User is not logged in. Please log in to send a message.");
      }

      // 2. Prepare the request
      final url = Uri.parse("https://receptionist.askmydok.com/app_backend/send_support_email.php");
      final headers = {'Content-Type': 'application/json'};
      final body = json.encode({
        'user_id': userId,
        'message': _controller.text,
      });

      // 3. Send the request
      final response = await http.post(url, headers: headers, body: body);
      final responseBody = json.decode(response.body);

      if (response.statusCode == 200 && responseBody['status'] == 'success') {
        // Success
        _controller.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Message sent! Our team will get back to you shortly.'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        // Handle backend error
        throw Exception(responseBody['message'] ?? 'An unknown error occurred.');
      }
    } catch (e) {
      // Handle network or other errors
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString().replaceAll("Exception: ", "")}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      // 4. Reset the loading state
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The AppBar and body structure remain the same
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + 02), // Increased height for larger title
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [kGradientStartColor, kGradientEndColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: AppBar(
            title: const Text('Help & Support', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            foregroundColor: Colors.white,
            toolbarHeight: kToolbarHeight + 02,
          ),
        ),
      ),
      backgroundColor: kBackgroundColor,
      body: SingleChildScrollView( // Added for better layout on small screens
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              const Text(
                "We're here to help!",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kTextColor),
              ),
              const SizedBox(height: 8),
              const Text(
                "Describe your issue or question below and our support team will get back to you as soon as possible.",
                style: TextStyle(fontSize: 16, color: kSubtleTextColor, height: 1.5),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _controller,
                maxLines: 8,
                decoration: InputDecoration(
                  hintText: "Type your message here...",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: kGradientEndColor, width: 2),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 10) {
                    return 'Please enter a message with at least 10 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _sending ? null : _sendMessage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kGradientEndColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                    shadowColor: kGradientEndColor.withOpacity(0.5),
                  ),
                  icon: _sending
                      ? Container(width: 20, height: 20, child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 3,))
                      : const Icon(Icons.send_rounded, color: Colors.white),
                  label: Text(
                    _sending ? 'Sending...' : 'Send Message',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}