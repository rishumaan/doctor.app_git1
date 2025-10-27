import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:askmydok/hospital_list_page.dart';

const kGradientStartColor = Color(0xFF6A11CB);
const kGradientEndColor = Color(0xFF2575FC);
const kAccentColor = Colors.amber;
const kSubtleTextColor = Color(0xFF666666);
const kTextColor = Color(0xFF333333);
const kBackgroundColor = Color(0xFFF4F7FF);
const kDefaultPadding = 16.0;

class ChildSpecialtyPage extends StatelessWidget {
  const ChildSpecialtyPage({Key? key}) : super(key: key);

  // --- Content from the original page ---
  final List<String> _vaccinationPoints = const [
    'Protects against diseases like measles, mumps, polio, and more.',
    'Follow your pediatrician\'s recommended immunization schedule.',
    'Consult your doctor for any concerns about vaccines.',
  ];

  final List<String> _eatingHabitsPoints = const [
    'Offer plenty of fruits and vegetables daily.',
    'Include lean proteins and whole grains in their diet.',
    'Limit sugary drinks, processed foods, and unhealthy fats.',
    'Make mealtimes enjoyable and stress-free.',
  ];

  final List<String> _milestonesPoints = const [
    'Track your child\'s milestones (e.g., sitting, crawling, first words).',
    'Provide stimulating environments for play and learning.',
    'Discuss any concerns about developmental delays with your pediatrician.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Child Specialist',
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
              'Nurturing Healthy Futures',
              style: GoogleFonts.lato(fontSize: 24, fontWeight: FontWeight.bold, color: kTextColor),
            ),
            const SizedBox(height: 8),
            Text(
              'Explore essential information on child health and growth. For personalized advice, always consult a pediatrician.',
              style: GoogleFonts.lato(fontSize: 16, color: kSubtleTextColor, height: 1.4),
            ),
            const SizedBox(height: kDefaultPadding * 1.5),

            // --- "Book Appointment" CTA Card ---
            _buildBookingCard(context),
            const SizedBox(height: kDefaultPadding * 1.5),

            // --- Health Topic Cards ---
            _buildHealthTopicCard(
              title: 'Childhood Vaccinations',
              icon: Icons.vaccines_rounded,
              intro: 'Vaccinations are crucial for protecting children from many serious and potentially fatal diseases.',
              points: _vaccinationPoints,
            ),
            const SizedBox(height: kDefaultPadding),
            _buildHealthTopicCard(
              title: 'Healthy Eating Habits',
              icon: Icons.restaurant_rounded,
              intro: 'A balanced diet provides the necessary nutrients for a child\'s growth, development, and energy.',
              points: _eatingHabitsPoints,
            ),
            const SizedBox(height: kDefaultPadding),
            _buildHealthTopicCard(
              title: 'Developmental Milestones',
              icon: Icons.child_friendly_rounded,
              intro: 'Knowing developmental milestones can help identify if your child is on track and when to seek advice.',
              points: _milestonesPoints,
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
            'Need a Pediatrician?',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            'Get expert care for your child\'s health.',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(fontSize: 14, color: Colors.white70),
          ),
          const SizedBox(height: kDefaultPadding),
          ElevatedButton(
            // --- MODIFICATION START ---
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  // Pass the specialty filter to the HospitalListPage.
                  // This tells the subsequent pages to only show doctors
                  // with the 'Child Specialist' specialty.
                  builder: (context) => const HospitalListPage(
                    specialtyFilter: 'pediatrician',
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
              'This page provides general information and does not constitute medical advice. Always consult a qualified pediatrician for your child\'s health needs.',
              style: GoogleFonts.lato(fontSize: 14, color: kSubtleTextColor, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}