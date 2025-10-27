// lib/model/doctor_model.dart

import 'dart:convert';
import 'package:askmydok/model/availability_model.dart'; // Make sure this path is correct

// A robust helper function to safely parse integers from any JSON type.
int _parseDynamicInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

class Education {
  final String degree;
  final String institution;
  final String year;

  Education({required this.degree, required this.institution, required this.year});

  factory Education.fromJson(Map<String, dynamic> json) {
    return Education(
      degree: json['degree'] ?? 'N/A',
      institution: json['college'] ?? 'N/A',
      year: json['year']?.toString() ?? '',
    );
  }
}

class Registration {
  final String number;
  final String council;
  final String year;

  Registration({required this.number, required this.council, required this.year});

  factory Registration.fromJson(Map<String, dynamic> json) {
    return Registration(
      number: json['number'] ?? 'N/A',
      council: json['council'] ?? 'N/A',
      year: json['year']?.toString() ?? '',
    );
  }
}

class Doctor {
  final int id;
  final String name;
  final String specialty;
  final String? hospitalName;
  final String? degree;
  final String? experience;
  final String? about;
  final String? profileImageUrl;
  final String? location;
  final double? fees;
  final List<AvailabilityRule> availability;
  final List<Education> educationList;
  final Registration? registration;
  final List<String> specializations;
  final List<String> achievements;
  final List<String> services;
  final List<String> procedures;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    this.hospitalName,
    this.degree,
    this.experience,
    this.about,
    this.profileImageUrl,
    this.location,
    this.fees,
    required this.availability,
    required this.educationList,
    this.registration,
    required this.specializations,
    required this.achievements,
    required this.services,
    required this.procedures,
  });

  factory Doctor.fromJson(Map<String, dynamic> data) {

    var availabilityList = <AvailabilityRule>[];
    if (data['availability'] is List) {
      availabilityList = (data['availability'] as List)
          .map((item) => AvailabilityRule.fromJson(item))
          .toList();
    }

    List<String> _parseAchievements(dynamic field) {
      if (field is String && field.isNotEmpty) {
        return field.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      }
      return [];
    }

    Registration? _parseRegistration(dynamic jsonField) {
      if (jsonField is List && jsonField.isNotEmpty && jsonField.first is Map<String, dynamic>) {
        return Registration.fromJson(jsonField.first);
      }
      return null;
    }

    return Doctor(
      // ** THIS IS THE CRITICAL FIX **
      // Use the robust helper to safely parse the ID.
      id: _parseDynamicInt(data['id']),

      name: data['full_name'] ?? 'N/A',
      specialty: data['specialty'] ?? 'N/A',
      hospitalName: data['hospital_name'],
      degree: data['degree'],
      experience: data['experience']?.toString(),
      about: data['about'],
      profileImageUrl: data['profile_picture_url'],
      location: data['location'],
      fees: data['fees'] != null ? double.tryParse(data['fees'].toString()) : null,
      availability: availabilityList,
      educationList: (data['education'] as List<dynamic>?)?.map((e) => Education.fromJson(e)).toList() ?? [],
      registration: _parseRegistration(data['registration']),
      specializations: List<String>.from(data['specializations'] ?? []),
      achievements: _parseAchievements(data['achievements']),
      services: List<String>.from(data['service'] ?? []),
      procedures: List<String>.from(data['procedure'] ?? []),
    );
  }
}