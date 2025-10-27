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

class HairSkinSpecialistPage extends StatelessWidget {
  const HairSkinSpecialistPage({Key? key}) : super(key: key);

  // --- Content from the original page ---
  final List<String> _hairCareTips = const [
    'Use a mild shampoo and avoid daily washing.',
    'Massage your scalp to improve blood circulation.',
    'Avoid excessive heat styling or chemical treatments.',
  ];

  final List<String> _skinCareTips = const [
    'Wash your face twice daily with a gentle cleanser.',
    'Stay hydrated and maintain a balanced diet.',
    'Use sunscreen daily to protect from UV rays.',
    'Avoid touching your face with unwashed hands.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hair & Skin Specialist',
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
              'Your Guide to Healthy Hair & Skin',
              style: GoogleFonts.lato(fontSize: 24, fontWeight: FontWeight.bold, color: kTextColor),
            ),
            const SizedBox(height: 8),
            Text(
              'Learn how to care for your hair and skin. For specific concerns, book a consultation with our specialists.',
              style: GoogleFonts.lato(fontSize: 16, color: kSubtleTextColor, height: 1.4),
            ),
            const SizedBox(height: kDefaultPadding * 1.5),

            // --- "Book Appointment" CTA Card ---
            _buildBookingCard(context),
            const SizedBox(height: kDefaultPadding * 1.5),

            // --- Tips Sections ---
            _buildTipsCard(
              title: 'Essential Hair Care Tips',
              icon: Icons.health_and_safety_rounded,
              tips: _hairCareTips,
            ),
            const SizedBox(height: kDefaultPadding),
            _buildTipsCard(
              title: 'Fundamental Skin Care Tips',
              icon: Icons.face_retouching_natural_rounded,
              tips: _skinCareTips,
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
            'Need a Hair or Skin Specialist?',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            'Get expert advice for your concerns.',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(fontSize: 14, color: Colors.white70),
          ),
          const SizedBox(height: kDefaultPadding),
          ElevatedButton(
            // --- MODIFICATION START ---
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  // Pass the specialty filter to the next page.
                  // Make sure this string matches the specialty name in your database.
                  builder: (context) => const HospitalListPage(
                    specialtyFilter: 'Dermatologist',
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

  /// A reusable card for displaying a list of tips.
  Widget _buildTipsCard({required String title, required IconData icon, required List<String> tips}) {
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
          Column(
            children: tips.map((tip) => _buildTipItem(tip)).toList(),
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
              'This page provides general information and is not a substitute for medical advice. Please consult a qualified specialist for diagnosis and treatment.',
              style: GoogleFonts.lato(fontSize: 14, color: kSubtleTextColor, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}