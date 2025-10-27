import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:askmydok/model/campaign_model.dart';
import 'package:askmydok/services/auth_service.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:http/http.dart' as http;

// NEW: Import the reusable widget
import 'package:askmydok/model/campaign_card.dart';

// --- UI Constants ---
const Color kGradientStartColor = Color(0xFF6A11CB);
const Color kGradientEndColor = Color(0xFF2575FC);

class FestivalDetailsPage extends StatefulWidget {
  final Campaign campaign;
  const FestivalDetailsPage({super.key, required this.campaign});

  @override
  State<FestivalDetailsPage> createState() => _FestivalDetailsPageState();
}

class _FestivalDetailsPageState extends State<FestivalDetailsPage> {
  int _ticketCount = 1;
  bool _isBooking = false;
  late Razorpay _razorpay;
  final String _razorpayKeyId = 'rzp_live_RBV1kpESQRFIyE';

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    _showSnackBar('Payment Successful! Saving your booking...', isError: false);
    _finalizeFestivalBooking(paymentId: response.paymentId!);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    setState(() => _isBooking = false);
    _showSnackBar('Payment Failed: ${response.message}', isError: true);
  }

  // --- MODIFICATION: PAYMENT FLOW DISABLED HERE ---
  void _startPaymentProcess() {
    final user = AuthService.instance.currentUser;
    if (user == null) {
      _showSnackBar('You must be logged in to book tickets.', isError: true);
      return;
    }

    // This logic for free events remains active.
    if (widget.campaign.pay <= 0) {
      _finalizeFestivalBooking(paymentId: 'free_entry');
      return;
    }

    // --- ORIGINAL RAZORPAY LOGIC (NOW DISABLED) ---
    final totalAmount = widget.campaign.pay * _ticketCount;
    final amountInPaisa = (totalAmount * 100).toInt();

    var options = {
      'key': _razorpayKeyId,
      'amount': amountInPaisa,
      'name': 'AskMyDok Festivals',
      'description': 'Booking for ${widget.campaign.campaignName}',
      'prefill': {'email': user.email ?? ''},
      'notes': {
        'festival_id': widget.campaign.id.toString(),
        'user_id': user.id.toString(),
        'num_tickets': _ticketCount.toString(),
      }
    };

    try {
      setState(() => _isBooking = true);
      _razorpay.open(options);
    } catch (e) {
      setState(() => _isBooking = false);
      _showSnackBar("Error opening payment gateway.", isError: true);
    }
  }

  Future<void> _finalizeFestivalBooking({required String paymentId}) async {
    setState(() => _isBooking = true);
    final user = AuthService.instance.currentUser!;
    final totalAmount = widget.campaign.pay * _ticketCount;

    final url = Uri.parse("https://receptionist.askmydok.com/app_backend/book_festival_ticket.php");

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'festival_id': widget.campaign.id,
          'user_id': user.id,
          'num_tickets': _ticketCount,
          'total_amount': totalAmount,
          'payment_id': paymentId,
        }),
      );

      final responseData = jsonDecode(response.body);
      if (!mounted) return;

      if (response.statusCode == 200 && responseData['status'] == 'success') {
        // --- MODIFIED: Pass the booking details to the success dialog ---
        _showBookingSuccessDialog(
          campaignName: widget.campaign.campaignName,
          ticketsBooked: _ticketCount,
        );
      } else {
        throw Exception(responseData['message'] ?? 'Failed to confirm booking.');
      }
    } catch (e) {
      _showSnackBar(e.toString().replaceFirst("Exception: ", ""), isError: true);
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    if(!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade600,
    ));
  }

  // --- MODIFIED: The dialog now accepts parameters to show specific details ---
  void _showBookingSuccessDialog({required String campaignName, required int ticketsBooked}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Booking Successful!"),
        content: Text("You have successfully booked $ticketsBooked ticket(s) for '$campaignName'."),
        actions: [
          TextButton(
            child: const Text("OK"),
            onPressed: () {
              // Pop the dialog and go back to the first page (e.g., home page)
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.campaign.campaignName, style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [kGradientStartColor, kGradientEndColor], begin: Alignment.topLeft, end: Alignment.bottomRight))),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CampaignCard(campaign: widget.campaign),
          if (widget.campaign.description != null && widget.campaign.description!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('About the Event', style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(widget.campaign.description!, style: GoogleFonts.lato(fontSize: 15, height: 1.5)),
          ],
          const SizedBox(height: 24),
          _buildTicketCounter(),
        ],
      ),
      bottomNavigationBar: _buildBookingButton(),
    );
  }

  Widget _buildTicketCounter() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Tickets', style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold)),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: _ticketCount > 1 ? () => setState(() => _ticketCount--) : null,
                ),
                Text('$_ticketCount', style: GoogleFonts.lato(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _ticketCount < widget.campaign.maxTicketsPerUser ? () => setState(() => _ticketCount++) : null,
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildBookingButton() {
    final totalCost = widget.campaign.pay * _ticketCount;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: ElevatedButton(
        onPressed: _isBooking ? null : _startPaymentProcess,
        style: ElevatedButton.styleFrom(
          backgroundColor: kGradientEndColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: _isBooking
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
          widget.campaign.pay <= 0
              ? 'Book Free Entry'
              : 'Pay ₹${totalCost.toStringAsFixed(0)} and Book',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}