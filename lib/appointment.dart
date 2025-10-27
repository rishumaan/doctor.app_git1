import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:askmydok/widgets/app_bottom_nav_bar.dart';
import 'package:askmydok/model/patient_appointment_model.dart';
import 'package:askmydok/services/auth_service.dart';

class AppointmentsPage extends StatefulWidget {
  const AppointmentsPage({super.key});

  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage> {
  // State variables for managing UI
  bool _isLoading = true;
  String? _error;

  // Lists to hold appointment data
  List<PatientAppointment> _upcomingAppointments = [];
  List<PatientAppointment> _pastAppointments = [];

  // State to track which card is expanded (null means none are expanded)
  int? _expandedCardId;

  // API endpoint
  final String _apiUrl = "https://receptionist.askmydok.com/app_backend/get_patient_appointments.php";

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }

  /// Fetches appointment data from the backend API.
  Future<void> _fetchAppointments() async {
    // Ensure the user is logged in before making a request
    if (!AuthService.instance.isLoggedIn) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = "You must be logged in to view your appointments.";
        });
      }
      return;
    }

    // Get the current user's ID
    final patientId = AuthService.instance.currentUser?.id;
    if (patientId == null) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = "Could not identify the current user. Please log in again.";
        });
      }
      return;
    }

    try {
      final response = await http.get(Uri.parse('$_apiUrl?patient_id=$patientId'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Check for success status from the API and ensure the widget is still mounted
        if (mounted && data['status'] == 'success') {
          setState(() {
            // Parse the JSON data into lists of PatientAppointment objects
            _upcomingAppointments = (data['upcoming'] as List)
                .map((json) => PatientAppointment.fromJson(json))
                .toList();
            _pastAppointments = (data['past'] as List)
                .map((json) => PatientAppointment.fromJson(json))
                .toList();
            _isLoading = false;
          });
        } else {
          // Throw an exception with the error message from the server
          throw Exception(data['message'] ?? 'Failed to process appointment data.');
        }
      } else {
        throw Exception('Failed to load appointments. Server responded with status code: ${response.statusCode}');
      }
    } catch (e) {
      // Catch any errors from the try block and update the UI
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString().replaceFirst("Exception: ", "");
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: const Text("My Appointments"),
          backgroundColor: const Color(0xFF193C8D),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: "Upcoming"),
              Tab(text: "Past"),
            ],
          ),
        ),
        body: _buildBody(),
        bottomNavigationBar: const AppBottomNavigationBar(currentIndex: 1),
      ),
    );
  }

  /// Builds the main body of the screen based on the current state.
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Text(
            _error!,
            style: const TextStyle(color: Colors.red, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return TabBarView(
      children: [
        _buildAppointmentList(_upcomingAppointments, isPast: false),
        _buildAppointmentList(_pastAppointments, isPast: true),
      ],
    );
  }

  /// Builds a list of appointment cards.
  Widget _buildAppointmentList(List<PatientAppointment> appointments, {required bool isPast}) {
    if (appointments.isEmpty) {
      return Center(
        child: Text(
          isPast ? "You have no past appointments." : "You have no upcoming appointments.",
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }
    // Use ListView.separated for better spacing and performance
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: appointments.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) => _buildAppointmentCard(appointments[index]),
    );
  }

  /// Builds an interactive and expandable card for a single appointment.
  Widget _buildAppointmentCard(PatientAppointment app) {
    // Combine hospital and city for a clean location string.
    final locationParts = <String>[];
    if (app.hospitalName != null && app.hospitalName!.isNotEmpty) {
      locationParts.add(app.hospitalName!);
    }
    if (app.city != null && app.city!.isNotEmpty) {
      locationParts.add(app.city!);
    }
    final String displayLocation = locationParts.join(', ');

    // Check if the current card should be expanded by comparing its ID.
    final bool isExpanded = _expandedCardId == app.appointmentId;

    return Card(
      margin: EdgeInsets.zero, // ListView.separated provides spacing
      elevation: isExpanded ? 5 : 2,
      shadowColor: Colors.black.withOpacity(0.15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell( // Use InkWell to make the card tappable
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          setState(() {
            // Toggle the expanded state:
            // If the tapped card is already expanded, collapse it (set id to null).
            // Otherwise, expand the tapped card by setting its id.
            _expandedCardId = isExpanded ? null : app.appointmentId;
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Top Section: Doctor Info ---
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: const Color(0xFF193C8D).withOpacity(0.1),
                    backgroundImage: (app.doctorProfileImageUrl != null && app.doctorProfileImageUrl!.isNotEmpty)
                        ? NetworkImage(app.doctorProfileImageUrl!)
                        : null,
                    child: (app.doctorProfileImageUrl == null || app.doctorProfileImageUrl!.isEmpty)
                        ? const Icon(Icons.person_outline, size: 30, color: Color(0xFF193C8D))
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Dr. ${app.doctorName}",
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF193C8D)),
                        ),
                        const SizedBox(height: 4),
                        Text(app.doctorSpecialty, style: const TextStyle(fontSize: 15, color: Colors.black87)),
                        if (displayLocation.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            displayLocation,
                            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                          ),
                        ]
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              // --- Middle Section: Date and Time ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _infoChip(Icons.calendar_today_outlined, DateFormat.yMMMd().format(app.appointmentDateTime)),
                  _infoChip(Icons.access_time_outlined, DateFormat.jm().format(app.appointmentDateTime)),
                ],
              ),
              // --- Animated Dropdown Section for Patient Details ---
              // This widget animates its size when its child's size changes.
              AnimatedSize(
                duration: const Duration(milliseconds: 350),
                curve: Curves.fastOutSlowIn,
                child: isExpanded ? _buildPatientDetails(app) : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the expanded section containing the patient's booking details.
  Widget _buildPatientDetails(PatientAppointment app) {
    final fullAddress = "${app.patientAddress}, ${app.patientCity}, ${app.patientState}";
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          const SizedBox(height: 8),
          const Text(
            "Booking Details",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 12),
          _detailRow(Icons.person_search_outlined, "Patient Name", app.patientName),
          _detailRow(Icons.cake_outlined, "Age", "${app.patientAge} years"),
          _detailRow(Icons.phone_outlined, "Contact", app.patientPhone),
          _detailRow(Icons.location_on_outlined, "Address", fullAddress, isAddress: true),
          _detailRow(Icons.check_circle_outline, "Status", app.status),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  /// A helper widget to create a consistent row for displaying a detail.
  Widget _detailRow(IconData icon, String label, String value, {bool isAddress = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        crossAxisAlignment: isAddress ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFF193C8D), size: 18),
          const SizedBox(width: 12),
          Text("$label: ", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.grey[800])),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14, color: Colors.black87), softWrap: true)),
        ],
      ),
    );
  }

  /// A small chip-like widget to display info with an icon.
  Widget _infoChip(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF193C8D), size: 16),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.black87, fontSize: 14)),
      ],
    );
  }
}