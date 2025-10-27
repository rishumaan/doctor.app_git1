import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:askmydok/doctor_full_profile_page.dart';

// Re-using constants from your HomePage
const kGradientStartColor = Color(0xFF173D9E);
const kGradientEndColor = Color(0xFF1146CB);
const kBackgroundColor = Color(0xFFF4F7FF);
const kTextColor = Color(0xFF333333);
const kSubtleTextColor = Color(0xFF666666);
const kDefaultPadding = 16.0;

// Data model for a single answer
class Answer {
  final String answerText;
  final int doctorId;
  final String doctorName;
  final String? specialty;
  final String? hospitalName;
  final String? city;

  Answer({
    required this.answerText,
    required this.doctorId,
    required this.doctorName,
    this.specialty,
    this.hospitalName,
    this.city,
  });

  factory Answer.fromJson(Map<String, dynamic> json) {
    return Answer(
      answerText: json['answer_text'] ?? 'No answer provided.',
      doctorId: int.tryParse(json['doctor_id'].toString()) ?? 0,
      doctorName: json['doctor_name'] ?? 'Anonymous',
      specialty: json['specialty'],
      hospitalName: json['hospital_name'],
      city: json['city'],
    );
  }
}

class QuestionAnswersPage extends StatefulWidget {
  final int questionId;
  final String questionText;

  const QuestionAnswersPage({
    super.key,
    required this.questionId,
    required this.questionText,
  });

  @override
  State<QuestionAnswersPage> createState() => _QuestionAnswersPageState();
}

class _QuestionAnswersPageState extends State<QuestionAnswersPage> {
  Future<List<Answer>>? _answersFuture;

  @override
  void initState() {
    super.initState();
    _answersFuture = _fetchAnswersForQuestion();
  }

  Future<List<Answer>> _fetchAnswersForQuestion() async {
    final url = Uri.parse('https://receptionist.askmydok.com/app_backend/answers_for_question.php');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'question_id': widget.questionId}),
      );

      if (response.statusCode == 200) {
        final decodedResponse = json.decode(response.body);
        if (decodedResponse['status'] == 'success' && decodedResponse['data'] is List) {
          final List<dynamic> data = decodedResponse['data'];
          return data.map((json) => Answer.fromJson(json)).toList();
        } else {
          throw Exception('Invalid response format from server.');
        }
      } else {
        throw Exception('Failed to load answers. Status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch answers: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: Text('All Answers', style: GoogleFonts.lato()),
        backgroundColor: kGradientStartColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(kDefaultPadding, kDefaultPadding, kDefaultPadding, kDefaultPadding),
              child: _buildQuestionHeader(),
            ),
          ),
          FutureBuilder<List<Answer>>(
            future: _answersFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
              } else if (snapshot.hasError) {
                return SliverFillRemaining(child: Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red))));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const SliverFillRemaining(child: Center(child: Text('No answers found for this question yet.')));
              }

              final answers = snapshot.data!;
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: _buildAnswerCard(answers[index]),
                      );
                    },
                    childCount: answers.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionHeader() {
    return Container(
      padding: const EdgeInsets.all(kDefaultPadding),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300)
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.help_outline_rounded, color: kGradientEndColor, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.questionText,
              style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 17, color: kTextColor, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  // --- MODIFIED: This widget now includes the verified icon ---
  Widget _buildAnswerCard(Answer answer) {
    String displayLocation = [answer.hospitalName, answer.city]
        .where((s) => s != null && s.isNotEmpty)
        .join(', ');

    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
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
                    answer.answerText,
                    style: GoogleFonts.lato(fontSize: 15, color: kSubtleTextColor, height: 1.5),
                  ),
                ),
              ],
            ),
            // --- END: MODIFIED SECTION ---
            const Divider(height: 24, thickness: 1),
            InkWell(
              onTap: () {
                if (answer.doctorId > 0) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => DoctorFullProfilePage(doctorId: answer.doctorId)),
                  );
                }
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '- Dr. ${answer.doctorName} (${answer.specialty ?? 'Specialist'})',
                      style: GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.bold, color: kGradientStartColor),
                    ),
                    if (displayLocation.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text('   $displayLocation', style: GoogleFonts.lato(fontSize: 13, color: kSubtleTextColor)),
                    ],
                    if (answer.doctorId > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Tap to view profile',
                        style: GoogleFonts.lato(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                    ]
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}