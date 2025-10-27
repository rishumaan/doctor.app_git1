import 'package:flutter/material.dart';
import 'package:askmydok/splash_screen.dart'; // Import your new splash screen

// This is the entry point of your application.
void main() {
  // 1. Ensure that Flutter's framework is initialized. This is crucial
  //    before running the patientapp, especially if you have async operations
  //    in your splash screen's initState.
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Run the patientapp, starting with the MyApp widget.
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  // No longer needs to receive the login status.
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Patient App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      // 3. The 'home' is now ALWAYS the SplashScreen.
      //    The SplashScreen itself will decide where to navigate next.
      home: const SplashScreen(),
    );
  }
}