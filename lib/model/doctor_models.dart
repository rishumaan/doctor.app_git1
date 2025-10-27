// lib/model/doctor_models.dart

import 'dart:convert';
import 'package:flutter/material.dart';

// Helper function to safely parse a dynamic value
int _parseDynamicInt(dynamic value, {int orElse = 0}) {
  if (value == null) return orElse;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString()) ?? orElse;
}

class Doctor {
  final int id;
  final String name;
  final String specialty;
  final String? degree;
  final int? experience;
  final int? fees;
  final String? profileImageUrl;
  final String? hospitalName;
  final String? location;
  final String? availabilitySummary;
  final List<String> specializations;
  final List<String> service;
  final List<String> procedure;
  final String? achievements;
  final List<Map<String, String>> education;
  final List<Map<String, String>> registration;
  final List<DoctorAvailability> availability;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    this.degree,
    this.experience,
    this.fees,
    this.profileImageUrl,
    this.hospitalName,
    this.location,
    this.availabilitySummary,
    required this.specializations,
    required this.service,
    required this.procedure,
    this.achievements,
    required this.education,
    required this.registration,
    required this.availability,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {

    // This helper logic is fine
    List<String> _jsonDecodeToList(dynamic jsonField) {
      if (jsonField == null) return [];
      if (jsonField is List) return List<String>.from(jsonField.map((e) => e.toString()));
      if (jsonField is String && jsonField.isNotEmpty) {
        try { return List<String>.from(jsonDecode(jsonField)); } catch (e) { return []; }
      }
      return [];
    }

    // This helper logic is fine
    List<Map<String, String>> _jsonDecodeToMapList(dynamic jsonField) {
      if (jsonField == null) return [];
      if (jsonField is List) {
        return List<Map<String, String>>.from(jsonField.map((item) => Map<String, String>.from(item)));
      }
      if (jsonField is String && jsonField.isNotEmpty) {
        try {
          final List<dynamic> decodedList = jsonDecode(jsonField);
          return List<Map<String, String>>.from(decodedList.map((item) => Map<String, String>.from(item)));
        } catch (e) { return []; }
      }
      return [];
    }

    // This helper logic is fine
    var availabilityList = <DoctorAvailability>[];
    if (json['availability'] != null && json['availability'] is List) {
      availabilityList = (json['availability'] as List).map((record) {
        try {
          return DoctorAvailability.fromJson(record);
        } catch (e) {
          debugPrint("Skipping invalid availability record: $record, Error: $e");
          return null;
        }
      }).whereType<DoctorAvailability>().toList();
    }

    return Doctor(
      id: _parseDynamicInt(json['id']),
      name: json['full_name'] ?? 'N/A',
      specialty: json['specialty'] ?? 'N/A',
      degree: json['degree'],
      experience: _parseDynamicInt(json['experience']),
      fees: _parseDynamicInt(json['fees']),

      // --- THE ONLY FIX NEEDED ---
      // Your PHP already provides the full URL. Just use it directly.
      // Do NOT add a `baseUrl` here.
      profileImageUrl: json['profile_picture_url'],

      hospitalName: json['hospital_name'],
      location: json['location'],
      availabilitySummary: json['availability_summary'],
      specializations: _jsonDecodeToList(json['specializations']),
      service: _jsonDecodeToList(json['service']),
      procedure: _jsonDecodeToList(json['procedure']),
      achievements: json['achievements'],
      education: _jsonDecodeToMapList(json['education']),
      registration: _jsonDecodeToMapList(json['registration']),
      availability: availabilityList,
    );
  }
}

class DoctorAvailability {
  final DateTime startDate;
  final DateTime endDate;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final int slotDurationMinutes;
  final int patientsPerSlot;

  DoctorAvailability({
    required this.startDate,
    required this.endDate,
    required this.startTime,
    required this.endTime,
    required this.slotDurationMinutes,
    required this.patientsPerSlot,
  });

  factory DoctorAvailability.fromJson(Map<String, dynamic> json) {
    TimeOfDay _parseTime(String timeStr) {
      final parts = timeStr.split(':');
      return TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    }

    return DoctorAvailability(
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      startTime: _parseTime(json['start_time']),
      endTime: _parseTime(json['end_time']),
      slotDurationMinutes: _parseDynamicInt(json['slot_duration_minutes'], orElse: 30),
      patientsPerSlot: _parseDynamicInt(json['patients_per_slot'], orElse: 1),
    );
  }
}