import 'package:flutter/foundation.dart'; // <-- ADDED THIS IMPORT

// A simple data class to hold user information.
class AppUser {
  final int id;
  final String name;
  final String email;

  AppUser({required this.id, required this.name, required this.email});
}

// This is our central service for managing authentication.
// It uses a Singleton pattern to ensure there's only one instance in the patientapp.
class AuthService {
  // Private constructor
  AuthService._();

  // The single, static instance
  static final AuthService instance = AuthService._();

  AppUser? _currentUser;

  // A public getter to safely access the current user's data.
  AppUser get currentUser {
    if (_currentUser == null) {
      throw Exception("No user is currently logged in. This should not be happening.");
    }
    return _currentUser!;
  }

  // A simple way to check if a user is logged in.
  bool get isLoggedIn => _currentUser != null;

  void login(int userId, String userName, String userEmail) {
    _currentUser = AppUser(id: userId, name: userName, email: userEmail);
    // --- MODIFIED: The print statement is now guarded ---
    if (kDebugMode) {
      print('User logged in: ID ${currentUser.id}, Name: ${currentUser.name}');
    }
  }

  // This method will be called from your logout button.
  void logout() {
    _currentUser = null;
    // --- MODIFIED: The print statement is now guarded ---
    if (kDebugMode) {
      print('User logged out.');
    }
  }
}