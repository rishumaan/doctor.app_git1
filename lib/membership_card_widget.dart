import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MembershipCard extends StatelessWidget {
  final int membershipId;
  final int? age;
  final String? gender;
  final String? state;
  final String? bloodGroup;
  final String name;
  final String? email;
  final String? phone;
  final String? city;
  final DateTime? expiryDate;
  final String? profileImageUrl;

  const MembershipCard({
    super.key,
    required this.membershipId,
    this.age,
    this.gender,
    this.state,
    this.bloodGroup,
    required this.name,
    this.email,
    this.phone,
    this.city,
    this.expiryDate,
    this.profileImageUrl,
  });

  // Helper widget for the info tiles in the grid
  Widget _buildInfoTile({required String label, required String value, required Color labelColor, required Color valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: labelColor,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // --- Minimalist Light Color Palette ---
    const Color cardBackgroundColor = Color(0xFFF5F5F5); // Soothing off-white
    const Color primaryTextColor = Color(0xFF193C8D);    // Your brand's primary blue
    final Color secondaryTextColor = Colors.grey.shade600;

    final String displayDate = expiryDate != null ? DateFormat('dd MMM yyyy').format(expiryDate!) : 'N/A';
    final String displayId = membershipId.toString().padLeft(4, '0');

    return Card(
      elevation: 8,
      shadowColor: Colors.grey.withOpacity(0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Container(
        height: 300,
        color: cardBackgroundColor,
        child: Stack(
          children: [
            Positioned(
              right: -90,
              bottom: -90,
              child: Icon(Icons.shield_outlined, size: 220, color: primaryTextColor.withOpacity(0.05)),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // IMPORTANT: This design works best with your COLORED logo.
                      Image.asset(
                        'assets/unnamed.png', // Make sure you have a colored logo at this path
                        height: 40,
                        errorBuilder: (c, e, s) => Text(
                          "AMD CLUB",
                          style: TextStyle(color: primaryTextColor, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text("MEMBERSHIP ID", style: TextStyle(color: secondaryTextColor, fontSize: 10)),
                          Text(displayId, style: TextStyle(color: primaryTextColor, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                        ],
                      )
                    ],
                  ),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: primaryTextColor,
                        child: CircleAvatar(
                          radius: 28,
                          backgroundImage: profileImageUrl != null && profileImageUrl!.isNotEmpty ? NetworkImage(profileImageUrl!) : null,
                          backgroundColor: Colors.white,
                          child: profileImageUrl == null || profileImageUrl!.isEmpty ? const Icon(Icons.person, size: 30, color: primaryTextColor) : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: primaryTextColor, fontSize: 20, fontWeight: FontWeight.bold)),
                            if (email != null) Text(email!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: secondaryTextColor, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 2.5,
                    children: [
                      _buildInfoTile(label: 'Age', value: age?.toString() ?? 'N/A', labelColor: secondaryTextColor, valueColor: primaryTextColor),
                      _buildInfoTile(label: 'Gender', value: gender ?? 'N/A', labelColor: secondaryTextColor, valueColor: primaryTextColor),
                      _buildInfoTile(label: 'Blood Grp', value: bloodGroup ?? 'N/A', labelColor: secondaryTextColor, valueColor: primaryTextColor),
                      _buildInfoTile(label: 'City', value: city ?? 'N/A', labelColor: secondaryTextColor, valueColor: primaryTextColor),
                      _buildInfoTile(label: 'State', value: state ?? 'N/A', labelColor: secondaryTextColor, valueColor: primaryTextColor),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(Icons.event_available_outlined, color: secondaryTextColor, size: 16),
                      const SizedBox(width: 8),
                      Text("Valid Upto: $displayDate", style: TextStyle(color: primaryTextColor, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}