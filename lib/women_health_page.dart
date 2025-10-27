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

class WomenHealthPage extends StatelessWidget {
  const WomenHealthPage({Key? key}) : super(key: key);

  // --- Content from the original page ---
  final List<String> _reproductiveHealthPoints = const [
    'Regular Gynaecological Check-ups are recommended.',
    'Track your menstrual cycle for insights into your health.',
    'Discuss any unusual pain or heavy bleeding with a doctor.',
  ];

  final List<String> _boneHealthPoints = const [
    'Ensure adequate Calcium intake (e.g., dairy, leafy greens).',
    'Get enough Vitamin D (from sunlight and fortified foods).',
    'Engage in weight-bearing exercises like walking or jogging.',
    'Avoid smoking and excessive alcohol consumption.',
  ];

  final List<String> _mentalHealthPoints = const [
    'Practice mindfulness and meditation to manage stress.',
    'Ensure you get sufficient, quality sleep each night.',
    'Maintain a balanced diet and regular exercise routine.',
    'Seek professional help if experiencing persistent sadness.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Women\'s Health',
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
              'Empowering Women Through Health',
              style: GoogleFonts.lato(fontSize: 24, fontWeight: FontWeight.bold, color: kTextColor),
            ),
            const SizedBox(height: 8),
            Text(
              'Explore valuable information on key aspects of women\'s health. For personalized advice, please book a consultation.',
              style: GoogleFonts.lato(fontSize: 16, color: kSubtleTextColor, height: 1.4),
            ),
            const SizedBox(height: kDefaultPadding * 1.5),

            // --- "Book Appointment" CTA Card ---
            _buildBookingCard(context),
            const SizedBox(height: kDefaultPadding * 1.5),

            // --- Health Topic Cards ---
            _buildHealthTopicCard(
              title: 'Reproductive Health',
              icon: Icons.female_rounded,
              intro: 'Understanding your reproductive health is key. Regular menstrual cycles are a vital sign of well-being.',
              points: _reproductiveHealthPoints,
            ),
            const SizedBox(height: kDefaultPadding),
            _buildHealthTopicCard(
              title: 'Bone Health & Osteoporosis',
              icon: Icons.health_and_safety_rounded,
              intro: 'Women are at a higher risk of developing osteoporosis. Building strong bones early in life is crucial.',
              points: _boneHealthPoints,
            ),
            const SizedBox(height: kDefaultPadding),
            _buildHealthTopicCard(
              title: 'Mental Well-being',
              icon: Icons.self_improvement_rounded,
              intro: 'Mental health is as important as physical health. Prioritizing it can significantly improve quality of life.',
              points: _mentalHealthPoints,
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
            'Ready for a Consultation?',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            'Speak with a specialist about your health.',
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
                  // Make sure this string matches the specialty name in your database.
                  builder: (context) => const HospitalListPage(
                    specialtyFilter: 'Obstetrician and Gynaecologist',
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: kGradientStartColor,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Book an Appointment', style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold)),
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
              'The information provided is for general purposes and does not constitute medical advice. Always consult a qualified healthcare professional for health concerns.',
              style: GoogleFonts.lato(fontSize: 14, color: kSubtleTextColor, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}