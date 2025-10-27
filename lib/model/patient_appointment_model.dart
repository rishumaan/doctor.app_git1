// lib/model/patient_appointment_model.dart

import 'package:flutter/foundation.dart';

class PatientAppointment {
  // Doctor & Appointment Details
  final int appointmentId;
  final DateTime appointmentDateTime;
  final String doctorName;
  final String doctorSpecialty;
  final String? doctorProfileImageUrl;
  final String? hospitalName;
  final String? city; // Doctor's city

  // Patient Details for this specific booking
  final String patientName;
  final int patientAge;
  final String patientPhone;
  final String patientAddress;
  final String patientCity;
  final String patientState;
  final String status;

  PatientAppointment({
    // Doctor & Appointment
    required this.appointmentId,
    required this.appointmentDateTime,
    required this.doctorName,
    required this.doctorSpecialty,
    this.doctorProfileImageUrl,
    this.hospitalName,
    this.city,
    // Patient
    required this.patientName,
    required this.patientAge,
    required this.patientPhone,
    required this.patientAddress,
    required this.patientCity,
    required this.patientState,
    required this.status,
  });

  factory PatientAppointment.fromJson(Map<String, dynamic> json) {
    try {
      return PatientAppointment(
        // Parsing Doctor & Appointment Info
        appointmentId: int.parse(json['appointment_id'].toString()),
        appointmentDateTime: DateTime.parse('${json['appointment_date']} ${json['appointment_time']}'),
        doctorName: json['doctor_name'],
        doctorSpecialty: json['doctor_specialty'],
        doctorProfileImageUrl: json['profile_picture_url'],
        hospitalName: json['hospital_name'],
        city: json['city'], // This is the doctor's city from the doctor_profiles table

        // --- ADDED: Parsing for new patient fields ---
        patientName: json['patient_name'],
        patientAge: int.parse(json['patient_age'].toString()),
        patientPhone: json['patient_phone'],
        patientAddress: json['patient_address'],
        patientCity: json['patient_city'],
        patientState: json['patient_state'],
        status: json['status'],
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error parsing PatientAppointment: $e');
        print('Problematic JSON: $json');
      }
      rethrow;
    }
  }
}