import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // <-- ADDED THIS IMPORT
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

const String appStoreLink = "https://play.google.com/store/apps/details?id=com.example.myapp";
const String shareText = "Simplify your healthcare journey! Discover and book appointments with ease using this intuitive Doctor Appointment App. Download it here: $appStoreLink";

class PatientShareAppPage extends StatelessWidget {
  const PatientShareAppPage({super.key});

  // Function to handle the patientapp sharing logic (opens native share sheet)
  void _shareApp(BuildContext context) {
    // This is the message that will be shared.
    // Replace with your actual patientapp store link when published!
    const String appStoreLink = "https://play.google.com/store/apps/details?id=com.example.myapp";
    const String shareText = "Simplify your healthcare journey! Discover and book appointments with ease using this intuitive Doctor Appointment App. Download it here: $appStoreLink";

    // Use the Share.share method from share_plus to open the native share sheet
    Share.share(shareText, subject: 'Discover the Doctor Appointment App');

    // Optional: Provide immediate feedback to the user that sharing options are opening
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening share options...')),
    );
  }

  void _shareViaWhatsApp() async {
    final message = Uri.encodeComponent(shareText);
    final url = "https://wa.me/?text=$message";
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      // --- MODIFIED: The debugPrint call is now guarded ---
      if (kDebugMode) {
        // Optionally show an error message if WhatsApp is not installed
        debugPrint("Could not launch WhatsApp");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5), // Soft light grey background

      appBar: AppBar(
        backgroundColor: const Color(0xFF1146CB),
        title: const Text(
          'Share Our App', // Page title
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w600, // Slightly lighter bold for elegance
          ),
        ),
        centerTitle: true,
        elevation: 8,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        leading: BackButton(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 35), // Increased overall padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center, // Center content horizontally
          children: [
            // Professional App Icon Placeholder
            Container(
              padding: const EdgeInsets.all(20), // Increased padding for icon
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25), // More rounded
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3), // Softer shadow
                    spreadRadius: 3,
                    blurRadius: 7,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.health_and_safety_outlined, // More professional and relevant icon
                size: 90, // Larger icon
                color: Color(0xFF173D9E), // Matching indigo accent
              ),
            ),
            const SizedBox(height: 35), // Increased spacing

            // App Title - Professional and Benefit-Oriented
            const Text(
              'Your Essential Health Companion',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28, // Adjusted font size
                fontWeight: FontWeight.w800, // Stronger weight for impact
                color: Color(0xFF1146CB), // Indigo accent
              ),
            ),
            const SizedBox(height: 18), // Adjusted spacing

            // App Description - Benefit-Oriented
            const Text(
              'Empower your loved ones to effortlessly manage their health appointments, find trusted doctors, and stay informed. Share the convenience and care of this patientapp with your network.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                height: 1.7, // Improved line height
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 50), // Increased spacing

            // Main Share Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.share, color: Colors.white),
                label: const Text(
                  'Share App via Messaging', // More descriptive label
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF173D9E), // Amber for strong contrast/CTA
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 6, // Stronger shadow
                ),
                onPressed: _shareViaWhatsApp,
              ),
            ),
            const SizedBox(height: 40), // Spacing before QR code section

            // Final spacing
          ],
        ),
      ),
    );
  }
}