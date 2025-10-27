import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:askmydok/model/campaign_model.dart'; // Assuming your model is here

// --- UI Constants ---
const Color kGradientEndColor = Color(0xFF2575FC);
const Color kTextColor = Color(0xFF333333);

// This is the standalone, reusable CampaignCard widget
class CampaignCard extends StatelessWidget {
  final Campaign campaign;
  const CampaignCard({super.key, required this.campaign});

  @override
  Widget build(BuildContext context) {
    // Assuming campaign_model.dart has a DateTime object named eventDateTime
    final String formattedDate = DateFormat.yMMMMd().format(campaign.eventDateTime);
    final String formattedTime = DateFormat.jm().format(campaign.eventDateTime);

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      elevation: 4,
      shadowColor: Colors.blue.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              campaign.campaignName,
              style: GoogleFonts.lato(fontSize: 20, fontWeight: FontWeight.bold, color: kTextColor),
            ),
            const SizedBox(height: 12),
            if (campaign.imageUrl != null && campaign.imageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: Image.network(
                  campaign.imageUrl!,
                  height: 150,
                  width: double.infinity,
                  // --- FIXED: Changed from cover to fill ---
                  // This will stretch the image to fit the container without cropping.
                  fit: BoxFit.fill,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(height: 150, color: Colors.grey[200], child: const Icon(Icons.error, color: Colors.red, size: 40));
                  },
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, color: kGradientEndColor, size: 18),
                const SizedBox(width: 8),
                Text(formattedDate, style: GoogleFonts.lato(fontSize: 15, color: kTextColor)),
                const Spacer(),
                const Icon(Icons.access_time_filled_rounded, color: kGradientEndColor, size: 18),
                const SizedBox(width: 8),
                Text(formattedTime, style: GoogleFonts.lato(fontSize: 15, color: kTextColor)),
              ],
            ),
            const SizedBox(height: 12),
            if (campaign.location != null && campaign.location!.isNotEmpty)
              Row(
                children: [
                  const Icon(Icons.location_on_rounded, color: Colors.red, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      campaign.location!,
                      style: GoogleFonts.lato(fontSize: 15, color: kTextColor),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.monetization_on_rounded, color: Colors.green, size: 18),
                const SizedBox(width: 8),
                Text(
                  campaign.pay <= 0 ? 'Free Entry' : 'Fee: ₹${campaign.pay.toStringAsFixed(0)} per ticket',
                  style: GoogleFonts.lato(fontSize: 15, fontWeight: FontWeight.w600, color: campaign.pay <= 0 ? Colors.green : kTextColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}