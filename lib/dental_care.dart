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

class DentalCarePage extends StatelessWidget {
  const DentalCarePage({Key? key}) : super(key: key);

  final List<String> _brushingTips = const [
    'Brush at least twice a day for two minutes with fluoride toothpaste.',
    'Use a soft-bristled brush and gentle, circular motions.',
    'Floss daily to remove food trapped between teeth and under the gum line.',
  ];

  final List<String> _checkupTips = const [
    'Visit your dentist at least once a year, or as recommended.',
    'Professional cleanings remove tartar buildup that home care cannot.',
    'Early detection of issues can prevent more serious problems.',
  ];

  final List<String> _nutritionTips = const [
    'Limit sugary snacks, sodas, and acidic drinks.',
    'Choose water to stay hydrated and cleanse your mouth.',
    'Eat plenty of fruits, vegetables, and whole grains.',
    'Dairy products provide calcium for strong teeth and bones.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Dental Care',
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
            Text(
              'A Guide to Your Oral Health',
              style: GoogleFonts.lato(fontSize: 24, fontWeight: FontWeight.bold, color: kTextColor),
            ),
            const SizedBox(height: 8),
            Text(
              'Explore tips and information to keep your smile bright and healthy. For a professional assessment, book a check-up.',
              style: GoogleFonts.lato(fontSize: 16, color: kSubtleTextColor, height: 1.4),
            ),
            const SizedBox(height: kDefaultPadding * 1.5),
            _buildBookingCard(context),
            const SizedBox(height: kDefaultPadding * 1.5),
            _buildHealthTopicCard(
              title: 'Brushing & Flossing',
              icon: Icons.cleaning_services_rounded,
              intro: 'Proper brushing and flossing are the cornerstones of good oral hygiene, preventing cavities and gum disease.',
              points: _brushingTips,
            ),
            const SizedBox(height: kDefaultPadding),
            _buildHealthTopicCard(
              title: 'Regular Dental Check-ups',
              icon: Icons.event_seat_rounded,
              intro: 'Professional cleanings and check-ups are vital for spotting problems early that you might miss at home.',
              points: _checkupTips,
            ),
            const SizedBox(height: kDefaultPadding),
            _buildHealthTopicCard(
              title: 'Nutrition and Oral Health',
              icon: Icons.restaurant_menu_rounded,
              intro: 'What you eat significantly impacts your oral health. A balanced diet supports strong teeth and healthy gums.',
              points: _nutritionTips,
            ),
            const SizedBox(height: kDefaultPadding * 2),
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
            'Ready for a Check-up?',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            'Schedule your next dental visit with ease.',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(fontSize: 14, color: Colors.white70),
          ),
          const SizedBox(height: kDefaultPadding),
          ElevatedButton(
            // --- MODIFICATION START ---
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  // We now pass a filter to HospitalListPage.
                  // This tells the next page to only show doctors
                  // whose specialty is 'Dental'.
                  builder: (context) => const HospitalListPage(
                    specialtyFilter: 'Dentist',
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
              'This page provides general information and is not a substitute for professional medical advice. Always consult a qualified dentist for diagnosis and treatment.',
              style: GoogleFonts.lato(fontSize: 14, color: kSubtleTextColor, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}