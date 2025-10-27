// lib/booking_confirmation_page.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:askmydok/model/doctor_models.dart';
import 'package:askmydok/services/auth_service.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:intl_phone_field/intl_phone_field.dart';


class BookingConfirmationPage extends StatefulWidget {
  final Doctor doctor;
  final DateTime selectedDate;
  final TimeOfDay selectedTime;
  final double bookingFee;

  const BookingConfirmationPage({
    super.key,
    required this.doctor,
    required this.selectedDate,
    required this.selectedTime,
    required this.bookingFee,
  });

  @override
  State<BookingConfirmationPage> createState() => _BookingConfirmationPageState();
}

class _BookingConfirmationPageState extends State<BookingConfirmationPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;

  String _fullPhoneNumber = '';
  late Razorpay _razorpay;
  bool _isBooking = false;

  Map<String, List<String>> _stateCityMap = {};
  List<String> _states = [];
  List<String> _cities = [];
  String? _selectedState;
  String? _selectedCity;
  bool _isStateCityDataLoading = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _ageController = TextEditingController();
    _phoneController = TextEditingController();
    _addressController = TextEditingController();

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    _loadStateCityData();
  }

  @override
  void dispose() {
    _razorpay.clear();
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _loadStateCityData() async {
    try {
      final String response = await DefaultAssetBundle.of(context).loadString('assets/state_cities.json');
      final data = json.decode(response);
      final Map<String, List<String>> tempMap = {};
      data.forEach((state, cities) {
        if (cities is List) tempMap[state] = List<String>.from(cities.map((e) => e.toString()));
      });
      if (mounted) {
        setState(() {
          _stateCityMap = tempMap;
          _states = _stateCityMap.keys.toList()..sort();
          _isStateCityDataLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isStateCityDataLoading = false);
    }
  }

  void _startRazorpayPayment() {
    final user = AuthService.instance.currentUser;
    if (user == null) return;
    if (widget.bookingFee <= 0) {
      _showSnackBar('Booking fee is not available.', isError: true);
      return;
    }

    final amountInPaisa = (widget.bookingFee * 100).toInt();
    var options = {
      'key': 'rzp_live_RBV1kpESQRFIyE',
      'amount': amountInPaisa,
      'name': 'AskMyDok Appointment',
      'description': 'Fee for Dr. ${widget.doctor.name}',
      'prefill': {'email': user.email ?? '', 'contact': _fullPhoneNumber},
      'notes': {
        'doctor_id': widget.doctor.id.toString(),
        'patient_id': user.id.toString(),
        'patient_name': _nameController.text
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

  // --- MODIFICATION: PAYMENT FLOW DISABLED HERE ---
  Future<void> _initiateBookingProcess() async {
    if (!_formKey.currentState!.validate()) {
      _showSnackBar('Please fill all required patient details.', isError: true);
      return;
    }

    // The original call to start payment is now disabled.
    _startRazorpayPayment();
  }

  Future<void> _finalizeAppointmentBooking({required String paymentId}) async {
    final user = AuthService.instance.currentUser!;
    final dateString = DateFormat('yyyy-MM-dd').format(widget.selectedDate);
    final timeString = '${widget.selectedTime.hour.toString().padLeft(2, '0')}:${widget.selectedTime.minute.toString().padLeft(2, '0')}:00';

    try {
      final payload = {
        'patient_id': user.id, 'doctor_id': widget.doctor.id,
        'appointment_date': dateString, 'appointment_time': timeString,
        'payment_id': paymentId, 'patient_name': _nameController.text,
        'patient_age': int.parse(_ageController.text), 'patient_phone': _fullPhoneNumber,
        'patient_city': _selectedCity, 'patient_state': _selectedState, 'patient_address': _addressController.text,
      };
      final response = await http.post(
        Uri.parse('https://receptionist.askmydok.com/app_backend/book_appointment.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (!mounted) return;

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 201 && responseData['status'] == 'success') {
        await showDialog(
          context: context, barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Text('Booking Confirmed!'),
            content: Text('Your appointment with Dr. ${widget.doctor.name} is confirmed. Kindly visit the doctor 15 minutes before the scheduled time.'),
            actions: [ TextButton(child: const Text('OK'), onPressed: () => Navigator.of(ctx).pop()) ],
          ),
        );
        // Pop back to the previous screen and send a `true` result
        Navigator.of(context).pop(true);
      } else {
        throw Exception(responseData['message'] ?? 'An unknown error occurred.');
      }
    } catch (e) {
      _showSnackBar("Booking failed: ${e.toString().replaceAll("Exception: ", "")}", isError: true);
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    _showSnackBar('Payment is received Successfully! ', isError: false);
    _finalizeAppointmentBooking(paymentId: response.paymentId!);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (mounted) setState(() => _isBooking = false);
    _showSnackBar('Payment Failed: ${response.message}', isError: true);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _showSnackBar('External Wallet: ${response.walletName}', isError: false);
  }

  void _showSnackBar(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade600,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Booking'),
        backgroundColor: const Color(0xFF193C8D),
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey[100],
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSummaryCard(),
          const SizedBox(height: 24),
          Text('Patient Details', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildPatientForm(),
        ],
      ),
      bottomNavigationBar: _buildBookingButton(),
    );
  }

  Widget _buildSummaryCard() {
    String formattedDate = DateFormat('EEEE, d MMMM yyyy').format(widget.selectedDate);
    String formattedTime = widget.selectedTime.format(context);

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dr. ${widget.doctor.name}', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            Text(widget.doctor.specialty, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey.shade600)),
            const Divider(height: 24),
            Row(children: [
              const Icon(Icons.calendar_month, color: Color(0xFF193C8D), size: 20),
              const SizedBox(width: 8),
              Text(formattedDate, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.access_time_filled, color: Color(0xFF193C8D), size: 20),
              const SizedBox(width: 8),
              Text(formattedTime, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientForm() {
    return Form(
      key: _formKey,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person_outline)), validator: (v) => (v == null || v.isEmpty) ? 'Please enter name' : null),
        const SizedBox(height: 16),
        TextFormField(controller: _ageController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Age', border: OutlineInputBorder(), prefixIcon: Icon(Icons.cake_outlined)), validator: (v) { if (v == null || v.isEmpty) return 'Please enter age'; final age = int.tryParse(v); if (age == null || age < 1 || age > 99) return 'Please enter a valid age'; return null; }),
        const SizedBox(height: 16),
        IntlPhoneField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder()), initialCountryCode: 'IN', onChanged: (phone) { _fullPhoneNumber = phone.completeNumber; }, validator: (phone) { if (phone == null || phone.number.isEmpty) return 'Please enter a phone number'; return null; }),
        const SizedBox(height: 16),
        if (_isStateCityDataLoading) const Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Text("Loading locations...")))
        else ...[
          DropdownButtonFormField<String>(value: _selectedState, isExpanded: true, decoration: const InputDecoration(labelText: 'State', border: OutlineInputBorder(), prefixIcon: Icon(Icons.map_outlined)), hint: const Text('Select State'), items: _states.map((String value) => DropdownMenuItem<String>(value: value, child: Text(value))).toList(), onChanged: (String? newValue) { setState(() { _selectedState = newValue; _cities = _stateCityMap[newValue] ?? []; _cities.sort(); _selectedCity = null; }); }, validator: (value) => value == null ? 'Please select a state' : null),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(value: _selectedCity, isExpanded: true, decoration: InputDecoration(labelText: 'City', border: const OutlineInputBorder(), prefixIcon: const Icon(Icons.location_city), filled: _selectedState == null, fillColor: Colors.grey[200]), hint: const Text('Select City'), items: _cities.map((String value) => DropdownMenuItem<String>(value: value, child: Text(value))).toList(), onChanged: _selectedState == null ? null : (String? newValue) { setState(() { _selectedCity = newValue; }); }, validator: (value) => value == null ? 'Please select a city' : null),
          const SizedBox(height: 16),
          TextFormField(controller: _addressController, decoration: const InputDecoration(labelText: 'Full Address', hintText: 'E.g., House No, Street, Landmark', border: OutlineInputBorder(), prefixIcon: Icon(Icons.home_work_outlined)), maxLines: 2, validator: (v) => (v == null || v.isEmpty) ? 'Please enter your full address' : null),
        ]
      ]),
    );
  }

  Widget _buildBookingButton() {
    String buttonText = (widget.bookingFee > 0) ? 'Pay ₹${widget.bookingFee.toStringAsFixed(0)} and Book' : 'Fee Not Available';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: ElevatedButton(
        onPressed: (widget.bookingFee > 0 && !_isBooking) ? _initiateBookingProcess : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF193C8D), foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          disabledBackgroundColor: Colors.grey.shade400,
        ),
        child: _isBooking ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)) : Text(buttonText, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}