import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart'; // <-- ADDED THIS IMPORT
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mime/mime.dart';

class JoinAmdClubPage extends StatefulWidget {
  const JoinAmdClubPage({super.key});

  @override
  State<JoinAmdClubPage> createState() => _JoinAmdClubPageState();
}

class _JoinAmdClubPageState extends State<JoinAmdClubPage> {
  final _formKey = GlobalKey<FormState>();
  int _currentStep = 0;

  bool _isLoading = false;
  bool _isCheckingStatus = true;
  String _membershipStatus = 'checking';
  Map<String, dynamic>? _activeMembershipDetails;

  static const Color primaryColor = Color(0xFF193C8D);
  static const Color accentColor = Color(0xFF1F52A7);

  final _razorpay = Razorpay();
  final String _razorpayKeyId = 'rzp_live_RBV1kpESQRFIyE';

  Map<String, int> _planPrices = {};
  String? selectedPlan;
  DateTime? _expiryDateTime;

  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final phoneController = TextEditingController();
  final pincodeController = TextEditingController();
  final emailController = TextEditingController();
  final weightController = TextEditingController();

  String fullPhoneNumber = '';
  File? profileImage;
  String? selectedBloodGroup;
  String? selectedGender;

  Map<String, List<String>> _statesAndCities = {};
  List<String> _citiesForSelectedState = [];
  String? _selectedState;
  String? _selectedCity;

  final List<String> bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  final List<String> genders = ['MALE', 'FEMALE', 'OTHER'];

  @override
  void initState() {
    super.initState();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    _loadStatesData();
    _checkMembershipStatus();
  }

  @override
  void dispose() {
    _razorpay.clear();
    nameController.dispose();
    ageController.dispose();
    phoneController.dispose();
    pincodeController.dispose();
    emailController.dispose();
    weightController.dispose();
    super.dispose();
  }

  Future<void> _checkMembershipStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');

    if (userId == null) {
      await _loadUserDataAndPrefillForm();
      await _fetchMembershipPlans();
      setState(() {
        _membershipStatus = 'inactive';
        _isCheckingStatus = false;
      });
      return;
    }

    final url = Uri.parse("https://receptionist.askmydok.com/app_backend/check_membership_status.php?userId=$userId");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'active') {
          setState(() {
            _membershipStatus = 'active';
            _activeMembershipDetails = data['data'];
            _isCheckingStatus = false;
          });
        } else {
          await _loadUserDataAndPrefillForm();
          await _fetchMembershipPlans();
          setState(() {
            _membershipStatus = 'inactive';
            _isCheckingStatus = false;
          });
        }
      } else {
        throw Exception('Failed to check status');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error checking status: ${e.toString()}'), backgroundColor: Colors.red));
        await _loadUserDataAndPrefillForm();
        await _fetchMembershipPlans(useFallback: true);
        setState(() {
          _membershipStatus = 'inactive';
          _isCheckingStatus = false;
        });
      }
    }
  }

  Future<void> _fetchMembershipPlans({bool useFallback = false}) async {
    if (useFallback) {
      if (mounted) {
        setState(() {
          _planPrices = { '1 Month': 100, '3 Months': 250, '6 Months': 450, '12 Months': 800 };
          selectedPlan = _planPrices.keys.first;
          _calculateAndSetExpiryDate(selectedPlan!);
        });
      }
      return;
    }

    try {
      final response = await http.get(Uri.parse("https://receptionist.askmydok.com/app_backend/get_membership_plans.php"));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success' && data['plans'] != null) {
          final List<dynamic> plansList = data['plans'];
          final Map<String, int> fetchedPlans = {
            for (var plan in plansList)
              plan['plan_name'].toString(): int.parse(plan['price'].toString())
          };

          if (mounted && fetchedPlans.isNotEmpty) {
            setState(() {
              _planPrices = fetchedPlans;
              selectedPlan = _planPrices.keys.first;
              _calculateAndSetExpiryDate(selectedPlan!);
            });
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Failed to fetch membership plans: $e");
      }
      await _fetchMembershipPlans(useFallback: true);
    }
  }

  void initiatePayment() {
    if (_isLoading) return;
    if (selectedPlan == null || _planPrices[selectedPlan] == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a valid membership plan.'), backgroundColor: Colors.red));
      return;
    }

    setState(() => _isLoading = true);

    final int price = _planPrices[selectedPlan]!;
    var options = {
      'key': _razorpayKeyId,
      'amount': price * 100,
      'name': 'AMD Club Membership',
      'description': 'Plan: $selectedPlan',
      'prefill': {'contact': fullPhoneNumber, 'email': emailController.text}
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error opening Razorpay: $e');
      }
      setState(() => _isLoading = false);
    }
  }

  Future<void> submitForm(String paymentId) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');
    if (userId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: User not identified.'), backgroundColor: Colors.red));
        setState(() => _isLoading = false);
      }
      return;
    }

    String? finalImagePayload;
    if (profileImage != null) {
      List<int> imageBytes = await profileImage!.readAsBytes();
      String base64Image = base64Encode(imageBytes);
      String? mimeType = lookupMimeType(profileImage!.path);
      finalImagePayload = 'data:${mimeType ?? 'image/jpeg'};base64,$base64Image';
    }

    final url = Uri.parse("https://receptionist.askmydok.com/app_backend/send_membership_email.php");

    try {
      var request = http.MultipartRequest('POST', url);
      request.fields['patient_id'] = userId.toString();
      request.fields['name'] = nameController.text;
      request.fields['age'] = ageController.text;
      request.fields['gender'] = selectedGender ?? '';
      request.fields['phone'] = fullPhoneNumber;
      request.fields['email'] = emailController.text;
      request.fields['pincode'] = pincodeController.text;
      request.fields['state'] = _selectedState ?? '';
      request.fields['city'] = _selectedCity ?? '';
      request.fields['weight'] = weightController.text;
      request.fields['bloodGroup'] = selectedBloodGroup ?? '';
      request.fields['plan'] = selectedPlan!;
      request.fields['paymentId'] = paymentId;
      if (_expiryDateTime != null) {
        request.fields['validity'] = DateFormat('yyyy-MM-dd').format(_expiryDateTime!);
      }

      if (finalImagePayload != null) {
        request.fields['profileImage'] = finalImagePayload;
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            title: const Text("Payment Successful!"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Welcome to the AMD Club!", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  buildMembershipCard(
                    name: nameController.text,
                    expiryDate: _expiryDateTime != null ? DateFormat('dd MMM yyyy').format(_expiryDateTime!) : 'N/A',
                    age: int.tryParse(ageController.text),
                    gender: selectedGender,
                    bloodGroup: selectedBloodGroup,
                    city: _selectedCity,
                    state: _selectedState,
                    email: emailController.text,
                    imageFile: profileImage,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(child: const Text("Done"), onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst)),
            ],
          ),
        );
      } else {
        throw Exception('Failed to submit application. Status: ${response.statusCode}, Body: $responseBody');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }


  Future<void> _loadStatesData() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/state_cities.json');
      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      final Map<String, List<String>> parsedData = jsonMap.map((key, value) {
        final List<String> cities = List<String>.from(value);
        cities.sort();
        return MapEntry(key, cities);
      });
      if (mounted) {
        setState(() {
          _statesAndCities = parsedData;
        });
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error loading state/city data: $e");
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Could not load location data."), backgroundColor: Colors.red));
      }
    }
  }

  Widget buildMembershipCard({
    required String name,
    required String expiryDate,
    int? membershipId,
    int? age,
    String? gender,
    String? bloodGroup,
    String? city,
    String? state,
    String? email,
    File? imageFile,
    String? imageUrl,
  }) {
    const Color cardBackgroundColor = Color(0xFFF5F5F5);
    const Color primaryTextColor = Color(0xFF193C8D);
    final Color secondaryTextColor = Colors.grey.shade600;
    ImageProvider? backgroundImage;
    if (imageFile != null) {
      backgroundImage = FileImage(imageFile);
    } else if (imageUrl != null && imageUrl.isNotEmpty) {
      backgroundImage = NetworkImage(imageUrl);
    }
    final String displayId = membershipId?.toString().padLeft(4, '0') ?? '';

    Widget buildInfoTile({required String label, required String value}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: TextStyle(color: secondaryTextColor, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(color: primaryTextColor, fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      );
    }

    return Card(
      elevation: 8,
      shadowColor: Colors.grey.withOpacity(0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Container(
        height: 300,
        color: cardBackgroundColor,
        child: Stack(
          children: [
            Positioned(right: -90, bottom: -90, child: Icon(Icons.shield_outlined, size: 220, color: primaryTextColor.withOpacity(0.05))),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset('assets/unnamed.png', height: 40, errorBuilder: (c, e, s) => const Text("AMD CLUB", style: TextStyle(color: primaryTextColor, fontSize: 20, fontWeight: FontWeight.bold))),
                      if (membershipId != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text("MEMBERSHIP ID", style: TextStyle(color: secondaryTextColor, fontSize: 10)),
                            Text(displayId, style: const TextStyle(color: primaryTextColor, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                          ],
                        ),
                    ],
                  ),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: primaryColor,
                        child: CircleAvatar(
                          radius: 28,
                          backgroundImage: backgroundImage,
                          backgroundColor: Colors.white,
                          child: backgroundImage == null ? const Icon(Icons.person, size: 30, color: primaryTextColor) : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: primaryTextColor, fontSize: 20, fontWeight: FontWeight.bold)),
                            if (email != null) Text(email, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: secondaryTextColor, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 2.5,
                    children: [
                      buildInfoTile(label: 'Age', value: age?.toString() ?? 'N/A'),
                      buildInfoTile(label: 'Gender', value: gender ?? 'N/A'),
                      buildInfoTile(label: 'Blood Grp', value: bloodGroup ?? 'N/A'),
                      buildInfoTile(label: 'City', value: city ?? 'N/A'),
                      buildInfoTile(label: 'State', value: state ?? 'N/A'),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(Icons.event_available_outlined, color: secondaryTextColor, size: 16),
                      const SizedBox(width: 8),
                      Text("Valid Upto: $expiryDate", style: const TextStyle(color: primaryTextColor, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveMembershipView() {
    final details = _activeMembershipDetails;
    if (details == null) {
      return const Center(child: Text("Could not load membership details."));
    }
    DateTime expiry = DateTime.parse(details['validity_date']);
    String formattedCardExpiry = DateFormat('dd MMM yyyy').format(expiry);
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text("Welcome Back!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primaryColor)),
          const SizedBox(height: 16),
          Text("You already have an active AMD Club membership.", textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey[700])),
          const SizedBox(height: 32),
          buildMembershipCard(
              membershipId: details['membership_id'],
              name: details['name'] ?? 'N/A',
              expiryDate: formattedCardExpiry,
              age: details['age'],
              gender: details['gender'],
              bloodGroup: details['blood_group'],
              city: details['city'],
              state: details['state'],
              email: details['email'],
              imageUrl: details['profile_image_url']),
          const Spacer(),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(backgroundColor: primaryColor, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15), textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            child: const Text("Go Back"),
          ),
        ],
      ),
    );
  }

  Widget buildStep1Form() {
    return Column(
      key: const ValueKey('step1'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildSectionHeader("Your Personal Details"),
        GestureDetector(
          onTap: pickImage,
          child: Stack(alignment: Alignment.bottomRight, children: [
            CircleAvatar(radius: 55, backgroundColor: Colors.grey.shade300, backgroundImage: profileImage != null ? FileImage(profileImage!) : null, child: profileImage == null ? const Icon(Icons.person, size: 50, color: Colors.white) : null),
            Container(padding: const EdgeInsets.all(6), decoration: const BoxDecoration(color: primaryColor, shape: BoxShape.circle), child: const Icon(Icons.edit, size: 20, color: Colors.white)),
          ]),
        ),
        const SizedBox(height: 10),
        const Text("Tap to upload profile photo", style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 24),
        buildField("Full Name", nameController, isReadOnly: true),
        // MODIFICATION START: Added custom validator for age
        buildField(
          "Age",
          ageController,
          type: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Age is required';
            }
            final age = int.tryParse(value);
            if (age == null) {
              return 'Please enter a valid number';
            }
            if (age < 1 || age > 99) {
              return 'Age must be between 1 and 99';
            }
            return null; // Return null if the input is valid
          },
        ),
        // MODIFICATION END
        buildDropdown<String>("Gender", selectedGender, genders, (val) => setState(() => selectedGender = val)),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: IntlPhoneField(
            controller: phoneController,
            decoration: InputDecoration(
              labelText: 'Phone Number',
              filled: true,
              fillColor: fullPhoneNumber.isNotEmpty ? Colors.grey.shade200 : Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: primaryColor, width: 2)),
            ),
            initialCountryCode: 'IN',
            onChanged: (phone) {
              fullPhoneNumber = phone.completeNumber;
            },
            validator: (phone) {
              if (fullPhoneNumber.isEmpty && (phone == null || phone.number.isEmpty)) {
                return 'Phone number is required';
              }
              return null;
            },
            readOnly: fullPhoneNumber.isNotEmpty,
          ),
        ),
        buildField("Email", emailController, type: TextInputType.emailAddress, validator: (val) => !(val?.contains('@') ?? false) ? 'Enter a valid email' : null, isReadOnly: true),
        buildDropdown<String>(
          "State",
          _selectedState,
          _statesAndCities.keys.toList()..sort(),
              (newValue) {
            if (newValue == null) return;
            setState(() {
              _selectedState = newValue;
              _selectedCity = null;
              _citiesForSelectedState = _statesAndCities[newValue] ?? [];
            });
          },
        ),
        buildDropdown<String>(
          "City",
          _selectedCity,
          _citiesForSelectedState,
              (newValue) {
            if (newValue == null) return;
            setState(() => _selectedCity = newValue);
          },
          isEnabled: _selectedState != null,
        ),
        // MODIFICATION START: Added input formatters for pincode
        buildField(
          "Pincode",
          pincodeController,
          type: TextInputType.number,
          validator: (val) => (val?.length != 6) ? 'Enter a valid 6-digit pincode' : null,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
        ),
        // MODIFICATION END
        buildField("Weight (in kg)", weightController, type: TextInputType.number, isRequired: false),
        buildDropdown<String>("Blood Group", selectedBloodGroup, bloodGroups, (val) => setState(() => selectedBloodGroup = val), isRequired: false),
      ],
    );
  }

  Widget buildStep2Review() {
    final String displayDate = _expiryDateTime != null ? DateFormat('dd MMM yyyy').format(_expiryDateTime!) : 'N/A';

    return Column(
      key: const ValueKey('step2'),
      children: [
        _buildSectionHeader("Review & Select Plan"),
        buildMembershipCard(
            name: nameController.text.isNotEmpty ? nameController.text : "Full Name",
            expiryDate: displayDate,
            age: int.tryParse(ageController.text),
            gender: selectedGender,
            bloodGroup: selectedBloodGroup,
            city: _selectedCity ?? "N/A",
            state: _selectedState ?? "N/A",
            email: emailController.text,
            imageFile: profileImage),
        const SizedBox(height: 32),
        const Text("Select Your Membership Plan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87)),
        const SizedBox(height: 8),
        if (_planPrices.isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(20.0), child: Text("Membership plans could not be loaded.")))
        else
          buildDropdown<String>("Membership Plan", selectedPlan, _planPrices.keys.toList(), (val) {
            if (val != null) {
              setState(() => selectedPlan = val);
              _calculateAndSetExpiryDate(val);
            }
          }),
        const SizedBox(height: 16),
        if (selectedPlan != null && _planPrices[selectedPlan] != null)
          Text("Amount: ₹${_planPrices[selectedPlan]}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
      ],
    );
  }

  Widget buildDropdown<T>(String label, T? value, List<T> items, ValueChanged<T?> onChanged, {bool isRequired = true, bool isEnabled = true}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<T>(
        value: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: isEnabled ? Colors.white : Colors.grey.shade200,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: primaryColor, width: 2)),
          disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
        ),
        items: items.map((item) => DropdownMenuItem<T>(value: item, child: Text(item.toString()))).toList(),
        onChanged: isEnabled ? onChanged : null,
        validator: isRequired ? (val) => val == null ? '$label is required' : null : null,
      ),
    );
  }

  Future<void> _loadUserDataAndPrefillForm() async {
    final prefs = await SharedPreferences.getInstance();
    final userName = prefs.getString('userName');
    final userEmail = prefs.getString('userEmail');
    final userPhone = prefs.getString('userPhone');
    if (mounted) {
      setState(() {
        if (userName != null) nameController.text = userName;
        if (userEmail != null) emailController.text = userEmail;
        if (userPhone != null) fullPhoneNumber = userPhone;
      });
    }
  }

  void _calculateAndSetExpiryDate(String plan) {
    final now = DateTime.now();
    int monthsToAdd;
    switch (plan) {
      case '1 Month': monthsToAdd = 1; break;
      case '3 Months': monthsToAdd = 3; break;
      case '6 Months': monthsToAdd = 6; break;
      case '12 Months': monthsToAdd = 12; break;
      default: monthsToAdd = 0;
    }
    if (monthsToAdd > 0) {
      setState(() => _expiryDateTime = DateTime(now.year, now.month + monthsToAdd, now.day));
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) => submitForm(response.paymentId!);
  void _handlePaymentError(PaymentFailureResponse response) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Payment Failed: ${response.message}'), backgroundColor: Colors.red));
      setState(() => _isLoading = false);
    }
  }
  void _handleExternalWallet(ExternalWalletResponse response) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('External Wallet: ${response.walletName}'), backgroundColor: Colors.blue));
    }
  }

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked != null) setState(() => profileImage = File(picked.path));
  }

  // --- MODIFICATION: PAYMENT FLOW DISABLED HERE ---
  void goNext() {
    if (_currentStep == 0 && profileImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please upload a profile picture to continue.'), backgroundColor: Colors.orange));
      return;
    }
    if (_formKey.currentState!.validate()) {
      if (_currentStep < 1) {
        setState(() => _currentStep++);
      } else {

        initiatePayment(); // This line is commented out.

        // Show a message to the user instead.
      }
    }
  }

  void goBack() {
    if (_currentStep > 0) setState(() => _currentStep--);
  }

  @override
  Widget build(BuildContext context) {
    String appBarTitle;
    if (_membershipStatus == 'active') {
      appBarTitle = "Your AMD Club Membership";
    } else if (_membershipStatus == 'inactive') {
      appBarTitle = _currentStep == 0 ? "Join AMD Club - Step 1 of 2" : "Review & Pay - Step 2 of 2";
    } else {
      appBarTitle = "Checking Status...";
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(appBarTitle),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        systemOverlayStyle: const SystemUiOverlayStyle(statusBarColor: primaryColor, statusBarIconBrightness: Brightness.light),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isCheckingStatus) {
      return const Center(child: CircularProgressIndicator(color: primaryColor));
    }
    if (_membershipStatus == 'active') {
      return _buildActiveMembershipView();
    }
    return Container(
      decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.white, Colors.grey.shade100], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _buildStepIndicator(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: _currentStep == 0 ? buildStep1Form() : buildStep2Review()),
              ),
            ),
            _buildBottomNavBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      color: Colors.white,
      child: Row(
        children: [
          _indicatorCircle("1", true),
          _indicatorLine(_currentStep >= 1),
          _indicatorCircle("2", _currentStep >= 1),
        ],
      ),
    );
  }

  Widget _indicatorCircle(String number, bool isActive) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: isActive ? primaryColor : Colors.grey.shade300, shape: BoxShape.circle),
      child: Text(number, style: TextStyle(color: isActive ? Colors.white : Colors.grey.shade600, fontWeight: FontWeight.bold)),
    );
  }

  Widget _indicatorLine(bool isActive) {
    return Expanded(
      child: Container(height: 4, color: isActive ? primaryColor : Colors.grey.shade300),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20, top: 10),
      child: Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryColor)),
    );
  }

  // MODIFICATION START: Added inputFormatters parameter
  Widget buildField(String label, TextEditingController controller, {TextInputType type = TextInputType.text, String? Function(String?)? validator, bool isRequired = true, bool isReadOnly = false, List<TextInputFormatter>? inputFormatters}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        readOnly: isReadOnly,
        inputFormatters: inputFormatters, // Using the new parameter here
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: isReadOnly ? Colors.grey.shade200 : Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: primaryColor, width: 2)),
        ),
        validator: isRequired ? (validator ?? (val) => (val?.isEmpty ?? true) ? '$label is required' : null) : null,
      ),
    );
  }
  // MODIFICATION END

  Widget _buildBottomNavBar() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5))]),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentStep > 0)
            OutlinedButton(onPressed: _isLoading ? null : goBack, style: OutlinedButton.styleFrom(foregroundColor: primaryColor, side: const BorderSide(color: primaryColor), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)), child: const Text("Back"))
          else
            const SizedBox(),
          const Spacer(),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : goNext,
            style: ElevatedButton.styleFrom(
              backgroundColor: _currentStep == 1 ? Colors.green[600] : primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)) : Icon(_currentStep == 1 ? Icons.payment : Icons.arrow_forward_ios, size: 18),
            label: Text(_isLoading ? "Processing..." : (_currentStep == 1 ? "Proceed to Pay" : "Next")),
          ),
        ],
      ),
    );
  }
}