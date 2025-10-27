import 'package:flutter/material.dart';
import '../model/d_model.dart';
import '../doctor_full_profile_page.dart'; // Make sure you have this page for navigation

class DoctorCard extends StatelessWidget {
  final Doctor doctor;

  const DoctorCard({Key? key, required this.doctor}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const String fallbackImageUrl = 'https://i.imgur.com/8Q9g0m5.png';

    // --- NEW LOGIC: Combine hospital and city into a single string ---
    final locationParts = <String>[];
    if (doctor.hospitalName != null && doctor.hospitalName!.isNotEmpty) {
      locationParts.add(doctor.hospitalName!);
    }
    if (doctor.city != null && doctor.city!.isNotEmpty) {
      locationParts.add(doctor.city!);
    }
    // This creates a string like "Hospital Name, City" or just "City" or ""
    final String displayLocation = locationParts.join(', ');
    // --- END OF NEW LOGIC ---

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell( // Wrap with InkWell to make it tappable
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          // Navigate to the doctor's profile on tap
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DoctorFullProfilePage(doctorId: doctor.userId),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              // Profile Image
              CircleAvatar(
                radius: 35,
                backgroundColor: Colors.grey[200],
                backgroundImage: (doctor.profilePictureUrl != null &&
                    doctor.profilePictureUrl!.isNotEmpty)
                    ? NetworkImage(doctor.profilePictureUrl!)
                    : const NetworkImage(fallbackImageUrl) as ImageProvider,
              ),
              const SizedBox(width: 16),
              // Doctor Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dr. ${doctor.fullName}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      doctor.specialty,
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // --- MODIFIED: Display the new combined location string ---
                    if (displayLocation.isNotEmpty)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Using a more generic location icon
                          Icon(Icons.location_on_outlined, color: Colors.red[400], size: 16),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              displayLocation, // Use the new combined string here
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}