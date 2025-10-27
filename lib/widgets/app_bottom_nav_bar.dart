import 'package:flutter/material.dart';

// IMPORTANT: Make sure these import paths are correct for your project structure
import 'package:askmydok/home_page.dart';
import 'package:askmydok/appointment.dart'; // Your patient's appointment list page
import 'package:askmydok/patient_profile_page.dart'; // The dynamic profile page

const kSelectedItemColor = Color(0xFF1146CB);

class AppBottomNavigationBar extends StatelessWidget {
  final int currentIndex;

  const AppBottomNavigationBar({
    super.key,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      items: const <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_today_outlined),
          activeIcon: Icon(Icons.calendar_today),
          label: 'Appointments',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
      currentIndex: currentIndex,
      selectedItemColor: kSelectedItemColor,
      unselectedItemColor: Colors.grey[600],
      backgroundColor: Colors.white,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
      elevation: 8.0,

      onTap: (index) {
        if (index == currentIndex) return;

        Widget page;
        // --- THIS IS THE CORRECTED NAVIGATION LOGIC ---
        switch (index) {
          case 0: // Home
            page = const HomePage();
            break;
          case 1: // Appointments
            page = const AppointmentsPage();
            break;
          case 2: // Profile
            page = const PatientProfilePage(); // It now correctly points to PatientProfilePage
            break;
          default:
            return;
        }
        // ---------------------------------------------

        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => page,
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
          ),
        );
      },
    );
  }
}