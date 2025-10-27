class Doctor {
  final int userId;
  final String fullName;
  final String? profilePictureUrl;
  final String specialty;
  final String? hospitalName;
  final String? city; // <<< ADDED: City property

  Doctor({
    required this.userId,
    required this.fullName,
    this.profilePictureUrl,
    required this.specialty,
    this.hospitalName,
    this.city, // <<< ADDED: To constructor
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      userId: int.parse(json['user_id'].toString()), // Safer parsing
      fullName: json['full_name'],
      profilePictureUrl: json['profile_picture_url'],
      specialty: json['specialty'],
      hospitalName: json['hospital_name'],
      city: json['city'], // <<< ADDED: Parse city from the JSON response
    );
  }
}