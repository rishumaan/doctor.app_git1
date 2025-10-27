import 'dart:convert';
import 'package:flutter/foundation.dart'; // <-- ADDED THIS IMPORT
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';
import 'package:askmydok/model/doctor_models.dart';
import 'booking_confirmation_page.dart';
import 'doctor_full_profile_page.dart';
import 'package:url_launcher/url_launcher.dart';

// Helper extensions and functions
extension DateOnlyCompare on DateTime {
  bool isSameDate(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }
}

int _parseDynamicInt(dynamic value, {int orElse = 0}) {
  if (value == null) return orElse;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString()) ?? orElse;
}


class DoctorBookingPage extends StatefulWidget {
  final int doctorId;
  const DoctorBookingPage({super.key, required this.doctorId});

  @override
  State<DoctorBookingPage> createState() => _DoctorBookingPageState();
}

class _DoctorBookingPageState extends State<DoctorBookingPage> {
  late final Future<void> _initLoadFuture;
  Doctor? _doctorProfile;
  Map<String, Map<String, int>> _bookedSlots = {};
  double? _bookingFee;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  final List<TimeOfDay> _morningSlots = [];
  final List<TimeOfDay> _noonSlots = [];
  final List<TimeOfDay> _eveningSlots = [];
  final List<TimeOfDay> _nightSlots = [];

  @override
  void initState() {
    super.initState();
    _initLoadFuture = _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final profileUrl = 'https://receptionist.askmydok.com/app_backend/get_doctor_details.php?id=${widget.doctorId}';
      final slotsUrl = 'https://receptionist.askmydok.com/app_backend/get_booked_slots.php?doctorId=${widget.doctorId}';
      final feeUrl = 'https://receptionist.askmydok.com/app_backend/get_booking_fee.php';

      final responses = await Future.wait([
        http.get(Uri.parse(profileUrl)),
        http.get(Uri.parse(slotsUrl)),
        http.get(Uri.parse(feeUrl)),
      ]);

      if (responses[0].statusCode == 200) {
        _doctorProfile = Doctor.fromJson(jsonDecode(responses[0].body));
      } else {
        throw Exception('Failed to load doctor profile.');
      }

      if (responses[1].statusCode == 200) {
        final slotsData = jsonDecode(responses[1].body);
        if (slotsData['status'] == 'success' && slotsData['booked_slots'] is Map<String, dynamic>) {
          final rawSlots = slotsData['booked_slots'] as Map<String, dynamic>;
          final Map<String, Map<String, int>> tempBookedSlots = {};
          rawSlots.forEach((dateKey, timesValue) {
            if (timesValue is Map) {
              final Map<String, int> tempTimesMap = {};
              timesValue.forEach((timeKey, countValue) {
                tempTimesMap[timeKey.toString()] = _parseDynamicInt(countValue);
              });
              tempBookedSlots[dateKey.toString()] = tempTimesMap;
            }
          });
          _bookedSlots = tempBookedSlots;
        }
      }

      if (responses[2].statusCode == 200) {
        final feeData = jsonDecode(responses[2].body);
        if (feeData['status'] == 'success' && feeData['fee'] != null) {
          _bookingFee = double.tryParse(feeData['fee'].toString());
        }
      }
    } catch (e) {
      // --- MODIFIED: The debugPrint call is now guarded ---
      if (kDebugMode) {
        debugPrint("Error loading initial data: $e");
      }
      throw Exception('Failed to load page data.');
    }
  }

  Future<void> _refreshBookedSlots() async {
    try {
      final slotsUrl = 'https://receptionist.askmydok.com/app_backend/get_booked_slots.php?doctorId=${widget.doctorId}';
      final response = await http.get(Uri.parse(slotsUrl));
      if (response.statusCode == 200) {
        final slotsData = jsonDecode(response.body);
        if (slotsData['status'] == 'success' && slotsData['booked_slots'] is Map<String, dynamic>) {
          final rawSlots = slotsData['booked_slots'] as Map<String, dynamic>;
          final Map<String, Map<String, int>> tempBookedSlots = {};
          rawSlots.forEach((dateKey, timesValue) {
            if (timesValue is Map) {
              final Map<String, int> tempTimesMap = {};
              timesValue.forEach((timeKey, countValue) {
                tempTimesMap[timeKey.toString()] = _parseDynamicInt(countValue);
              });
              tempBookedSlots[dateKey.toString()] = tempTimesMap;
            }
          });
          if (mounted) {
            setState(() {
              _bookedSlots = tempBookedSlots;
            });
          }
        }
      }
    } catch (e) {
      // Fail silently
    }
  }

  void _onDateSelected(DateTime date) {
    _generateTimeSlotsForDate(date);
    setState(() {
      _selectedDate = date;
      _selectedTime = null;
    });
  }

  void _generateTimeSlotsForDate(DateTime selectedDate) {
    _morningSlots.clear(); _noonSlots.clear(); _eveningSlots.clear(); _nightSlots.clear();
    if (_doctorProfile == null) return;

    final shifts = _doctorProfile!.availability.where((rule) {
      return (selectedDate.isAfter(rule.startDate) || selectedDate.isSameDate(rule.startDate)) &&
          (selectedDate.isBefore(rule.endDate) || selectedDate.isSameDate(rule.endDate));
    });

    for (final rule in shifts) {
      int startMinutes = rule.startTime.hour * 60 + rule.startTime.minute;
      int endMinutes = rule.endTime.hour * 60 + rule.endTime.minute;
      int currentMinutes = startMinutes;
      while (currentMinutes < endMinutes) {
        final timeSlot = TimeOfDay(hour: currentMinutes ~/ 60, minute: currentMinutes % 60);
        if (timeSlot.hour < 12) _morningSlots.add(timeSlot);
        else if (timeSlot.hour < 16) _noonSlots.add(timeSlot);
        else if (timeSlot.hour < 20) _eveningSlots.add(timeSlot);
        else _nightSlots.add(timeSlot);
        currentMinutes += rule.slotDurationMinutes;
      }
    }
    _morningSlots.sort((a,b) => (a.hour*60+a.minute).compareTo(b.hour*60+b.minute));
    _noonSlots.sort((a,b) => (a.hour*60+a.minute).compareTo(b.hour*60+b.minute));
    _eveningSlots.sort((a,b) => (a.hour*60+a.minute).compareTo(b.hour*60+b.minute));
    _nightSlots.sort((a,b) => (a.hour*60+a.minute).compareTo(b.hour*60+b.minute));
  }

  DoctorAvailability? _getAvailabilityRuleForTime(DateTime date, TimeOfDay time) {
    if (_doctorProfile == null) return null;
    final selectedMinutes = time.hour * 60 + time.minute;
    return _doctorProfile!.availability.firstWhereOrNull((rule) {
      final dateMatches = (date.isAfter(rule.startDate) || date.isSameDate(rule.startDate)) && (date.isBefore(rule.endDate) || date.isSameDate(rule.endDate));
      if (!dateMatches) return false;
      final startMinutes = rule.startTime.hour * 60 + rule.startTime.minute;
      final endMinutes = rule.endTime.hour * 60 + rule.endTime.minute;
      return selectedMinutes >= startMinutes && selectedMinutes < endMinutes;
    });
  }

  void _proceedToBooking() async {
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please select a date and time slot.'),
        backgroundColor: Colors.red,
      ));
      return;
    }

    final bookingSuccess = await Navigator.push<bool>(context, MaterialPageRoute(builder: (context) =>
        BookingConfirmationPage(
          doctor: _doctorProfile!,
          selectedDate: _selectedDate!,
          selectedTime: _selectedTime!,
          bookingFee: _bookingFee ?? 0.0,
        )
    ));

    if (bookingSuccess == true) {
      _refreshBookedSlots();
    }
  }

  // --- UI Build Methods ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Appointment'), backgroundColor: const Color(0xFF193C8D), foregroundColor: Colors.white),
      backgroundColor: Colors.grey[100],
      body: FutureBuilder<void>(
        future: _initLoadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (_doctorProfile == null) return const Center(child: Text("Doctor profile not found."));

          return buildSelectionContent();
        },
      ),
      bottomNavigationBar: (_doctorProfile != null) ? _buildProceedButton() : null,
    );
  }

  Widget buildSelectionContent() {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        _buildDoctorIdCard(), const SizedBox(height: 16),
        _buildClinicDetailsSection(), const SizedBox(height: 24),
        Text('Select Date', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        _buildDateSelector(),
        if (_selectedDate != null) ...[
          const SizedBox(height: 24),
          Text('Select Time Slot', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildTimeSelector(),
        ],
      ],
    );
  }

  Widget _buildProceedButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: ElevatedButton(
        onPressed: _proceedToBooking,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF193C8D), foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: const Text('Proceed to Book', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildTimeSelector() {
    bool hasSlots = _morningSlots.isNotEmpty || _noonSlots.isNotEmpty || _eveningSlots.isNotEmpty || _nightSlots.isNotEmpty;
    if (!hasSlots) {
      return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: Colors.yellow.shade50, borderRadius: BorderRadius.circular(10)),
          child: const Center(child: Text('Doctor is not available on this day.', style: TextStyle(fontWeight: FontWeight.bold))));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_morningSlots.isNotEmpty) _buildSlotCategory('Morning', _morningSlots, Icons.wb_sunny_outlined),
        if (_noonSlots.isNotEmpty) _buildSlotCategory('Afternoon', _noonSlots, Icons.brightness_5_outlined),
        if (_eveningSlots.isNotEmpty) _buildSlotCategory('Evening', _eveningSlots, Icons.nightlight_outlined),
        if (_nightSlots.isNotEmpty) _buildSlotCategory('Night', _nightSlots, Icons.nights_stay_outlined),
      ],
    );
  }

  Widget _buildSlotCategory(String title, List<TimeOfDay> slots, IconData icon) {
    final availableSlots = slots.where((time) {
      final now = DateTime.now();
      if (_selectedDate!.isSameDate(now) && (DateTime(now.year, now.month, now.day, time.hour, time.minute).isBefore(now))) {
        return false;
      }
      final rule = _getAvailabilityRuleForTime(_selectedDate!, time);
      if (rule == null) return false;
      final dateString = DateFormat('yyyy-MM-dd').format(_selectedDate!);
      final timeString = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00';
      final int currentBookings = _bookedSlots[dateString]?[timeString] ?? 0;
      return currentBookings < rule.patientsPerSlot;
    }).toList();
    if (availableSlots.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: Colors.orange.shade700, size: 20),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
        ]),
        const SizedBox(height: 12),
        Wrap(spacing: 8.0, runSpacing: 8.0, children: availableSlots.map((time) {
          final isSelected = _selectedTime == time;
          return ChoiceChip(
            label: Text(time.format(context)),
            selected: isSelected,
            onSelected: (selected) => setState(() => _selectedTime = selected ? time : null),
            backgroundColor: Colors.grey.shade100,
            selectedColor: const Color(0xFF193C8D),
            labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          );
        }).toList()),
      ]),
    );
  }

  // --- All the remaining helper widgets are the same ---
  Widget _buildDoctorIdCard() {
    return GestureDetector(
      onTap: () { if (_doctorProfile != null) Navigator.push(context, MaterialPageRoute(builder: (context) => DoctorFullProfilePage(doctorId: _doctorProfile!.id))); },
      child: Card( elevation: 8, shadowColor: Colors.black.withOpacity(0.3), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), color: const Color(0xFF193C8D),
        child: Padding(padding: const EdgeInsets.all(16.0), child: Column(children: [
          Row(children: [
            CircleAvatar( radius: 40, backgroundColor: Colors.white,
              child: CircleAvatar( radius: 38, backgroundColor: Colors.grey.shade300,
                backgroundImage: _doctorProfile?.profileImageUrl != null ? NetworkImage(_doctorProfile!.profileImageUrl!) : null,
                child: _doctorProfile?.profileImageUrl == null ? Icon(Icons.person_rounded, size: 40, color: Colors.grey.shade600) : null,
              ),
            ), const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Dr. ${_doctorProfile!.name}', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(_doctorProfile!.specialty, style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 16)),
            ])),
          ]),
          const Divider(color: Colors.white24, height: 32),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _buildStatColumn('Experience', "${_doctorProfile?.experience ?? 'N/A'} Yrs"),
            const Column(children: [Text("View Full Profile", style: TextStyle(color: Colors.white70, fontSize: 12)), SizedBox(height: 4), Icon(Icons.touch_app, color: Colors.white, size: 16)]),
          ]),
        ])),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Flexible(
      child: Column(children: [
        Text(label, textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  Widget _buildClinicDetailsSection() {
    final doctor = _doctorProfile!;
    return Card( elevation: 2, shadowColor: Colors.black.withOpacity(0.1), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(padding: const EdgeInsets.all(16.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Clinic & Consultation', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const Divider(height: 24),
        if (doctor.hospitalName != null && doctor.hospitalName!.isNotEmpty) ...[
          _buildDetailRow(icon: Icons.local_hospital_rounded, title: 'Hospital / Clinic', value: doctor.hospitalName!),
          const SizedBox(height: 16),
        ],
        _buildDetailRow( icon: Icons.location_on_rounded, title: 'Location', value: doctor.location ?? 'Not specified',
          onTap: (doctor.location != null && doctor.location!.isNotEmpty) ? () => _launchMapsUrl(doctor.location!) : null,
        ), const SizedBox(height: 16),
        _buildDetailRow(icon: Icons.access_time_filled_rounded, title: 'Availability', value: _formatAvailabilitySummary(doctor.availabilitySummary)),
        const SizedBox(height: 16),
        _buildDetailRow(icon: Icons.money_rounded, title: 'Consultation Fee', value: doctor.fees != null && doctor.fees! > 0 ? '₹${doctor.fees!.toStringAsFixed(0)}' : 'Not Available'),
      ])),
    );
  }

  Widget _buildDetailRow({required IconData icon, required String title, required String value, VoidCallback? onTap}) {
    final bool isTappable = onTap != null && value != 'Not specified';
    Widget content = Padding( padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: isTappable ? Colors.blue.shade700 : const Color(0xFF193C8D), size: 22),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: isTappable ? Colors.blue.shade700 : Colors.black87, fontSize: 16, fontWeight: FontWeight.w600, height: 1.4, decoration: isTappable ? TextDecoration.underline : TextDecoration.none)),
        ])),
      ]),
    );
    return isTappable ? InkWell(onTap: onTap, borderRadius: BorderRadius.circular(8), child: content) : content;
  }

  Widget _buildDateSelector() {
    final today = DateTime.now();
    return SizedBox( height: 80,
      child: ListView.builder( scrollDirection: Axis.horizontal, itemCount: 30,
        itemBuilder: (context, index) {
          final date = today.add(Duration(days: index));
          final bool isSelected = _selectedDate != null && date.isSameDate(_selectedDate!);
          return GestureDetector( onTap: () => _onDateSelected(date),
            child: Container( width: 60, margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF193C8D) : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: isSelected ? const Color(0xFF193C8D) : Colors.grey.shade300),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(DateFormat('EEE').format(date).toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.grey.shade600)),
                const SizedBox(height: 4),
                Text(DateFormat('d').format(date), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.black87)),
              ]),
            ),
          );
        },
      ),
    );
  }

  Future<void> _launchMapsUrl(String location) async {
    if (location.isEmpty) return;
    final String query = Uri.encodeComponent(location);
    final Uri mapUri = Uri.parse("https://www.google.com/maps/search/?api=1&query=$query");
    try {
      if (await canLaunchUrl(mapUri)) await launchUrl(mapUri);
      else throw 'Could not launch $mapUri';
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not open maps for "$location"'), backgroundColor: Colors.red));
    }
  }

  String _formatTime(String time24) {
    if (time24.isEmpty) return '';
    try {
      final timeParts = time24.split(':');
      final hour = int.parse(timeParts[0]); final minute = int.parse(timeParts[1]);
      return DateFormat('h:mm a').format(DateTime(2024, 1, 1, hour, minute));
    } catch (e) { return time24; }
  }

  String _formatAvailabilitySummary(String? summaryJson) {
    if (summaryJson == null || summaryJson.isEmpty) return 'Not specified';
    try {
      final data = jsonDecode(summaryJson);
      final List<dynamic> days = data['days'] ?? [];
      final String startTime = data['startTime'] ?? ''; final String endTime = data['endTime'] ?? '';
      if (days.isEmpty && startTime.isEmpty && endTime.isEmpty) return 'Not specified';
      final String daysString = days.join(', ');
      final String timeString = '${_formatTime(startTime)} - ${_formatTime(endTime)}';
      if (days.isNotEmpty && startTime.isNotEmpty) return '$daysString\n$timeString';
      else return '$daysString $timeString'.trim();
    } catch (e) { return summaryJson; }
  }
}