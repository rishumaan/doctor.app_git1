import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:askmydok/hospital_list_page.dart';
import 'package:askmydok/model/specialty_model.dart'; // Import your simplified model

const Color kGradientStartColor = Color(0xFF6A11CB);
const Color kGradientEndColor = Color(0xFF2575FC);
const Color kBackgroundColor = Color(0xFFF4F7FF);
const Color kTextColor = Color(0xFF333333);

class MorePage extends StatefulWidget {
  const MorePage({super.key});

  @override
  State<MorePage> createState() => _MorePageState();
}

class _MorePageState extends State<MorePage> {
  late Future<List<Specialty>> _specialtiesFuture;

  @override
  void initState() {
    super.initState();
    _specialtiesFuture = _fetchSpecialties();
  }

  Future<List<Specialty>> _fetchSpecialties() async {
    final url = Uri.parse("https://receptionist.askmydok.com/app_backend/get_specialty.php"); // Your server URL
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success' && data['data'] is List) {
          final List<dynamic> specialtyData = data['data'];
          return specialtyData.map((json) => Specialty.fromJson(json)).toList();
        } else {
          throw Exception('Failed to parse specialties from server.');
        }
      } else {
        throw Exception('Failed to load specialties from server.');
      }
    } catch (e) {
      throw Exception('Failed to connect to the server. Please check your network connection.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: Text(
          'All Medical Services',
          style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: Colors.white),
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
      body: FutureBuilder<List<Specialty>>(
        future: _specialtiesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text('Error: ${snapshot.error}', textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
              ),
            );
          }
          if (snapshot.hasData) {
            final specialties = snapshot.data!;
            if (specialties.isEmpty) {
              return const Center(child: Text("No medical services are available at the moment."));
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: specialties.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final specialty = specialties[index];
                return _buildServiceTile(
                  // --- MODIFIED: Pass the image URL from the specialty object ---
                  imageUrl: specialty.iconImageUrl,
                  title: specialty.name,
                  subtitle: specialty.description,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HospitalListPage(
                          specialtyFilter: specialty.filterName,
                        ),
                      ),
                    );
                  },
                );
              },
            );
          }
          return const Center(child: Text("Something went wrong."));
        },
      ),
    );
  }

  // --- MODIFIED: This widget now accepts an 'imageUrl' string instead of an 'IconData' ---
  Widget _buildServiceTile({
    required String imageUrl,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        // --- MODIFIED: The leading widget now displays a network image ---
        leading: CircleAvatar(
          backgroundColor: Colors.grey.shade100,
          // Use a fixed size for the icon container
          radius: 24,
          // Use Padding to create a small border effect and control the image size
          child: Padding(
            padding: const EdgeInsets.all(4.0), // Adjust padding to control image size
            child: Image.network(
              imageUrl,
              // This is a robust way to handle image loading.
              // It shows a progress indicator while loading.
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child; // Image is loaded
                return const Center(child: CircularProgressIndicator(strokeWidth: 2));
              },
              // And shows a default icon if the image URL is bad or fails to load.
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.medical_services_rounded,
                  color: kGradientEndColor,
                );
              },
            ),
          ),
        ),
        title: Text(
          title,
          style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: kTextColor),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.lato(color: Colors.grey[600]),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
      ),
    );
  }
}