import 'package:flutter/material.dart';

class AvailabilityRule {
  final DateTime startDate;
  final DateTime endDate;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final int slotDurationMinutes;
  final int patientsPerSlot;

  AvailabilityRule({
    required this.startDate,
    required this.endDate,
    required this.startTime,
    required this.endTime,
    required this.slotDurationMinutes,
    required this.patientsPerSlot,
  });

  factory AvailabilityRule.fromJson(Map<String, dynamic> json) {
    // Helper to parse time strings like "09:00:00"
    TimeOfDay _parseTime(String timeStr) {
      try {
        final parts = timeStr.split(':');
        return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      } catch (e) {
        print("Error parsing time: $timeStr");
        return const TimeOfDay(hour: 0, minute: 0); // Return a default value on error
      }
    }

    return AvailabilityRule(
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      startTime: _parseTime(json['start_time']),
      endTime: _parseTime(json['end_time']),
      slotDurationMinutes: int.parse(json['slot_duration_minutes'].toString()),
      patientsPerSlot: int.parse(json['patients_per_slot'].toString()),
    );
  }
}