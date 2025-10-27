import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// --- Re-using the same UI constants for consistency ---
const kGradientStartColor = Color(0xFF6A11CB);
const kGradientEndColor = Color(0xFF2575FC);
const kAccentColor = Colors.amber;
const kSubtleTextColor = Color(0xFF666666);
const kTextColor = Color(0xFF333333);
const kBackgroundColor = Color(0xFFF4F7FF);
const kDefaultPadding = 16.0;

class ReadAboutHealthPage extends StatelessWidget {
  const ReadAboutHealthPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Read About Health', style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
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
              'Your Health, Our Priority',
              style: GoogleFonts.lato(fontSize: 24, fontWeight: FontWeight.bold, color: kTextColor),
            ),
            const SizedBox(height: 8),
            Text(
              'Explore articles to help you stay healthy and informed. This information is for educational purposes only and should not replace professional medical advice.',
              style: GoogleFonts.lato(fontSize: 16, color: kSubtleTextColor, height: 1.4),
            ),
            const SizedBox(height: kDefaultPadding * 2),

            // --- Health Topic 1: Importance of Hydration ---
            _buildArticleCard(
              icon: Icons.water_drop_rounded,
              title: 'The Importance of Staying Hydrated',
              intro: 'Water is essential for life. It makes up about 60% of your body weight and is involved in many crucial bodily functions, including:',
              points: [
                'Regulating body temperature',
                'Lubricating joints',
                'Delivering nutrients to cells',
                'Flushing out waste products',
                'Maintaining blood volume',
              ],
              conclusion: 'Dehydration can lead to fatigue, headaches, and impaired physical and cognitive performance. Aim to drink at least 8 glasses of water a day, and more if you are active or in hot climates.',
            ),
            const SizedBox(height: kDefaultPadding * 1.5),

            // --- Health Topic 2: Benefits of Regular Exercise ---
            _buildArticleCard(
              icon: Icons.directions_run_rounded,
              title: 'Benefits of Regular Physical Activity',
              intro: 'Regular exercise is one of the best things you can do for your health. It can help you:',
              points: [
                'Control your weight',
                'Reduce risk of heart disease & type 2 diabetes',
                'Strengthen your bones and muscles',
                'Improve your mental health and mood',
                'Boost your energy levels',
                'Improve sleep quality',
              ],
              conclusion: 'Try to get at least 150 minutes of moderate-intensity aerobic activity each week, along with muscle-strengthening activities on 2 or more days.',
            ),
            const SizedBox(height: kDefaultPadding * 1.5),

            // --- NEW CONTENT: Health Topic 3: Balanced Diet ---
            _buildArticleCard(
              icon: Icons.lunch_dining_rounded,
              title: 'Eating a Balanced Diet',
              intro: 'A balanced diet provides your body with the nutrients it needs to function correctly. To get the proper nutrition from your diet, you should consume the majority of your daily calories in:',
              points: [
                'A variety of fresh fruits and vegetables',
                'Whole grains over refined grains',
                'Lean proteins like fish, chicken, beans, and lentils',
                'Healthy fats from avocados, nuts, and olive oil',
                'Limited amounts of processed foods and sugary drinks',
              ],
              conclusion: 'Focus on creating a colorful plate at every meal to ensure you\'re getting a wide range of vitamins and minerals for optimal health.',
            ),
            const SizedBox(height: kDefaultPadding * 1.5),

            // --- NEW CONTENT: Health Topic 4: Quality Sleep ---
            _buildArticleCard(
              icon: Icons.bedtime_rounded,
              title: 'The Power of Quality Sleep',
              intro: 'Sleep is not just rest; it\'s a critical period for your body and brain to repair and recharge. Consistently getting good sleep offers numerous benefits:',
              points: [
                'Improves concentration and productivity',
                'Boosts immune function against viruses and bacteria',
                'Helps regulate mood and reduces stress',
                'Supports heart health and regulates blood sugar',
                'Aids in memory consolidation and learning',
              ],
              conclusion: 'Most adults need 7-9 hours of quality sleep per night. Creating a relaxing, screen-free bedtime routine can significantly improve your sleep quality.',
            ),
            const SizedBox(height: kDefaultPadding * 1.5),

            // --- NEW CONTENT: Health Topic 5: Stress Management ---
            _buildArticleCard(
              icon: Icons.self_improvement_rounded,
              title: 'Managing Stress for Better Health',
              intro: 'Chronic stress can negatively impact your physical and mental health. Learning to manage it is crucial for overall well-being. Consider these effective techniques:',
              points: [
                'Practice mindfulness or meditation daily',
                'Engage in regular physical activity as a natural stress-reliever',
                'Connect with friends and family for social support',
                'Spend time on hobbies and activities you enjoy',
                'Ensure you are getting enough sleep and eating well',
              ],
              conclusion: 'If you feel overwhelmed, don\'t hesitate to speak with a mental health professional. They can provide tools and strategies to help you cope effectively.',
            ),
            const SizedBox(height: kDefaultPadding * 2),

            // --- Disclaimer Section ---
            _buildDisclaimer(),
          ],
        ),
      ),
    );
  }

  /// A reusable widget to create a styled article card.
  Widget _buildArticleCard({
    required IconData icon,
    required String title,
    required String intro,
    required List<String> points,
    required String conclusion,
  }) {
    return Container(
      padding: const EdgeInsets.all(kDefaultPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: kGradientEndColor, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.lato(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: kTextColor,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Text(
            intro,
            style: GoogleFonts.lato(fontSize: 15, color: kSubtleTextColor, height: 1.4),
          ),
          const SizedBox(height: 12),
          // Using a Column and map to build the list of points
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: points.map((point) => _buildBenefitPoint(point)).toList(),
          ),
          const SizedBox(height: 12),
          Text(
            conclusion,
            style: GoogleFonts.lato(fontSize: 15, color: kSubtleTextColor, height: 1.4),
          ),
        ],
      ),
    );
  }

  /// A helper widget for a single bullet point with a checkmark icon.
  Widget _buildBenefitPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.lato(fontSize: 15, color: kSubtleTextColor, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  /// A widget for the final disclaimer.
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Disclaimer',
                  style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold, color: kAccentColor.shade700),
                ),
                const SizedBox(height: 4),
                Text(
                  'The information provided on this page is for general informational purposes only. Always consult with a qualified healthcare professional for any health concerns or before making any decisions related to your health or treatment.',
                  style: GoogleFonts.lato(fontSize: 14, color: kSubtleTextColor, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}