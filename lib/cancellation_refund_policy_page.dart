import 'package:flutter/material.dart';

class CancellationRefundPolicyPage extends StatelessWidget {
  const CancellationRefundPolicyPage({Key? key}) : super(key: key);

  // Define your custom colors (consistent with other pages)
  static const Color amdBlue = Color(0xFF193C8D); // Deep, rich blue
  static const Color amdTeal = Color(0xFF21B6B2); // Vibrant teal
  static const Color amdWhite = Color(0xFFFFFFFF); // White background/text
  static const Color amdDarkGray = Color(0xFF8C8C8C); // Medium to dark gray

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cancellation & Refund Policy'),
        backgroundColor: amdBlue, // AppBar background color
        foregroundColor: amdWhite, // AppBar text/icon color
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cancellation & Refund Policy',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: amdBlue, // Heading color
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Thank you for being a part of the AMD community. This policy details our terms regarding cancellations and refunds for our services. By using our patientapp, you agree to these policy.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            SizedBox(height: 24),
            Text(
              '1. General Policy',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'All purchases for digital services, subscriptions, and appointments made through the AMD patientapp are final and non-refundable. We encourage our users to carefully review their selections before making a purchase.',
              style: TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
            ),
            SizedBox(height: 24),
            Text(
              '2. Club Membership Subscriptions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Once a user subscribes to a Club Membership, the subscription fee is charged immediately and is non-refundable. There is no cancellation option that provides a refund, whether partial or full. Your membership will remain active for the duration of the paid period.',
              style: TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
            ),
            SizedBox(height: 24),
            Text(
              '3. Appointment Bookings',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'All appointment bookings are final. Once an appointment is booked and paid for, it cannot be canceled for a refund. Please ensure you are certain of the date and time before confirming your booking. If you are unable to attend, the fee will be forfeited.',
              style: TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
            ),
            SizedBox(height: 24),
            Text(
              '4. Policy Modifications',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'AMD reserves the right to modify this Cancellation & Refund Policy at any time. Any changes will be posted on this page, and your continued use of our services after such changes have been posted constitutes your acceptance of the new policy.',
              style: TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
            ),
            SizedBox(height: 24),
            Text(
              '5. Contact Us',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'If you have any questions about this policy, please contact us for clarification before making any purchase:',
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