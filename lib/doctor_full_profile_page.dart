// --- THIS IS THE FIX: Import Dart's built-in JSON converter library ---
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:askmydok/model/doctor_model.dart'; // Make sure this path is correct
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:askmydok/doctor_details_page.dart'; // Make sure this path is correct

class DoctorFullProfilePage extends StatefulWidget {
  final int doctorId;
  const DoctorFullProfilePage({super.key, required this.doctorId});

  @override
  State<DoctorFullProfilePage> createState() => _DoctorFullProfilePageState();
}

class _DoctorFullProfilePageState extends State<DoctorFullProfilePage> {
  Doctor? _doctor;
  bool _isLoading = true;
  String? _error;

  static const Color primaryBlue = Color(0xFF193C8D);

  @override
  void initState() {
    super.initState();
    _fetchDoctorProfile();
  }

  Future<void> _fetchDoctorProfile() async {
    setState(() { _isLoading = true; _error = null; });
    final url = Uri.parse('https://receptionist.askmydok.com/app_backend/get_doctor_details.php?id=${widget.doctorId}');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        // This line requires 'dart:convert'
        final data = json.decode(response.body);
        if (data is Map && data.containsKey('status') && data['status'] == 'error') {
          throw Exception(data['message'] ?? 'Doctor not found.');
        }
        if (!mounted) return;
        setState(() {
          _doctor = Doctor.fromJson(data);
          _isLoading = false;
        });
      } else {
        throw Exception('Server error (Status code: ${response.statusCode})');
      }
    } catch (e) {
      if (!mounted) return;
      // --- MODIFIED: The print statement has been removed ---
      setState(() {
        _error = "Failed to load profile. Please try again.";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: primaryBlue));
    }
    if (_error != null || _doctor == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Text(_error ?? 'Could not load doctor profile.', textAlign: TextAlign.center, style: const TextStyle(color: Colors.red, fontSize: 16)),
        ),
      );
    }
    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            _buildSliverAppBar(_doctor!),
            _buildSliverContent(_doctor!),
          ],
        ),
        _buildFloatingBookingButton(),
      ],
    );
  }

  Widget _buildSliverAppBar(Doctor doctor) {
    return SliverAppBar(
      expandedHeight: 240.0,
      floating: false,
      pinned: true,
      stretch: true,
      backgroundColor: primaryBlue,
      iconTheme: const IconThemeData(color: Colors.white),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [primaryBlue.withOpacity(0.8), primaryBlue],
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 47,
                      backgroundColor: Colors.grey.shade200,
                      backgroundImage: doctor.profileImageUrl != null && doctor.profileImageUrl!.isNotEmpty ? NetworkImage(doctor.profileImageUrl!) : null,
                      child: doctor.profileImageUrl == null || doctor.profileImageUrl!.isEmpty ? Icon(Icons.person, size: 50, color: Colors.grey.shade600) : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Dr. ${doctor.name}",
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctor.specialty,
                    style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverContent(Doctor doctor) {
    return SliverList(
      delegate: SliverChildListDelegate(
        [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (doctor.about != null && doctor.about!.isNotEmpty)
                  _buildSection("About", [
                    Text(doctor.about!, style: const TextStyle(color: Colors.black87, fontSize: 15, height: 1.6)),
                  ]),

                _buildSection("Expertise", [
                  if (doctor.specializations.isNotEmpty)
                    _buildTitledChipList("Specializations", doctor.specializations, Colors.blue),
                  if (doctor.services.isNotEmpty)
                    _buildTitledChipList("Services Offered", doctor.services, Colors.green),
                  if (doctor.procedures.isNotEmpty)
                    _buildTitledChipList("Procedures Performed", doctor.procedures, Colors.purple),
                ]),

                if (doctor.educationList.isNotEmpty || (doctor.registration != null && doctor.registration!.council.isNotEmpty))
                  _buildSection("Qualifications", [
                    if (doctor.educationList.isNotEmpty) ...[
                      const Text("Education", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                      const SizedBox(height: 8),
                      ...doctor.educationList.map((edu) => _buildEducationTile(edu)),
                      const SizedBox(height: 16),
                    ],
                    if (doctor.registration != null && doctor.registration!.council.isNotEmpty) ...[
                      const Text("Registration", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                      const SizedBox(height: 8),
                      _buildDetailRow(icon: Icons.verified_user_outlined, title: 'Medical Council', value: doctor.registration!.council),
                      _buildDetailRow(icon: Icons.numbers_rounded, title: 'Registration Number', value: doctor.registration!.number),
                      _buildDetailRow(icon: Icons.calendar_today_outlined, title: 'Registration Year', value: doctor.registration!.year),
                    ],
                  ]),

                if (doctor.achievements.isNotEmpty)
                  _buildSection("Achievements & Recognitions",
                    doctor.achievements.map((ach) => _buildAchievementTile(ach)).toList(),
                  ),

                const SizedBox(height: 100),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 4),
          Divider(color: primaryBlue.withOpacity(0.3), thickness: 1),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTitledChipList(String title, List<String> items, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8.0,
            runSpacing: 6.0,
            children: items.map((item) => Chip(
              label: Text(item),
              backgroundColor: color.withOpacity(0.1),
              side: BorderSide(color: color.withOpacity(0.2)),
              labelStyle: TextStyle(color: Colors.grey.shade900, fontWeight: FontWeight.w500),
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEducationTile(Education edu) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.school_outlined, color: primaryBlue, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(edu.degree, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(edu.institution, style: TextStyle(fontSize: 14, color: Colors.grey.shade700)),
                if (edu.year.isNotEmpty) Text('Year: ${edu.year}', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildAchievementTile(String achievement) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.emoji_events_outlined, color: Colors.amber.shade700, size: 22),
          const SizedBox(width: 16),
          Expanded(child: Text(achievement, style: const TextStyle(fontSize: 15, height: 1.5))),
        ],
      ),
    );
  }

  Widget _buildDetailRow({required IconData icon, required String title, required String value}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, color: primaryBlue, size: 20),
          const SizedBox(width: 16),
          Text("$title: ", style: TextStyle(fontSize: 14, color: Colors.grey.shade700)),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87))),
        ],
      ),
    );
  }

  Widget _buildFloatingBookingButton() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.white, Colors.white.withOpacity(0.0)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryBlue,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 5,
            ),
            onPressed: () {
              if (_doctor != null) {
                Navigator.push(context, MaterialPageRoute(builder: (context) => DoctorBookingPage(doctorId: _doctor!.id)));
              }
            },
            child: const Text('Book Appointment', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
}