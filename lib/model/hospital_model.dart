// lib/model/hospital_model.dart

import 'package:askmydok/model/doctor_model.dart';

// Helper function to safely parse a dynamic value into an integer.
int _parseDynamicInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}


class Hospital {
  final int id;
  final String hospitalName;
  final String city;
  final List<Doctor> doctors;

  Hospital({
    required this.id,
    required this.hospitalName,
    required this.city,
    required this.doctors,
  });

  factory Hospital.fromJson(Map<String, dynamic> json) {
    var doctorsList = <Doctor>[];
    if (json['doctors'] != null && json['doctors'] is List) {
      // This line is correct and will now call the fixed Doctor.fromJson
      doctorsList = (json['doctors'] as List)
          .map((doctorJson) => Doctor.fromJson(doctorJson))
          .toList();
    }

    return Hospital(
      // Use the robust helper here as well for consistency.
      id: _parseDynamicInt(json['id']),
      hospitalName: json['hospital_name'] ?? 'Unknown Hospital',
      city: json['city'] ?? 'Unknown City',
      doctors: doctorsList,
    );
  }
}