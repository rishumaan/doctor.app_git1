// lib/ask_question_page.dart

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

// --- UI Constants ---
const kGradientStartColor = Color(0xFF6A11CB);
const kGradientEndColor = Color(0xFF2575FC);
const kBackgroundColor = Color(0xFFF4F7FF);
const kTextColor = Color(0xFF333333);
const kSubtleTextColor = Color(0xFF666666);
const kDefaultPadding = 16.0;

class AskQuestionPage extends StatefulWidget {
  const AskQuestionPage({super.key});

  @override
  State<AskQuestionPage> createState() => _AskQuestionPageState();
}

class _AskQuestionPageState extends State<AskQuestionPage> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  // MODIFIED: Add a controller for the custom category
  final _otherCategoryController = TextEditingController();

  final List<String> _questionCategories = [
    'General Physician', 'Skin & Hair', 'Women\'s Health', 'Child Specialist', 'Mental Wellness', 'Other'
  ];
  String? _selectedCategory;
  bool _isLoading = false;

  @override
  void dispose() {
    _questionController.dispose();
    // MODIFIED: Dispose the new controller
    _otherCategoryController.dispose();
    super.dispose();
  }

  Future<void> _submitQuestion() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    // MODIFIED: Determine the final category string to send
    final String finalCategory = (_selectedCategory == 'Other')
        ? _otherCategoryController.text.trim()
        : _selectedCategory!;

    final url = Uri.parse('https://receptionist.askmydok.com/app_backend/submit_question.php');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'category': finalCategory, // MODIFIED: Send the correct category
          'question': _questionController.text.trim(),
        }),
      ).timeout(const Duration(seconds: 15));

      // --- MODIFIED: Removed all print statements ---

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['status'] == 'success') {
        if (mounted) {
          // MODIFIED: Reset the form completely on success
          _formKey.currentState?.reset();
          _questionController.clear();
          _otherCategoryController.clear();
          setState(() => _selectedCategory = null);

          Navigator.pop(context); // Go back after showing the snackbar
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Your question has been submitted successfully!'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        _showErrorSnackBar(responseData['message'] ?? 'An unknown server error occurred.');
      }
    } on TimeoutException catch (_) {
      _showErrorSnackBar('The server took too long to respond. Please try again.');
    } on FormatException catch (_) {
      _showErrorSnackBar('An error occurred while processing the server\'s response.');
    } catch (_) {
      _showErrorSnackBar('Failed to connect to the server. Please check your connection.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ask a Question',
          style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [kGradientStartColor, kGradientEndColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      backgroundColor: kBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Get answers from our top doctors',
                style: GoogleFonts.lato(fontSize: 22, fontWeight: FontWeight.bold, color: kTextColor),
              ),
              const SizedBox(height: 8),
              Text(
                'Please provide as much detail as possible for a better answer.',
                style: GoogleFonts.lato(fontSize: 16, color: kSubtleTextColor),
              ),
              const SizedBox(height: kDefaultPadding * 2),

              // Category Dropdown
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                hint: Text('Select a category', style: GoogleFonts.lato()),
                decoration: _styledInputDecoration(label: 'Health Category'),
                style: GoogleFonts.lato(color: kTextColor),
                items: _questionCategories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                onChanged: (value) => setState(() => _selectedCategory = value),
                validator: (value) => value == null ? 'Please select a category' : null,
              ),
              const SizedBox(height: kDefaultPadding),

              // MODIFIED: Conditionally show the 'Other' category text field
              if (_selectedCategory == 'Other')
                Padding(
                  padding: const EdgeInsets.only(bottom: kDefaultPadding),
                  child: TextFormField(
                    controller: _otherCategoryController,
                    decoration: _styledInputDecoration(label: 'Specify Category'),
                    validator: (value) {
                      if (_selectedCategory == 'Other' && (value == null || value.trim().isEmpty)) {
                        return 'Please specify your category';
                      }
                      return null;
                    },
                  ),
                ),

              // Question Text Field
              TextFormField(
                controller: _questionController,
                maxLines: 8,
                decoration: _styledInputDecoration(label: 'Your Question').copyWith(
                  hintText: 'Type your health question here...\n\ne.g., "I have been experiencing a mild headache for the past 2 days, what could it be?"',
                  hintMaxLines: 4,
                ),
                validator: (value) => value == null || value.trim().isEmpty ? 'Please enter your question' : null,
              ),
              const SizedBox(height: kDefaultPadding * 2),

              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _styledInputDecoration({required String label}) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.lato(color: kSubtleTextColor),
      filled: true,
      fillColor: Colors.white,
      alignLabelWithHint: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kGradientEndColor, width: 2)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.redAccent, width: 1.5)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.redAccent, width: 2)),
    );
  }

  Widget _buildSubmitButton() {
    return InkWell(
      onTap: _isLoading ? null : _submitQuestion,
      borderRadius: BorderRadius.circular(30),
      child: Ink(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [kGradientStartColor, kGradientEndColor]),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: kGradientEndColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Center(
          child: _isLoading
              ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
              : Text('Submit Question', style: GoogleFonts.lato(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}