import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Your App's Pages
import 'package:askmydok/appointment.dart';
import 'package:askmydok/share_page.dart';
import 'package:askmydok/help_and_support_page.dart';
import 'package:askmydok/privacy_policy_page.dart';
import 'package:askmydok/my_festival_bookings_page.dart';
import 'package:askmydok/terms_condition_page.dart';
import 'package:askmydok/my_doctors_page.dart';
import 'package:askmydok/logout_page.dart';
import 'package:askmydok/patient_profile_page.dart';
import 'package:askmydok/membership_card_page.dart';
import 'package:askmydok/notifications_page.dart'; // Import the new notifications page

// --- NEW IMPORTS FOR POLICY PAGES ---
import 'package:askmydok/shipping_policy_page.dart';
import 'package:askmydok/cancellation_refund_policy_page.dart';


// --- UI Constants ---
const kGradientStartColor = Color(0xFF173D9E);
const kGradientEndColor = Color(0xFF1146CB);
const kAccentColor = Color.fromARGB(255, 74, 233, 197);
const kBackgroundColor = Color(0xFFF4F7FF);
const kTextColor = Color(0xFF333333);

class HomeDrawer extends StatefulWidget {
  const HomeDrawer({super.key});

  @override
  State<HomeDrawer> createState() => _HomeDrawerState();
}

class _HomeDrawerState extends State<HomeDrawer> {
  String _userName = 'Guest User';
  String _userEmail = 'Please complete your profile';
  String? _profileImagePath;
  int? _patientId;
  int _unreadCount = 0; // State for the unread count

  @override
  void initState() {
    super.initState();
    // Load user data, and *then* fetch the unread count.
    _loadUserData().then((_) {
      if (_patientId != null) {
        _fetchUnreadCount();
      }
    });
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _userName = prefs.getString('userName') ?? 'Guest User';
        _userEmail = prefs.getString('userEmail') ?? 'No email found';
        _profileImagePath = prefs.getString('userProfileImagePath');
        _patientId = prefs.getInt('userId');
      });
    }
  }

  // Fetches the unread notification count from the server
  Future<void> _fetchUnreadCount() async {
    if (_patientId == null) return;
    try {
      // !!! IMPORTANT: Replace with your actual server URL !!!
      final url = Uri.parse('https://receptionist.askmydok.com/app_backend/get_unread_count.php');
      final response = await http.post(
        url,
        body: {'patient_id': _patientId.toString()},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200 && mounted) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            _unreadCount = data['unread_count'];
          });
        }
      }
    } catch (e) {
      // --- MODIFIED: Removed the print statement ---
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.75,
      backgroundColor: kBackgroundColor,
      child: Column(
        children: <Widget>[
          _buildDrawerHeader(context),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(
                  icon: Icons.person_outline_rounded,
                  title: 'My Profile',
                  onTap: () async {
                    Navigator.pop(context);
                    await Navigator.push(context, MaterialPageRoute(builder: (context) => const PatientProfilePage()));
                    _loadUserData();
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.calendar_today_rounded,
                  title: 'My Appointments',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (context) => AppointmentsPage()));
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.group_rounded,
                  title: 'My Doctors',
                  onTap: () {
                    Navigator.pop(context);
                    if (_patientId != null) {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => MyDoctorsPage(patientId: _patientId!)));
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('User not logged in properly.')),
                      );
                    }
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.article_rounded,
                  title: 'My Festive Bookings',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (context) => MyFestivalBookingsPage()));
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.card_membership_rounded,
                  title: 'My Membership',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const MembershipCardPage()));
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.notifications_rounded,
                  title: 'Notifications',
                  trailing: _unreadCount > 0
                      ? Chip(
                    label: Text(
                      _unreadCount.toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    backgroundColor: Colors.redAccent,
                    padding: const EdgeInsets.all(0),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                    visualDensity: VisualDensity.compact,
                  )
                      : null,
                  onTap: () async {
                    Navigator.pop(context);
                    if (_patientId != null) {
                      // Navigate and AWAIT for the page to be closed
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => NotificationsPage(patientId: _patientId!)),
                      );
                      // After user returns, refresh the count
                      _fetchUnreadCount();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Could not load notifications. User not logged in.')),
                      );
                    }
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.share_rounded,
                  title: 'Share this App',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (context) => PatientShareAppPage()));
                  },
                ),
                const Divider(indent: 16, endIndent: 16),
                _buildDrawerItem(
                  icon: Icons.help_center_rounded,
                  title: 'Help & Support',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (context) => HelpScreen()));
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.privacy_tip_rounded,
                  title: 'Privacy Policy',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const PrivacyPolicyPage()));
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.gavel_rounded,
                  title: 'Terms & Conditions',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const TermsAndConditionsPage()));
                  },
                ),
                // --- NEWLY ADDED SHIPPING POLICY LINK ---
                _buildDrawerItem(
                  icon: Icons.local_shipping_rounded,
                  title: 'Shipping Policy',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const ShippingPolicyPage()));
                  },
                ),
                // --- NEWLY ADDED CANCELLATION & REFUND POLICY LINK ---
                _buildDrawerItem(
                  icon: Icons.receipt_long_rounded,
                  title: 'Cancellation & Refund Policy',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const CancellationRefundPolicyPage()));
                  },
                ),
                const SizedBox(height: 20),
                _buildDrawerItem(
                  icon: Icons.logout_rounded,
                  title: 'Logout',
                  color: Colors.redAccent,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LogoutPage()));
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Version 1.0.0',
              style: GoogleFonts.lato(color: Colors.grey[500], fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader(BuildContext context) {
    ImageProvider? backgroundImage;
    if (_profileImagePath != null) {
      if (_profileImagePath!.startsWith('http')) {
        backgroundImage = NetworkImage(_profileImagePath!);
      } else {
        backgroundImage = FileImage(File(_profileImagePath!));
      }
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        bottom: 24, left: 20, right: 20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [kGradientStartColor, kGradientEndColor],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: kAccentColor,
            backgroundImage: backgroundImage,
            child: (backgroundImage == null)
                ? const Icon(Icons.person_rounded, color: kTextColor, size: 40)
                : null,
          ),
          const SizedBox(height: 16),
          Text(
            _userName,
            style: GoogleFonts.lato(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _userEmail,
            style: GoogleFonts.lato(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  // Modified to accept an optional trailing widget for the badge
  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
    Widget? trailing,
  }) {
    final itemColor = color ?? kTextColor;

    return ListTile(
      leading: Icon(icon, color: itemColor, size: 26),
      title: Text(
        title,
        style: GoogleFonts.lato(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: itemColor,
        ),
      ),
      trailing: trailing,
      onTap: onTap,
      splashColor: kGradientStartColor.withOpacity(0.1),
      horizontalTitleGap: 0,
    );
  }
}