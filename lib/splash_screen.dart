import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:askmydok/services/auth_service.dart';
import 'package:askmydok/home_page.dart';
import 'package:askmydok/signin_page.dart'; // Your login page

const kGradientStartColor = Colors.white;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    _initializeAppAndNavigate();
  }

  Future<void> _initializeAppAndNavigate() async {
    final prefs = await SharedPreferences.getInstance();
    final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

    if (isLoggedIn) {
      final int userId = prefs.getInt('userId') ?? 0;
      final String userName = prefs.getString('userName') ?? 'User';
      final String userEmail = prefs.getString('userEmail') ?? 'No email';

      if (userId != 0) {
        AuthService.instance.login(userId, userName, userEmail);
      }
    }

    await Future.delayed(const Duration(seconds: 3));

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => isLoggedIn ? const HomePage() : const DoctorLoginPage(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: kGradientStartColor, // Or your brand color
      body: Center(
        // Replace the old Column with your image
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Use Image.asset to display your logo
            Image(
              image: AssetImage('assets/icons/logo.jpeg'), // <-- Your image path here
              width: 200, // You can adjust the size as needed
            ),
            SizedBox(height: 24),
            // You can optionally keep the progress indicator for a better UX
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFFFFFF)),
            ),
          ],
        ),
      ),
    );
  }
}