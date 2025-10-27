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

class ENTPage extends StatelessWidget {
  const ENTPage({Key? key}) : super(key: key);

  // --- Content from the original page ---
  final List<String> _earCareTips = const [
    'Avoid inserting cotton swabs or sharp objects into your ears.',
    'Protect your ears from excessive noise with earplugs.',
    'Seek medical attention for persistent ear pain or hearing loss.',
  ];

  final List<String> _nasalHealthTips = const [
    'Keep nasal passages moist, especially in dry climates.',
    'Identify and avoid common allergens to prevent irritation.',
    'Consult a doctor for chronic nasal congestion or severe allergies.',
  ];

  final List<String> _throatHealthTips = const [
    'Stay hydrated to keep your throat moist and healthy.',
    'Avoid shouting or excessive voice strain to protect vocal cords.',
    'Quit smoking to reduce throat irritation and cancer risk.',
    'Seek medical advice for a persistent sore throat or voice changes.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ENT (Ear, Nose, Throat)',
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
              'Ear, Nose, and Throat Health',
              style: GoogleFonts.lato(fontSize: 24, fontWeight: FontWeight.bold, color: kTextColor),
            ),
            const SizedBox(height: 8),
            Text(
              'Learn about common ENT conditions and how to maintain the health of these vital, interconnected systems.',
              style: GoogleFonts.lato(fontSize: 16, color: kSubtleTextColor, height: 1.4),
            ),
            const SizedBox(height: kDefaultPadding * 1.5),

            // --- "Book Appointment" CTA Card ---
            _buildBookingCard(context),
            const SizedBox(height: kDefaultPadding * 1.5),

            // --- Health Topic Cards ---
            _buildHealthTopicCard(
              title: 'Ear Care & Hearing Health',
              icon: Icons.hearing_rounded,
              intro: 'Ears are delicate organs responsible for hearing and balance. Proper care is essential for long-term health.',
              points: _earCareTips,
            ),
            const SizedBox(height: kDefaultPadding),
            _buildHealthTopicCard(
              title: 'Nasal Health & Allergies',
              icon: Icons.air_rounded,
              intro: 'The nose filters and warms air. Allergies and colds can significantly impact its function and your comfort.',
              points: _nasalHealthTips,
            ),
            const SizedBox(height: kDefaultPadding),
            _buildHealthTopicCard(
              title: 'Throat Health & Voice Care',
              icon: Icons.mic_external_on_rounded,
              intro: 'Your throat is essential for speaking, swallowing, and breathing. Overuse and infections can affect its health.',
              points: _throatHealthTips,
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
            'Need an ENT Specialist?',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            'Get expert advice for your ENT concerns.',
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
                  // Make sure the string 'ENT Specialist' matches the
                  // specialty name in your database.
                  builder: (context) => const HospitalListPage(
                    specialtyFilter: 'ENT(Ear,Nose,Throat)',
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
              'This page provides general information and does not constitute medical advice. Always consult a qualified ENT specialist for diagnosis and treatment.',
              style: GoogleFonts.lato(fontSize: 14, color: kSubtleTextColor, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}