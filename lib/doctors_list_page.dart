// lib/doctors_list_page.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:askmydok/model/doctor_model.dart';
import 'package:askmydok/model/hospital_model.dart';
import 'package:askmydok/doctor_details_page.dart';
import 'package:animated_text_kit/animated_text_kit.dart';

class DoctorsListPage extends StatefulWidget {
  final int hospitalId;
  final String hospitalName;
  // START: MODIFIED WIDGET PROPERTIES
  final String hospitalCity; // Added to specify which city's hospital to query
  // END: MODIFIED WIDGET PROPERTIES
  final String? specialtyFilter;

  const DoctorsListPage({
    super.key,
    required this.hospitalId,
    required this.hospitalName,
    // START: MODIFIED CONSTRUCTOR
    required this.hospitalCity, // Made required to ensure it's always passed
    // END: MODIFIED CONSTRUCTOR
    this.specialtyFilter,
  });

  @override
  State<DoctorsListPage> createState() => _DoctorsListPageState();
}

class _DoctorsListPageState extends State<DoctorsListPage> {
  final TextEditingController _searchController = TextEditingController();
  late Future<List<Doctor>> _doctorsFuture;
  List<Doctor> _allDoctors = [];
  List<Doctor> _filteredDoctors = [];

  final Map<String, String> _specialtySynonyms = {
    'heart': 'Cardiology', 'skin': 'Dermatology', 'bone': 'Orthopedics',
    'stomach': 'Gastroenterology', 'kid': 'Pediatrics', 'child': 'Pediatrics',
    'brain': 'Neurology', 'ear': 'ENT', 'nose': 'ENT', 'throat': 'ENT',
    'cancer': 'Oncology', 'eye': 'Ophthalmology', 'sugar': 'Diabetology',
  };

  @override
  void initState() {
    super.initState();
    _doctorsFuture = _fetchDoctorsForHospital();
    _searchController.addListener(_filterResults);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Doctor>> _fetchDoctorsForHospital() async {
    // START: MODIFIED API CALL
    // The URL now includes the city to ensure we get doctors from the correct hospital
    // in the correct location, avoiding name clashes between cities.
    final url = 'https://receptionist.askmydok.com/app_backend/get_hospital_details.php'
        '?id=${widget.hospitalId}'
        '&name=${Uri.encodeComponent(widget.hospitalName)}'
        '&city=${Uri.encodeComponent(widget.hospitalCity)}';
    // END: MODIFIED API CALL

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final hospital = Hospital.fromJson(data);

        List<Doctor> initialList;
        if (widget.specialtyFilter != null && widget.specialtyFilter!.isNotEmpty) {
          initialList = hospital.doctors.where((doctor) {
            return doctor.specialty.toLowerCase() == widget.specialtyFilter!.toLowerCase();
          }).toList();
        } else {
          initialList = hospital.doctors;
        }

        setState(() {
          _allDoctors = initialList;
          _filteredDoctors = initialList;
        });

        return initialList;
      } else {
        throw Exception('Failed to load doctors from server.');
      }
    } catch (e) {
      throw Exception('Failed to connect to the server. Please check your connection.');
    }
  }

  void _filterResults() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredDoctors = _allDoctors;
        return;
      }
      final String? matchingSpecialty = _specialtySynonyms[query];
      final List<Doctor> searchResults = _allDoctors.where((doctor) {
        final nameMatch = doctor.name.toLowerCase().contains(query);
        final specialtyMatch = doctor.specialty.toLowerCase().contains(query);
        final synonymMatch = (matchingSpecialty != null &&
            doctor.specialty.toLowerCase() == matchingSpecialty.toLowerCase());
        return nameMatch || specialtyMatch || synonymMatch;
      }).toList();
      _filteredDoctors = searchResults;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(widget.hospitalName),
        backgroundColor: const Color(0xFF193C8D),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            color: Colors.white,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: '',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30.0),
                        borderSide: BorderSide.none),
                    filled: true,
                    fillColor: Colors.grey[200],
                  ),
                ),
                if (_searchController.text.isEmpty)
                  IgnorePointer(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 48.0),
                      child: AnimatedTextKit(
                        animatedTexts: [
                          _buildAnimatedText("Search by specialty..."),
                          _buildAnimatedText("Search by doctor's name..."),
                        ],
                        isRepeatingAnimation: true,
                        repeatForever: true,
                        pause: const Duration(seconds: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Doctor>>(
              future: _doctorsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.red), textAlign: TextAlign.center,));
                }
                return _buildDoctorsList();
              },
            ),
          ),
        ],
      ),
    );
  }

  TypewriterAnimatedText _buildAnimatedText(String text) {
    return TypewriterAnimatedText(
      text,
      textStyle: TextStyle(
        color: Colors.grey.shade600,
        fontSize: 16.0,
      ),
      speed: const Duration(milliseconds: 100),
      cursor: '|',
    );
  }

  Widget _buildDoctorsList() {
    if (_filteredDoctors.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            _searchController.text.isNotEmpty
                ? "No doctors found matching '${_searchController.text}'."
                : widget.specialtyFilter != null
                ? "No '${widget.specialtyFilter}' doctors are listed for this hospital yet."
                : "There are no doctors listed for this hospital yet.",
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _filteredDoctors.length,
      itemBuilder: (context, index) {
        final doctor = _filteredDoctors[index];
        return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
            child: _buildDoctorTile(doctor));
      },
    );
  }

  Widget _buildDoctorTile(Doctor doc) {
    return ListTile(
      leading: CircleAvatar(
        radius: 30,
        backgroundColor: Colors.grey.shade200,
        backgroundImage: doc.profileImageUrl != null ? NetworkImage(doc.profileImageUrl!) : null,
        child: doc.profileImageUrl == null
            ? Icon(Icons.person, color: Colors.grey.shade500, size: 30)
            : null,
      ),
      title: Text('Dr. ${doc.name}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      subtitle: Text(doc.specialty, style: const TextStyle(color: Colors.black54)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DoctorBookingPage(doctorId: doc.id),
          ),
        );
      },
    );
  }
}