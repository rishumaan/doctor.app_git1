// lib/read_tq.dart

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:askmydok/model/qna_model.dart'; // Your updated model
import 'dart:collection'; // Needed for LinkedHashMap
import 'package:google_fonts/google_fonts.dart'; // Using Google Fonts for consistency

// 🔵 Theme Constants
const kPrimaryColor = Color(0xFF193C8D);
const kBackgroundColor = Colors.white;
const kTextColor = Colors.black;
const kSubtleTextColor = Color(0xFF555555);
const kDefaultPadding = 16.0;

class DoctorQnA extends StatefulWidget {
  const DoctorQnA({super.key});

  @override
  State<DoctorQnA> createState() => _DoctorQnAState();
}

class _DoctorQnAState extends State<DoctorQnA> {
  bool _isLoading = true;
  String? _error;

  Map<String, List<QnAModel>> _groupedQnA = LinkedHashMap();
  List<String> _filteredQuestions = [];

  final String _apiUrl = "https://receptionist.askmydok.com/app_backend/get_trending_qna.php";

  @override
  void initState() {
    super.initState();
    _fetchAndGroupQnA();
  }

  Future<void> _fetchAndGroupQnA() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final List<QnAModel> allAnswers = data.map((json) => QnAModel.fromJson(json)).toList();

        final tempGroupedMap = LinkedHashMap<String, List<QnAModel>>();
        for (var qna in allAnswers) {
          if (!tempGroupedMap.containsKey(qna.question)) {
            tempGroupedMap[qna.question] = [];
          }
          tempGroupedMap[qna.question]!.add(qna);
        }

        if (mounted) {
          setState(() {
            _groupedQnA = tempGroupedMap;
            _filteredQuestions = _groupedQnA.keys.toList();
            _isLoading = false;
          });
        }
      } else {
        throw Exception('Failed to load Q&A data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst("Exception: ", "");
          _isLoading = false;
        });
      }
    }
  }

  void _filterQnA(String text) {
    final query = text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredQuestions = _groupedQnA.keys.toList();
      } else {
        _filteredQuestions = _groupedQnA.keys.where((question) {
          if (question.toLowerCase().contains(query)) {
            return true;
          }
          final answers = _groupedQnA[question]!;
          return answers.any((answer) => answer.doctorName.toLowerCase().contains(query));
        }).toList();
      }
    });
  }

  Icon _getIconForCategory(String? category) {
    // You can customize icons based on question categories
    switch (category) {
      case 'General': return const Icon(Icons.local_hospital_outlined, color: kPrimaryColor);
      case 'Diet': return const Icon(Icons.restaurant_menu, color: kPrimaryColor);
      case 'Mental Health': return const Icon(Icons.psychology_outlined, color: kPrimaryColor);
      default: return const Icon(Icons.help_outline, color: kPrimaryColor);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: Text('Trending Q&A', style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        elevation: 4.0,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(kDefaultPadding, kDefaultPadding, kDefaultPadding, 0),
        child: Column(
          children: [
            TextField(
              onChanged: _filterQnA,
              style: GoogleFonts.lato(color: kTextColor),
              decoration: InputDecoration(
                hintText: 'Search Questions or Doctors...',
                hintStyle: GoogleFonts.lato(color: kSubtleTextColor),
                prefixIcon: const Icon(Icons.search, color: kPrimaryColor),
                filled: true,
                fillColor: const Color(0xFFF4F7FF),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kPrimaryColor, width: 1.5)),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: kPrimaryColor));
    }
    if (_error != null) {
      return Center(child: Text('Error: $_error', textAlign: TextAlign.center, style: GoogleFonts.lato(color: Colors.red, fontSize: 16)));
    }
    if (_filteredQuestions.isEmpty) {
      return Center(child: Text('No questions found.', style: GoogleFonts.lato(color: kSubtleTextColor, fontSize: 16)));
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8.0, bottom: kDefaultPadding),
      itemCount: _filteredQuestions.length,
      itemBuilder: (context, index) {
        final String questionText = _filteredQuestions[index];
        final List<QnAModel> answers = _groupedQnA[questionText]!;
        final String? category = answers.first.category;

        return Card(
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ExpansionTile(
            leading: _getIconForCategory(category),
            title: Text(
              questionText,
              style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: kTextColor, fontSize: 16),
            ),
            iconColor: kPrimaryColor,
            collapsedIconColor: kSubtleTextColor,
            children: answers.map((answerModel) {
              return _buildAnswerWidget(answerModel);
            }).toList(),
          ),
        );
      },
    );
  }

  // --- MODIFIED: This widget now includes the verified icon ---
  Widget _buildAnswerWidget(QnAModel answer) {
    final locationParts = <String>[];
    if (answer.hospitalName != null && answer.hospitalName!.isNotEmpty) {
      locationParts.add(answer.hospitalName!);
    }
    if (answer.city != null && answer.city!.isNotEmpty) {
      locationParts.add(answer.city!);
    }
    final String locationString = locationParts.join(', ');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(kDefaultPadding, 0, kDefaultPadding, kDefaultPadding),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE), width: 1.0)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: kDefaultPadding, left: 8, right: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- START: MODIFIED SECTION ---
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.verified_rounded, color: Colors.blue, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    answer.answer,
                    style: GoogleFonts.lato(fontSize: 15, color: kSubtleTextColor, height: 1.4),
                  ),
                ),
              ],
            ),
            // --- END: MODIFIED SECTION ---
            const SizedBox(height: 16),
            // Doctor Info
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.medical_services_outlined, color: kPrimaryColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Answer by Dr. ${answer.doctorName}",
                        style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: kTextColor),
                      ),
                      if (answer.speciality != null && answer.speciality!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          answer.speciality!,
                          style: GoogleFonts.lato(color: kPrimaryColor, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                      if (locationString.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          locationString,
                          style: GoogleFonts.lato(color: kSubtleTextColor, fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}