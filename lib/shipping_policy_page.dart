import 'package:flutter/material.dart';

class ShippingPolicyPage extends StatelessWidget {
  const ShippingPolicyPage({Key? key}) : super(key: key);

  // Define your custom colors (same as other policy pages)
  static const Color amdBlue = Color(0xFF193C8D); // Deep, rich blue
  static const Color amdTeal = Color(0xFF21B6B2); // Vibrant teal
  static const Color amdWhite = Color(0xFFFFFFFF); // White background/text
  static const Color amdDarkGray = Color(0xFF8C8C8C); // Medium to dark gray

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shipping Policy'),
        backgroundColor: amdBlue, // AppBar background color
        foregroundColor: amdWhite, // AppBar text/icon color
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Shipping & Delivery',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: amdBlue, // Heading color
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Thank you for your interest in AMD. This policy outlines our current position on the shipping and delivery of physical goods.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            SizedBox(height: 24),
            Text(
              '1. Current Shipping Status',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Please be aware that at this time, AMD does not offer any shipping or delivery services for physical products. Our platform is currently focused on providing digital services and facilitating in-person appointments.',
              style: TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
            ),
            SizedBox(height: 24),
            Text(
              '2. What This Means for You',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Any services or potential products mentioned or available through our patientapp are intended to be fulfilled digitally or through direct, in-person interaction at designated locations. No physical items will be mailed or delivered to your address.',
              style: TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
            ),
            SizedBox(height: 24),
            Text(
              '3. Future Availability',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'We are constantly working to improve and expand our services. While shipping is not available now, we may introduce it in the future. We encourage you to check this page periodically for any updates to our shipping policy.',
              style: TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
            ),
            SizedBox(height: 24),
            Text(
              '4. Contact Us',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'If you have any questions or require clarification regarding our services or this policy, please do not hesitate to contact us:',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            SizedBox(height: 4),
            Text(
              'Email: support@askmydok.com', // Replace with your actual support email
              style: TextStyle(
                fontSize: 16,
                color: amdBlue,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}