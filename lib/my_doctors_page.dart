// pages/my_doctors_page.dart
import 'package:flutter/material.dart';
import '../model/d_model.dart'; // Make sure this path is correct
import '../services/api_services.dart'; // Make sure this path is correct
import '../widgets/doctor_card.dart'; // Make sure this path is correct

class MyDoctorsPage extends StatefulWidget {
  final int patientId; // The ID of the logged-in patient

  const MyDoctorsPage({Key? key, required this.patientId}) : super(key: key);

  @override
  _MyDoctorsPageState createState() => _MyDoctorsPageState();
}

class _MyDoctorsPageState extends State<MyDoctorsPage> {
  late Future<List<Doctor>> _myDoctorsFuture;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    // Fetch the doctors when the widget is first created
    _myDoctorsFuture = _apiService.getMyDoctors(widget.patientId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // The title widget
        title: const Text(
          'My Doctors',
          // THIS IS THE CHANGE: Add a style to set the text color to white
          style: TextStyle(color: Colors.white),
        ),
        // The AppBar background color
        backgroundColor: Color(0xFF193C8D),
        // This makes the back button icon white
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<List<Doctor>>(
        future: _myDoctorsFuture,
        builder: (context, snapshot) {
          // 1. While data is loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // 2. If an error occurred
          else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          // 3. If data is loaded successfully
          else if (snapshot.hasData) {
            final doctors = snapshot.data!;
            // If the list of doctors is empty
            if (doctors.isEmpty) {
              return const Center(
                child: Text(
                  'You have not booked any appointments yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              );
            }
            // Display the list of doctors
            return ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: doctors.length,
              itemBuilder: (context, index) {
                return DoctorCard(doctor: doctors[index]);
              },
            );
          }
          // 4. Default case (should not happen in this setup)
          return const Center(child: Text('No data found.'));
        },
      ),
    );
  }
}