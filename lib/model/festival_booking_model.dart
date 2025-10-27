class FestivalBooking {
  final int numTickets;
  final double totalAmount;
  final DateTime bookingDateTime;
  final String campaignName;
  final DateTime eventDateTime;
  final String? location;
  final String? imageUrl;

  FestivalBooking({
    required this.numTickets,
    required this.totalAmount,
    required this.bookingDateTime,
    required this.campaignName,
    required this.eventDateTime,
    this.location,
    this.imageUrl,
  });

  factory FestivalBooking.fromJson(Map<String, dynamic> json) {
    return FestivalBooking(
      numTickets: int.tryParse(json['num_tickets']?.toString() ?? '0') ?? 0,
      totalAmount: double.tryParse(json['total_amount']?.toString() ?? '0.0') ?? 0.0,
      bookingDateTime: DateTime.tryParse(json['booking_datetime'] ?? '') ?? DateTime.now(),
      campaignName: json['campaign_name'] ?? 'Unknown Event',
      eventDateTime: DateTime.tryParse(json['event_datetime'] ?? '') ?? DateTime.now(),
      location: json['location'],
      imageUrl: json['image_url'],
    );
  }
}