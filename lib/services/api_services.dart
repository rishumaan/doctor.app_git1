// services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:askmydok/model/d_model.dart';

class ApiService {
  // Replace with your actual API base URL
  static const String _baseUrl = "https://receptionist.askmydok.com/app_backend/";

  Future<List<Doctor>> getMyDoctors(int patientId) async {
    final url = Uri.parse('${_baseUrl}getMyDoctors.php?patient_id=$patientId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> decodedBody = json.decode(response.body);

        if (decodedBody['status'] == 'success') {
          List<dynamic> doctorsJson = decodedBody['data'];
          // Map the list of JSON objects to a list of Doctor objects
          return doctorsJson.map((json) => Doctor.fromJson(json)).toList();
        } else {
          // Handle API-level errors (e.g., "Patient ID required")
          throw Exception('Failed to load doctors: ${decodedBody['message']}');
        }
      } else {
        // Handle HTTP errors (e.g., 404 Not Found, 500 Internal Server Error)
        throw Exception('Failed to load doctors. Status code: ${response.statusCode}');
      }
    } catch (e) {
      // Handle network errors or other exceptions
      throw Exception('An error occurred: $e');
    }
  }
}