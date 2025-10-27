import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({Key? key}) : super(key: key);

  // Define your custom colors
  static const Color amdBlue = Color(0xFF193C8D);
  static const Color amdTeal = Color(0xFF21B6B2);
  static const Color amdWhite = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: amdBlue,
        foregroundColor: amdWhite,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Privacy Policy for AskMyDok',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: amdBlue),
            ),
            const SizedBox(height: 8),
            // IMPORTANT: Update this date whenever you change the policy.
            const Text(
              'Last Updated: August 21, 2025',
              style: TextStyle(fontSize: 14, color: Colors.black54, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 16),
            const Text(
              'This Privacy Policy describes how AskMyDok ("we," "us," or "our") collects, uses, and discloses your information when you use our mobile application (the "App"). Your privacy is critically important to us, and we are committed to protecting your sensitive data.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 30),

            // --- Section 1: Information We Collect ---
            _PolicySection(
              title: '1. Information We Collect',
              children: [
                const Text('We collect information to provide and improve our services. This includes:', style: TextStyle(fontSize: 16)),
                const SizedBox(height: 16),

                _PolicySubHeading(title: 'a. Personal Data You Provide'),
                _PolicyPoint(text: 'Personally Identifiable Information (PII) you give us when you register, book an appointment, or join the AMD Club, such as your full name, email address, phone number, age, gender, address (city, state, pincode), and profile picture.'),
                const SizedBox(height: 16),

                // --- THIS IS THE MOST CRITICAL NEW SECTION ---
                _PolicySubHeading(title: 'b. Sensitive Health Information'),
                _PolicyPoint(text: 'As a health services patientapp, we collect health-related information that you voluntarily provide to facilitate care, including:'),
                Padding(
                  padding: const EdgeInsets.only(left: 32.0, top: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PolicyPoint(text: 'Health questions, symptoms, and medical concerns you submit through our "Ask a Free Question" feature.'),
                      _PolicyPoint(text: 'Appointment details, including the doctor, specialty, hospital, date, and time of your booking.'),
                      _PolicyPolicyPoint(text: 'Information for your AMD Club profile, such as your blood group and weight.'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                _PolicySubHeading(title: 'c. Usage Data'),
                _PolicyPoint(text: 'We may automatically collect technical information about how you access and use the App, such as your device\'s IP address, device type, operating system, and in-patientapp activity. This helps us to improve patientapp performance and security.'),
              ],
            ),

            _PolicySection(
              title: '2. How We Use Your Information',
              children: [
                _PolicyPoint(text: 'To facilitate and confirm your doctor appointments by sharing necessary details (like your name and age) with the selected doctor and hospital.'),
                _PolicyPoint(text: 'To provide you with answers to your health questions from qualified medical professionals.'),
                _PolicyPoint(text: 'To create and manage your AMD Club membership and display your membership card.'),
                _PolicyPoint(text: 'To communicate with you regarding your appointments, send notifications, and provide customer support.'),
                _PolicyPoint(text: 'To maintain and improve the App, including monitoring for errors and analyzing usage trends.'),
                _PolicyPoint(text: 'To detect and prevent fraud, security breaches, and other harmful activities.'),
              ],
            ),

            _PolicySection(
              title: '3. Data Sharing and Disclosure',
              children: [
                _PolicyPoint(text: 'We do not sell your personal or health information.'),
                _PolicyPoint(text: 'With Healthcare Providers: We share your relevant information with doctors and hospitals you choose to book an appointment with to provide the requested service.'),
                _PolicyPoint(text: 'Legal Requirements: We may disclose your information if required by law, court order, or other governmental or law enforcement authority or regulatory agency.'),
                _PolicyPoint(text: 'To Protect Rights: To protect our rights, property, or safety, or the rights, property, or safety of our users or others.'),
              ],
            ),

            _PolicySection(
              title: '4. Data Security',
              children: [
                _PolicyPoint(text: 'We implement reasonable administrative, technical, and physical security measures to protect your information from unauthorized access, use, or disclosure. All data transmitted between your device and our servers is encrypted using HTTPS protocol. However, no method of transmission over the Internet or electronic storage is 100% secure, and we cannot guarantee its absolute security.'),
              ],
            ),
            _PolicySection(
              title: '5. Data Retention and Deletion',
              children: [
                _PolicyPoint(text: 'We retain your personal and health data for as long as your account is active or as needed to provide you with our services. You can request the deletion of your account and associated data at any time by contacting us at the email address below. We will process your request in accordance with applicable laws.'),
              ],
            ),

            _PolicySection(
              title: '6. Children\'s Privacy',
              children: [
                _PolicyPoint(text: 'Our service is not intended for use by children under the age of 13. We do not knowingly collect personally identifiable information from children under 13. If you become aware that a child has provided us with Personal Data, please contact us.'),
              ],
            ),

            _PolicySection(
              title: '7. Changes to This Privacy Policy',
              children: [
                _PolicyPoint(text: 'We may update our Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page and updating the "Last Updated" date at the top. You are advised to review this Privacy Policy periodically for any changes.'),
              ],
            ),


            // --- Contact Us ---
            const Text('Contact Us', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: amdBlue)),
            const SizedBox(height: 8),
            const Text('If you have any questions about this Privacy Policy, please contact us:', style: TextStyle(fontSize: 16)),
            const Padding(
              padding: EdgeInsets.only(left: 16.0, top: 8.0),
              child: Text('By email: support@askmydok.com', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// --- Helper widgets to make the policy page more readable and maintainable ---

class _PolicySection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _PolicySection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: PrivacyPolicyPage.amdTeal)),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _PolicySubHeading extends StatelessWidget {
  final String title;
  const _PolicySubHeading({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
    );
  }
}

class _PolicyPoint extends StatelessWidget {
  final String text;
  const _PolicyPoint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 5.0, right: 8.0),
            child: Icon(Icons.circle, size: 6, color: Colors.black54),
          ),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.black87))),
        ],
      ),
    );
  }
}

class _PolicyPolicyPoint extends StatelessWidget {
  final String text;
  const _PolicyPolicyPoint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 5.0, right: 8.0),
            child: Icon(Icons.subdirectory_arrow_right, size: 12, color: Colors.black54),
          ),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.black87))),
        ],
      ),
    );
  }
}