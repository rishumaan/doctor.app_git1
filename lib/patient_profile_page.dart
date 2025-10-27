import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:askmydok/widgets/app_bottom_nav_bar.dart';
import 'package:askmydok/patientprofileform_page.dart'; // Corrected filename

// UI Constants for styling
const kGradientStartColor = Color(0xFF173D9E);
const kGradientEndColor = Color(0xFF1146CB);
const kDefaultPadding = 16.0;

class PatientProfilePage extends StatefulWidget {
  const PatientProfilePage({super.key});

  @override
  State<PatientProfilePage> createState() => _PatientProfilePageState();
}

class _PatientProfilePageState extends State<PatientProfilePage> {
  late Future<Map<String, dynamic>> _profileDataFuture;

  final String _fetchUrl = "https://receptionist.askmydok.com/app_backend/get_patient_profile.php";

  @override
  void initState() {
    super.initState();
    _profileDataFuture = _fetchProfileData();
  }

  Future<Map<String, dynamic>> _fetchProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');
    if (userId == null) {
      throw Exception('You are not logged in. Please log in and try again.');
    }

    try {
      final response = await http.post(
        Uri.parse(_fetchUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': userId}),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded['status'] == 'success' && decoded['data'] != null) {
          final profileData = decoded['data'] as Map<String, dynamic>;

          // --- **START OF THE CORRECTION** ---
          // Save the fetched data to SharedPreferences so the HomeDrawer can use it.
          await prefs.setString('userName', profileData['name'] ?? 'Guest User');
          await prefs.setString('userEmail', profileData['email'] ?? 'No email provided');

          // Use the key 'userProfileImagePath' that we defined for the drawer.
          // The drawer is smart enough to handle a URL.
          if (profileData['profile_image_url'] != null && (profileData['profile_image_url'] as String).isNotEmpty) {
            await prefs.setString('userProfileImagePath', profileData['profile_image_url']);
          } else {
            // If the user has no image on the server, remove the old one from cache.
            await prefs.remove('userProfileImagePath');
          }
          // --- **END OF THE CORRECTION** ---

          return profileData; // Return the data to the FutureBuilder
        } else if (decoded['status'] == 'success' && decoded['data'] == null) {
          throw Exception('Profile not created yet. Please tap the edit button to create your profile.');
        } else {
          throw Exception(decoded['message'] ?? 'An unknown error occurred.');
        }
      } else {
        throw Exception('Failed to connect to the server. Please try again later.');
      }
    } catch (e) {
      if (e is Exception) {
        throw Exception(e.toString().replaceFirst("Exception: ", ""));
      }
      throw Exception('A network error occurred. Please check your connection.');
    }
  }

  // Refreshes the profile data when returning from the edit page
  void _navigateToEditPage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const PatientProfileFormPage(isEditing: true),
      ),
    ).then((didSaveChanges) {
      // If the edit page signals that changes were made, refresh the data.
      if (didSaveChanges == true) {
        setState(() {
          _profileDataFuture = _fetchProfileData();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      bottomNavigationBar: const AppBottomNavigationBar(currentIndex: 2),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _profileDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: kGradientEndColor));
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 50),
                    const SizedBox(height: 16),
                    Text(
                      'Error',
                      style: GoogleFonts.lato(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.lato(fontSize: 16, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No profile data available.'));
          }

          final profileData = snapshot.data!;

          return CustomScrollView(
            slivers: [
              _buildSliverAppBar(profileData),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(kDefaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader('Personal Information'),
                      _buildInfoTile('Name', profileData['name'] ?? 'N/A', Icons.person_outline),
                      _buildInfoTile('Email', profileData['email'] ?? 'N/A', Icons.email_outlined),
                      _buildInfoTile('Age', profileData['age']?.toString() ?? 'N/A', Icons.cake_outlined),
                      _buildInfoTile('Gender', profileData['gender'] ?? 'N/A', Icons.person_pin_outlined),
                      _buildInfoTile('Phone', profileData['phone'] ?? 'N/A', Icons.phone_outlined),
                      _buildInfoTile('City', profileData['city'] ?? 'N/A', Icons.location_city_outlined),
                      _buildInfoTile('State', profileData['state'] ?? 'N/A', Icons.map_outlined),
                      const SizedBox(height: kDefaultPadding),
                      _buildSectionHeader('Medical Information'),
                      _buildInfoTile('Blood Group', profileData['blood_group'] ?? 'N/A', Icons.bloodtype_outlined),
                      _buildInfoTile('Weight', (profileData['weight'] != null ? '${profileData['weight']} kg' : 'N/A'), Icons.monitor_weight_outlined),
                      _buildInfoTile('Height', (profileData['height'] != null ? '${profileData['height']} cm' : 'N/A'), Icons.height_outlined),
                      const SizedBox(height: kDefaultPadding),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  SliverAppBar _buildSliverAppBar(Map<String, dynamic> profileData) {
    final imageUrl = profileData['profile_image_url'];
    final bool hasImage = imageUrl != null && imageUrl.isNotEmpty;

    return SliverAppBar(
      expandedHeight: 220.0,
      pinned: true,
      floating: false,
      snap: false,
      backgroundColor: kGradientEndColor,
      foregroundColor: Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: Text(
            profileData['name'] ?? 'User Profile',
            style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [kGradientStartColor, kGradientEndColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 50.0),
              child: CircleAvatar(
                radius: 52,
                backgroundColor: Colors.white.withOpacity(0.9),
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey[200],
                  backgroundImage: hasImage ? NetworkImage(imageUrl) : null,
                  child: !hasImage ? const Icon(Icons.person, size: 60, color: kGradientEndColor) : null,
                ),
              ),
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit_outlined, color: Colors.white),
          tooltip: 'Edit Profile',
          onPressed: _navigateToEditPage,
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 16.0),
      child: Text(
        title,
        style: GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.w900, color: kGradientStartColor.withOpacity(0.8), letterSpacing: 0.8),
      ),
    );
  }

  Widget _buildInfoTile(String label, String value, IconData icon) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Icon(icon, color: kGradientEndColor),
        title: Text(label, style: GoogleFonts.lato(color: Colors.black54)),
        subtitle: Text(
            value.isNotEmpty ? value : 'Not Set',
            style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
    );
  }
}