import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:askmydok/model/festival_booking_model.dart';
import 'package:askmydok/services/auth_service.dart';

// Import the url_launcher package
import 'package:url_launcher/url_launcher.dart';

const Color kGradientStartColor = Color(0xFF6A11CB);
const Color kGradientEndColor = Color(0xFF2575FC);

class MyFestivalBookingsPage extends StatefulWidget {
  const MyFestivalBookingsPage({super.key});

  @override
  State<MyFestivalBookingsPage> createState() => _MyFestivalBookingsPageState();
}

class _MyFestivalBookingsPageState extends State<MyFestivalBookingsPage> {
  bool _isLoading = true;
  String? _error;
  List<FestivalBooking> _bookings = [];

  @override
  void initState() {
    super.initState();
    _fetchMyBookings();
  }

  Future<void> _launchMapsUrl(BuildContext context, String location) async {
    final String query = Uri.encodeComponent(location);
    final Uri mapUri = Uri.parse("https://www.google.com/maps/search/?api=1&query=$query");

    if (await canLaunchUrl(mapUri)) {
      await launchUrl(mapUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open maps for "$location"')),
        );
      }
    }
  }

  Future<void> _fetchMyBookings() async {
    final user = AuthService.instance.currentUser;
    if (user == null) {
      setState(() {
        _error = "You must be logged in to see your bookings.";
        _isLoading = false;
      });
      return;
    }

    final url = Uri.parse("https://receptionist.askmydok.com/app_backend/get_my_festival_bookings.php?user_id=${user.id}");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _bookings = data.map((json) => FestivalBooking.fromJson(json)).toList();
            _isLoading = false;
          });
        }
      } else {
        throw Exception('Failed to load your bookings.');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("My Festive Bookings", style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: Colors.white)),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [kGradientStartColor, kGradientEndColor]))),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text("Error: $_error", style: const TextStyle(color: Colors.red)));
    }
    if (_bookings.isEmpty) {
      return const Center(child: Text("You haven't booked any festival tickets yet."));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _bookings.length,
      itemBuilder: (context, index) {
        return _buildBookingCard(_bookings[index]);
      },
    );
  }

  Widget _buildBookingCard(FestivalBooking booking) {
    final String formattedDateTime = DateFormat.yMMMMd().add_jm().format(booking.eventDateTime);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (booking.imageUrl != null)
            Image.network(
              booking.imageUrl!,
              height: 150,
              width: double.infinity,
              // --- MODIFIED: Changed from cover to fill ---
              // BoxFit.cover can crop images to fit, while BoxFit.fill will
              // stretch the image to fit the container without cropping.
              fit: BoxFit.fill,
              errorBuilder: (ctx, err, st) => Container(height: 150, color: Colors.grey[200], child: const Icon(Icons.broken_image, color: Colors.grey)),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.campaignName,
                  style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _buildInfoRow(Icons.calendar_today, "Event on $formattedDateTime"),
                const SizedBox(height: 8),

                if (booking.location != null && booking.location!.isNotEmpty)
                  InkWell(
                    onTap: () => _launchMapsUrl(context, booking.location!),
                    borderRadius: BorderRadius.circular(4),
                    child: _buildInfoRow(
                      Icons.location_on,
                      booking.location!,
                      isLink: true,
                    ),
                  )
                else
                  _buildInfoRow(Icons.location_on, 'Venue not specified'),

                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'TICKETS BOOKED:',
                      style: GoogleFonts.lato(color: Colors.grey.shade600, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      booking.numTickets.toString(),
                      style: GoogleFonts.lato(fontSize: 20, fontWeight: FontWeight.bold, color: kGradientEndColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text, {bool isLink = false}) {
    return Row(
      children: [
        Icon(
          icon,
          color: isLink ? kGradientEndColor : Colors.grey.shade600,
          size: 16,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.lato(
              fontSize: 14,
              color: isLink ? kGradientEndColor : Colors.black87,
              decoration: isLink ? TextDecoration.underline : TextDecoration.none,
            ),
          ),
        ),
      ],
    );
  }
}