import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:askmydok/hospital_list_page.dart';

// --- Re-using the same UI constants for consistency ---
const kGradientStartColor = Color(0xFF6A11CB);
const kGradientEndColor = Color(0xFF2575FC);
const kAccentColor = Colors.amber;
const kSubtleTextColor = Color(0xFF666666);
const kTextColor = Color(0xFF333333);
const kBackgroundColor = Color(0xFFF4F7FF);
const kDefaultPadding = 16.0;

class MentalWellnessPage extends StatelessWidget {
  const MentalWellnessPage({Key? key}) : super(key: key);

  // --- Content from the original page ---
  final List<String> _stressTips = const [
    'Practice deep breathing and meditation daily.',
    'Take short, mindful breaks during work or study.',
    'Set boundaries and avoid information overload.',
  ];

  final List<String> _connectionTips = const [
    'Call or meet a friend or family member regularly.',
    'Join clubs or groups that align with your interests.',
    'Practice active listening to strengthen bonds.',
  ];

  final List<String> _lifestyleTips = const [
    'Aim for 7–8 hours of quality sleep each night.',
    'Eat fresh, balanced meals to fuel your brain.',
    'Engage in daily movement, like walking or stretching.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mental Wellness',
          style: GoogleFonts.lato(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Page Header ---
            Text(
              'Nurturing Your Mental Health',
              style: GoogleFonts.lato(fontSize: 24, fontWeight: FontWeight.bold, color: kTextColor),
            ),
            const SizedBox(height: 8),
            Text(
              'Explore effective ways to reduce stress, improve mood, and build emotional resilience for a healthier, happier life.',
              style: GoogleFonts.lato(fontSize: 16, color: kSubtleTextColor, height: 1.4),
            ),
            const SizedBox(height: kDefaultPadding * 1.5),

            // --- "Talk to a Counselor" CTA Card ---
            _buildBookingCard(context),
            const SizedBox(height: kDefaultPadding * 1.5),

            // --- Health Topic Cards ---
            _buildHealthTopicCard(
              title: 'Manage Stress Mindfully',
              icon: Icons.self_improvement_rounded,
              intro: 'Chronic stress affects your mental and physical health. Daily mindfulness can help manage it effectively.',
              points: _stressTips,
            ),
            const SizedBox(height: kDefaultPadding),
            _buildHealthTopicCard(
              title: 'Stay Connected & Social',
              icon: Icons.people_alt_rounded,
              intro: 'Strong social connections can protect against anxiety and depression by providing support and a sense of belonging.',
              points: _connectionTips,
            ),
            const SizedBox(height: kDefaultPadding),
            _buildHealthTopicCard(
              title: 'Sleep, Nutrition & Movement',
              icon: Icons.bedtime_rounded,
              intro: 'Your brain needs rest, good food, and physical activity to stay emotionally fit and function optimally.',
              points: _lifestyleTips,
            ),
            const SizedBox(height: kDefaultPadding * 2),

            // --- Disclaimer ---
            _buildDisclaimer(),
          ],
        ),
      ),
    );
  }

  /// Builds the styled call-to-action card for booking.
  Widget _buildBookingCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(kDefaultPadding),
      decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [kGradientStartColor, kGradientEndColor]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: kGradientEndColor.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Need Mental Support?',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            'Confidential counseling is available.',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(fontSize: 14, color: Colors.white70),
          ),
          const SizedBox(height: kDefaultPadding),
          ElevatedButton(
            // --- MODIFICATION START ---
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  // Pass the specialty filter to the next page.
                  // Ensure this string matches the specialty in your database.
                  builder: (context) => const HospitalListPage(
                    specialtyFilter: 'Psychiatrist',
                  ),
                ),
              );
            },
            // --- MODIFICATION END ---
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: kGradientStartColor,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Book An Appointment', style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  /// A reusable card for displaying a health topic with an intro and points.
  Widget _buildHealthTopicCard({
    required String title,
    required IconData icon,
    required String intro,
    required List<String> points,
  }) {
    return Container(
      padding: const EdgeInsets.all(kDefaultPadding),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: kGradientEndColor, size: 24),
              const SizedBox(width: 12),
              Text(
                title,
                style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: kTextColor),
              ),
            ],
          ),
          const Divider(height: 20),
          Text(
            intro,
            style: GoogleFonts.lato(fontSize: 15, color: kSubtleTextColor, height: 1.4),
          ),
          const SizedBox(height: 12),
          Column(
            children: points.map((point) => _buildTipItem(point)).toList(),
          ),
        ],
      ),
    );
  }

  /// A helper for a single bullet point item.
  Widget _buildTipItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: GoogleFonts.lato(fontSize: 15, color: kSubtleTextColor, height: 1.3)),
          ),
        ],
      ),
    );
  }

  /// The standard disclaimer widget.
  Widget _buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(kDefaultPadding),
      decoration: BoxDecoration(
        color: kAccentColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kAccentColor.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: kAccentColor.shade700, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'The tips shared are for educational purposes and not a replacement for professional care. Please consult a mental health professional for personalized advice.',
              style: GoogleFonts.lato(fontSize: 14, color: kSubtleTextColor, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}