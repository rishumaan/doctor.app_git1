class Specialty {
  final int id;
  final String name;
  final String description;
  final String filterName;
  final String iconImageUrl; // <-- ADD THIS LINE

  Specialty({
    required this.id,
    required this.name,
    required this.description,
    required this.filterName,
    required this.iconImageUrl, // <-- ADD THIS LINE
  });

  factory Specialty.fromJson(Map<String, dynamic> json) {
    return Specialty(
      id: int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      filterName: json['filter_name'] ?? '',
      // Ensure you provide a fallback, either an empty string or a default placeholder image URL
      iconImageUrl: json['icon_image_url'] ?? '', // <-- ADD THIS LINE
    );
  }
}