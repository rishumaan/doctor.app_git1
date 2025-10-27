// lib/membership_card_page.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'membership_card_widget.dart';
import 'join_amd_club.dart';
import 'logout_page.dart';

// Enum remains the same
enum CardPageState { loading, cardFound, noMembership, notLoggedIn, error }

class MembershipCardPage extends StatefulWidget {
  const MembershipCardPage({super.key});

  @override
  State<MembershipCardPage> createState() => _MembershipCardPageState();
}

class _MembershipCardPageState extends State<MembershipCardPage> {
  CardPageState _pageState = CardPageState.loading;
  Map<String, dynamic>? _membershipData;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadAndFetchCard();
  }

  Future<void> _loadAndFetchCard() async {
    // This logic remains the same
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');

    if (userId == null) {
      if (mounted) setState(() => _pageState = CardPageState.notLoggedIn);
      return;
    }
    await _fetchMembershipDetails(userId);
  }

  Future<void> _fetchMembershipDetails(int userId) async {
    // The fetching logic itself remains the same
    final url = Uri.parse('https://receptionist.askmydok.com/app_backend/get_membership_details.php?patient_id=$userId');
    try {
      final response = await http.get(url);
      final decodedResponse = json.decode(response.body);

      if (response.statusCode == 200 && decodedResponse['status'] == 'success') {
        if (mounted) setState(() {
          _membershipData = decodedResponse['data'];
          _pageState = CardPageState.cardFound;
        });
      } else if (response.statusCode == 404 || decodedResponse['status'] == 'not_found') {
        if (mounted) setState(() => _pageState = CardPageState.noMembership);
      } else {
        if (mounted) setState(() {
          _pageState = CardPageState.error;
          _errorMessage = decodedResponse['message'] ?? "An unexpected server error occurred.";
        });
      }
    } catch (e) {
      if (mounted) setState(() {
        _pageState = CardPageState.error;
        _errorMessage = "Failed to connect. Please check your internet connection.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // The build method remains the same
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Membership Card"),
        backgroundColor: const Color(0xFF193C8D),
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFF4F7FF),
      body: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
          child: _buildPageView(),
        ),
      ),
    );
  }

  Widget _buildPageView() {
    // The page view router remains the same
    switch (_pageState) {
      case CardPageState.loading:
        return const SizedBox(key: ValueKey('loading'), child: CircularProgressIndicator());
      case CardPageState.cardFound:
        return SizedBox(key: const ValueKey('cardFound'), child: _buildCardView());
      case CardPageState.noMembership:
        return SizedBox(key: const ValueKey('noMembership'), child: _buildNoMembershipView());
      case CardPageState.notLoggedIn:
        return SizedBox(key: const ValueKey('notLoggedIn'), child: _buildInfoView(
          icon: Icons.login_rounded,
          title: "Please Log In",
          message: "You must be logged in to view your membership card.",
          buttonText: "Go to Login",
          onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => LogoutPage())),
        ));
      case CardPageState.error:
      default:
        return SizedBox(key: const ValueKey('error'), child: _buildInfoView(
          icon: Icons.error_outline_rounded,
          title: "Something Went Wrong",
          message: _errorMessage,
          buttonText: "Retry",
          onPressed: () {
            setState(() => _pageState = CardPageState.loading);
            _loadAndFetchCard();
          },
        ));
    }
  }

  // This method correctly passes all the data to the widget
  Widget _buildCardView() {
    final validityDateString = _membershipData?['validity_date'];
    final expiryDate = validityDateString != null ? DateFormat('yyyy-MM-dd').parse(validityDateString) : null;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: MembershipCard(
        // Passes all fields, which are correctly populated from the API response
        membershipId: _membershipData!['membership_id'],
        age: _membershipData!['age'],
        gender: _membershipData!['gender'],
        state: _membershipData!['state'],
        bloodGroup: _membershipData!['blood_group'],
        name: _membershipData!['name'] ?? 'N/A',
        email: _membershipData!['email'],
        phone: _membershipData!['phone'],
        city: _membershipData!['city'],
        expiryDate: expiryDate,
        profileImageUrl: _membershipData!['profile_image_url'],
      ),
    );
  }

  // _buildNoMembershipView and _buildInfoView remain unchanged
  Widget _buildNoMembershipView() {
    return _buildInfoView(
      icon: Icons.card_membership_rounded,
      title: "Not a Member Yet?",
      message: "You don't have an active AMD Club membership. Join today to get exclusive benefits!",
      buttonText: "Join The Club Now",
      onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const JoinAmdClubPage())),
    );
  }

  Widget _buildInfoView({required IconData icon, required String title, required String message, required String buttonText, required VoidCallback onPressed}) {
    return Container(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: const Color(0xFF1F52A7).withOpacity(0.6)),
          const SizedBox(height: 24),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF193C8D))),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey[700], height: 1.5)),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1F52A7),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 4,
            ),
            child: Text(buttonText),
          ),
        ],
      ),
    );
  }
}