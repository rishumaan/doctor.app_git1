import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:askmydok/main.dart';

void main() {
  testWidgets('App starts on LoginPage when not logged in', (WidgetTester tester) async {
    // --- SETUP PHASE ---

    // 1. Mock SharedPreferences for the test.
    // We provide an empty map to simulate that no data has been stored yet.
    // This is crucial because your main() function uses SharedPreferences.
    SharedPreferences.setMockInitialValues({});

    // 2. Build our patientapp and trigger a frame.
    // We pass `isLoggedIn: false` because we are testing the scenario
    // where the user is not logged in.
    // Note: We remove `const` because we are passing a variable.
    await tester.pumpWidget(const MyApp());

    // --- VERIFICATION PHASE ---

    // 3. Verify that the LoginPage is shown.
    // We check for a widget that is unique to the LoginPage.
    // For example, the title of the AppBar or the text on the login button.
    expect(find.text('User Login'), findsOneWidget); // Checks for the AppBar title
    expect(find.text('Login'), findsOneWidget); // Checks for the button text

    // 4. Verify that the counter text from the default patientapp is NOT present.
    expect(find.text('0'), findsNothing);
    expect(find.byIcon(Icons.add), findsNothing);
  });
}