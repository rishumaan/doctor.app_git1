class Campaign {
  final int id;
  final String campaignName;
  final DateTime eventDateTime;
  final double pay;
  final String? imageUrl; // Made nullable for safety
  final String? description;
  final String? location;
  final int maxTicketsPerUser;

  Campaign({
    required this.id,
    required this.campaignName,
    required this.eventDateTime,
    required this.pay,
    this.imageUrl,
    this.description,
    this.location,
    required this.maxTicketsPerUser,
  });

  factory Campaign.fromJson(Map<String, dynamic> json) {
    return Campaign(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      campaignName: json['campaign_name'] ?? 'Untitled Event',
      // Ensure datetime parsing is robust
      eventDateTime: DateTime.tryParse(json['event_datetime'] ?? '') ?? DateTime.now(),
      pay: double.tryParse(json['pay']?.toString() ?? '0.0') ?? 0.0,
      imageUrl: json['image_url'],
      description: json['description'],
      location: json['location'],
      maxTicketsPerUser: int.tryParse(json['max_tickets_per_user']?.toString() ?? '1') ?? 1,
    );
  }
}