import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

// --- UI Constants ---
const kGradientStartColor = Color(0xFF173D9E);
const kBackgroundColor = Color(0xFFF4F7FF);
const kTextColor = Color(0xFF333333);

// Model class for a Notification
class NotificationModel {
  final int id;
  final String title;
  final String message;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: int.parse(json['id']),
      title: json['title'],
      message: json['message'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class NotificationsPage extends StatefulWidget {
  final int patientId;

  const NotificationsPage({Key? key, required this.patientId}) : super(key: key);

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late Future<List<NotificationModel>> _notificationsFuture;

  @override
  void initState() {
    super.initState();
    _notificationsFuture = _fetchNotifications();
    _markNotificationsAsRead(); // Mark as read when page is opened
  }

  // Tells the server that the user has seen the notifications.
  // This is a "fire-and-forget" call; we don't wait for the result.
  Future<void> _markNotificationsAsRead() async {
    try {
      // !!! IMPORTANT: Replace with your actual server URL !!!
      final url = Uri.parse('https://receptionist.askmydok.com/app_backend/mark_notifications_as_read.php');
      await http.post(
        url,
        body: {'patient_id': widget.patientId.toString()},
      ).timeout(const Duration(seconds: 5));
    } catch (e) {
      // --- MODIFIED: The print statement has been removed ---
      // We don't show an error to the user, just log it for debugging.
    }
  }

  // Fetches the list of all relevant notifications.
  Future<List<NotificationModel>> _fetchNotifications() async {
    // !!! IMPORTANT: Replace with your actual server URL !!!
    final url = Uri.parse('https://receptionist.askmydok.com/app_backend/get_notifications.php');
    try {
      final response = await http.post(
        url,
        body: {'patient_id': widget.patientId.toString()},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          List<dynamic> notificationData = data['notifications'];
          return notificationData.map((json) => NotificationModel.fromJson(json)).toList();
        } else {
          return []; // Return empty list for 'no_notifications' or 'error'
        }
      } else {
        throw Exception('Failed to load notifications. Server returned status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to connect to the server. Please check your internet connection.');
    }
  }

  // Function to be called by RefreshIndicator
  Future<void> _refreshNotifications() async {
    setState(() {
      _notificationsFuture = _fetchNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: Text('Notifications', style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: kGradientStartColor,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 2,
      ),
      body: FutureBuilder<List<NotificationModel>>(
        future: _notificationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'Error: ${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.lato(color: Colors.red.shade700, fontSize: 16),
                ),
              ),
            );
          }
          else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off_outlined, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('No Notifications Yet', style: GoogleFonts.lato(fontSize: 18, color: Colors.grey[600])),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40.0),
                    child: Text('Important updates and announcements will appear here.', style: GoogleFonts.lato(fontSize: 14, color: Colors.grey[500]), textAlign: TextAlign.center),
                  ),
                ],
              ),
            );
          }
          else {
            final notifications = snapshot.data!;
            return RefreshIndicator(
              onRefresh: _refreshNotifications,
              child: ListView.builder(
                padding: const EdgeInsets.all(8.0),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      leading: const CircleAvatar(
                        backgroundColor: kGradientStartColor,
                        child: Icon(Icons.campaign_rounded, color: Colors.white, size: 22),
                      ),
                      title: Text(
                        notification.title,
                        style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 16, color: kTextColor),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notification.message,
                              style: GoogleFonts.lato(fontSize: 14, color: Colors.black87, height: 1.4),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              DateFormat('MMM d, yyyy  hh:mm a').format(notification.createdAt),
                              style: GoogleFonts.lato(fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
            );
          }
        },
      ),
    );
  }
}