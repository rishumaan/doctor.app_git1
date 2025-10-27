import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:askmydok/home_page.dart'; // Ensure this path is correct
import 'package:intl_phone_field/intl_phone_field.dart'; // <-- NEW: Import the package

class PatientProfileFormPage extends StatefulWidget {
  final bool isEditing;
  const PatientProfileFormPage({super.key, this.isEditing = false});

  @override
  State<PatientProfileFormPage> createState() => _PatientProfileFormPageState();
}

class _PatientProfileFormPageState extends State<PatientProfileFormPage> {
  final _formKey = GlobalKey<FormState>();

  File? _profileImage;
  final picker = ImagePicker();
  bool _isLoading = false;
  late Future<void> _loadDataFuture;

  Map<String, List<dynamic>> _stateCityMap = {};
  List<String> _states = [];
  List<String> _cities = [];
  String? _selectedState;
  String? _selectedCity;

  // --- MODIFIED: Controllers are still used for the number part of IntlPhoneField ---
  final _phoneController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  // --- NEW: Variables to store the complete phone number with country code ---
  String? _fullPhoneNumber;
  String? _fullEmergencyPhoneNumber;
  // --- END MODIFICATION ---

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _emailController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _conditionsController = TextEditingController();
  final _medicationsController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyRelationController = TextEditingController();

  String? _gender;
  final List<String> _genderOptions = ['Male', 'Female', 'Other'];
  String? _bloodGroup;
  final List<String> _bloodGroupOptions = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  String? _existingImageUrl;

  final String _fetchUrl = 'https://receptionist.askmydok.com/app_backend/get_patient_profile.php';
  final String _updateUrl = 'https://receptionist.askmydok.com/app_backend/update_patient_profile.php';

  @override
  void initState() {
    super.initState();
    _loadDataFuture = _initializeData();
  }

  Future<void> _initializeData() async {
    await _loadStateCityData();
    if (widget.isEditing) {
      await _fetchAndSetProfileData();
    } else {
      await _prefillBasicUserData();
    }
  }

  Future<void> _loadStateCityData() async {
    final String response = await rootBundle.loadString('assets/state_cities.json');
    final Map<String, dynamic> data = json.decode(response);
    _stateCityMap = data.map((key, value) => MapEntry(key, List<String>.from(value)));
    _states = _stateCityMap.keys.toList()..sort();
    setState(() {});
  }

  Future<void> _fetchAndSetProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');
    if (userId == null) throw Exception('User not logged in.');

    final response = await http.post(Uri.parse(_fetchUrl), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'userId': userId}));
    if (response.statusCode == 200) {
      final decodedResponse = jsonDecode(response.body);
      if (decodedResponse['status'] == 'success' && decodedResponse['data'] != null) {
        final data = decodedResponse['data'];
        setState(() {
          _nameController.text = data['name'] ?? '';
          _emailController.text = data['email'] ?? '';
          _ageController.text = data['age']?.toString() ?? '';

          // --- MODIFIED: Populate phone fields correctly for IntlPhoneField ---
          final String fetchedPhone = data['phone'] ?? '';
          if (fetchedPhone.isNotEmpty) {
            _fullPhoneNumber = fetchedPhone;
            // Note: This is a simplification. A more robust solution would parse the
            // country code and national number, but for a known prefix like "+91",
            // replacing it works for setting the initial UI value.
            _phoneController.text = fetchedPhone.startsWith('+91')
                ? fetchedPhone.substring(3)
                : fetchedPhone;
          }

          final String fetchedEmergencyPhone = data['emergency_phone'] ?? '';
          if (fetchedEmergencyPhone.isNotEmpty) {
            _fullEmergencyPhoneNumber = fetchedEmergencyPhone;
            _emergencyPhoneController.text = fetchedEmergencyPhone.startsWith('+91')
                ? fetchedEmergencyPhone.substring(3)
                : fetchedEmergencyPhone;
          }
          // --- END MODIFICATION ---

          final fetchedState = data['state'];
          if (fetchedState != null && _states.contains(fetchedState)) {
            _selectedState = fetchedState;
            _cities = List<String>.from(_stateCityMap[fetchedState] ?? []);
            final fetchedCity = data['city'];
            if(fetchedCity != null && _cities.contains(fetchedCity)) {
              _selectedCity = fetchedCity;
            }
          }

          _weightController.text = data['weight'] ?? '';
          _heightController.text = data['height'] ?? '';
          _allergiesController.text = data['allergies'] ?? '';
          _conditionsController.text = data['conditions'] ?? '';
          _medicationsController.text = data['medications'] ?? '';
          _emergencyNameController.text = data['emergency_name'] ?? '';
          _emergencyRelationController.text = data['emergency_relation'] ?? '';

          final fetchedGender = data['gender'];
          _gender = _genderOptions.contains(fetchedGender) ? fetchedGender : null;
          final fetchedBloodGroup = data['blood_group'];
          _bloodGroup = _bloodGroupOptions.contains(fetchedBloodGroup) ? fetchedBloodGroup : null;
          _existingImageUrl = data['profile_image_url'];
        });
      } else { throw Exception('Could not find existing profile data.'); }
    } else { throw Exception('Failed to load profile data to edit.'); }
  }


  Future<void> _prefillBasicUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nameController.text = prefs.getString('userName') ?? '';
      _emailController.text = prefs.getString('userEmail') ?? '';
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _allergiesController.dispose();
    _conditionsController.dispose();
    _medicationsController.dispose();
    _emergencyNameController.dispose();
    _emergencyRelationController.dispose();
    _emergencyPhoneController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) setState(() { _profileImage = File(picked.path); _existingImageUrl = null; });
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId');
      if (userId == null) throw Exception('User ID not found.');

      final request = http.MultipartRequest('POST', Uri.parse(_updateUrl));
      request.fields['user_id'] = userId.toString();
      request.fields['name'] = _nameController.text;
      request.fields['email'] = _emailController.text;
      request.fields['age'] = _ageController.text;
      request.fields['gender'] = _gender ?? '';
      request.fields['blood_group'] = _bloodGroup ?? '';
      request.fields['weight'] = _weightController.text;
      request.fields['height'] = _heightController.text;

      // --- MODIFIED: Use the full phone number variables for submission ---
      if (_fullPhoneNumber != null && _fullPhoneNumber!.isNotEmpty) {
        request.fields['phone'] = _fullPhoneNumber!;
      }
      if (_fullEmergencyPhoneNumber != null && _fullEmergencyPhoneNumber!.isNotEmpty) {
        request.fields['emergency_phone'] = _fullEmergencyPhoneNumber!;
      }
      // --- END MODIFICATION ---

      request.fields['state'] = _selectedState ?? '';
      request.fields['city'] = _selectedCity ?? '';
      request.fields['allergies'] = _allergiesController.text;
      request.fields['conditions'] = _conditionsController.text;
      request.fields['medications'] = _medicationsController.text;
      request.fields['emergency_name'] = _emergencyNameController.text;
      request.fields['emergency_relation'] = _emergencyRelationController.text;

      if (_profileImage != null) {
        request.files.add(await http.MultipartFile.fromPath('profile_image', _profileImage!.path));
      }

      final response = await http.Response.fromStream(await request.send());
      final jsonResponse = jsonDecode(response.body);

      if (!mounted) return;
      if (response.statusCode == 200 && jsonResponse['status'] == 'success') {
        _showSnackBar('Profile saved successfully!', isError: false);
        await Future.delayed(const Duration(milliseconds: 500));
        if (!mounted) return;

        if (widget.isEditing) {
          Navigator.of(context).pop(true);
        } else {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const HomePage()),
                (Route<dynamic> route) => false,
          );
        }
      } else {
        _showSnackBar('Server Error: ${jsonResponse['message']}', isError: true);
      }
    } catch (e) {
      _showSnackBar('An error occurred: $e', isError: true);
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if(!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: isError ? Colors.redAccent : Colors.green));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Profile' : 'Complete Your Profile'),
        automaticallyImplyLeading: widget.isEditing,
      ),
      body: FutureBuilder(
        future: _loadDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error loading data: ${snapshot.error}"));
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildImagePicker(), const SizedBox(height: 24),

                    _buildSectionHeader("Personal Information"),
                    _buildInput('Full Name', _nameController),
                    _buildInput('Email', _emailController, enabled: false),
                    _buildInput('Age', _ageController, keyboard: TextInputType.number),
                    _buildDropdown('Gender', _genderOptions, _gender, (val) => setState(() => _gender = val)),

                    // --- MODIFIED: Replaced _buildInput with IntlPhoneField widget ---
                    _buildPhoneInput('Phone Number', _phoneController, (phone) {
                      _fullPhoneNumber = phone.completeNumber;
                    }),
                    // --- END MODIFICATION ---

                    _buildDropdown('State', _states, _selectedState, (newState) {
                      setState(() {
                        _selectedState = newState;
                        _selectedCity = null;
                        _cities = List<String>.from(_stateCityMap[newState] ?? []);
                      });
                    }),
                    _buildDropdown('City', _cities, _selectedCity, (newCity) {
                      setState(() => _selectedCity = newCity);
                    }, hint: 'Select a state first', isRequired: true),

                    _buildSectionHeader("Medical Information"),
                    _buildDropdown('Blood Group', _bloodGroupOptions, _bloodGroup, (val) => setState(() => _bloodGroup = val), isRequired: false),
                    _buildInput('Weight (kg)', _weightController, keyboard: TextInputType.number),
                    _buildInput('Height (cm)', _heightController, keyboard: TextInputType.number, isRequired: false),
                    _buildInput('Allergies (optional)', _allergiesController, isRequired: false, maxLines: 2),
                    _buildInput('Chronic Conditions (optional)', _conditionsController, isRequired: false, maxLines: 2),
                    _buildInput('Current Medications (optional)', _medicationsController, isRequired: false, maxLines: 2),

                    const SizedBox(height: 30),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveProfile,
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Text(widget.isEditing ? 'Save Changes' : 'Save & Continue', style: const TextStyle(fontSize: 18)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // --- NEW: A dedicated helper widget for phone fields ---
  Widget _buildPhoneInput(String label, TextEditingController controller, Function(dynamic) onChanged, {bool isRequired = true}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: IntlPhoneField(
        controller: controller,
        decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))
        ),
        initialCountryCode: 'IN', // Default to India
        onChanged: onChanged,
        validator: (phone) {
          if (isRequired && (phone == null || phone.number.isEmpty)) {
            return 'This field is required';
          }
          return null;
        },
      ),
    );
  }
  // --- END NEW WIDGET ---

  Widget _buildInput(String label, TextEditingController controller, {TextInputType keyboard = TextInputType.text, int maxLines = 1, bool isRequired = true, bool enabled = true}) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: TextFormField(
            controller: controller,
            keyboardType: keyboard,
            maxLines: maxLines,
            enabled: enabled,
            decoration: InputDecoration(
                labelText: label,
                filled: !enabled,
                fillColor: Colors.grey[200],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))
            ),
            validator: (value) => isRequired && (value == null || value.isEmpty) ? 'This field is required' : null
        )
    );
  }

  Widget _buildSectionHeader(String title) => Padding(padding: const EdgeInsets.only(top: 24.0, bottom: 8.0), child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)));
  Widget _buildImagePicker() => Center(child: GestureDetector(onTap: _pickImage, child: Stack(children: [CircleAvatar(radius: 55, backgroundColor: Colors.grey.shade300, backgroundImage: _profileImage != null ? FileImage(_profileImage!) : (_existingImageUrl != null && _existingImageUrl!.isNotEmpty ? NetworkImage(_existingImageUrl!) : null) as ImageProvider?, child: _profileImage == null && (_existingImageUrl == null || _existingImageUrl!.isEmpty) ? const Icon(Icons.camera_alt, size: 35, color: Colors.grey) : null), const Positioned(bottom: 0, right: 0, child: CircleAvatar(radius: 18, backgroundColor: Colors.blue, child: Icon(Icons.edit, size: 20, color: Colors.white)))])));
  Widget _buildDropdown(String label, List<String> items, String? value, Function(String?) onChanged, {bool isRequired = true, String? hint}) => Padding(padding: const EdgeInsets.symmetric(vertical: 8.0), child: DropdownButtonFormField<String>(value: value, hint: Text(hint ?? 'Select $label'), items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(), decoration: InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), onChanged: items.isEmpty ? null : onChanged, validator: (val) => isRequired && val == null ? 'Please select an option' : null));
}