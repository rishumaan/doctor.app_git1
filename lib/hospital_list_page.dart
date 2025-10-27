// lib/hospital_list_page.dart

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:askmydok/model/hospital_model.dart';
import 'package:askmydok/doctors_list_page.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HospitalListPage extends StatefulWidget {
  final String? specialtyFilter;

  const HospitalListPage({super.key, this.specialtyFilter});

  @override
  State<HospitalListPage> createState() => _HospitalsListPageState();
}

class _HospitalsListPageState extends State<HospitalListPage> {
  static const String _kSelectedCityKey = 'selected_city';
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  bool _isLoading = true;
  bool _isHospitalLoading = false;
  String? _error;

  List<String> _allCities = [];
  String? _selectedCity;
  List<Hospital> _allHospitals = [];
  List<Hospital> _filteredHospitals = [];

  // START: MODIFICATION 1 - Request tracker to prevent race conditions
  int _hospitalRequestTracker = 0;
  // END: MODIFICATION 1

  final String _getCitiesApiUrl = "https://receptionist.askmydok.com/app_backend/get_all_cities.php";
  final String _getHospitalsApiUrl = "https://receptionist.askmydok.com/app_backend/get_hospitals_for_patient.php";

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _searchController.addListener(_filterHospitals);
    _searchFocusNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCity = prefs.getString(_kSelectedCityKey);

      await _fetchCities();
      if (!mounted) return;

      String? cityToLoad = savedCity != null && _allCities.contains(savedCity)
          ? savedCity
          : _allCities.isNotEmpty ? _allCities.first : null;

      if (cityToLoad != null) {
        // No need to call setState here, _fetchHospitalsForCity will handle it
        await _onCityChanged(cityToLoad, isInitialLoad: true);
      }
    } catch (e) {
      if (mounted) setState(() { _error = "Error loading initial data: ${e.toString().replaceFirst("Exception: ", "")}"; });
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  Future<void> _fetchCities() async {
    try {
      final response = await http.get(Uri.parse(_getCitiesApiUrl)).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        if (mounted) {
          _allCities = List<String>.from(jsonDecode(response.body));
        }
      } else {
        throw Exception('Failed to load cities. Status code: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('The request to get cities timed out. Please check your connection.');
    } catch (e) {
      // Rethrow to be caught by the calling function
      rethrow;
    }
  }

  // START: MODIFICATION 2 - Refactored city change logic into its own method
  Future<void> _onCityChanged(String city, {bool isInitialLoad = false}) async {
    if (!isInitialLoad) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kSelectedCityKey, city);
    }
    setState(() {
      _selectedCity = city;
      _searchController.clear(); // Clear search on city change
    });
    // Fetch hospitals for the newly selected city
    await _fetchHospitalsForCity(city);
  }
  // END: MODIFICATION 2

  // START: MODIFICATION 3 - The robust hospital fetching method
  Future<void> _fetchHospitalsForCity(String city) async {
    // 1. Increment tracker and get a unique ID for this specific request
    final int requestAttemptId = ++_hospitalRequestTracker;

    setState(() {
      _isHospitalLoading = true;
      _error = null;
      _allHospitals.clear();
      _filteredHospitals.clear();
    });

    try {
      final uri = Uri.parse(_getHospitalsApiUrl);
      final queryParameters = {'city': city};
      if (widget.specialtyFilter != null && widget.specialtyFilter!.isNotEmpty) {
        queryParameters['specialty'] = widget.specialtyFilter!;
      }
      final urlWithParams = uri.replace(queryParameters: queryParameters);

      final response = await http.get(urlWithParams).timeout(const Duration(seconds: 20));

      // 2. After request completes, check if it's still the latest one.
      // If not, a new city was selected, so we discard this result.
      if (requestAttemptId != _hospitalRequestTracker || !mounted) {
        return; // Ignore stale request
      }

      if (response.statusCode == 200) {
        // More robust JSON parsing
        try {
          final List<dynamic> data = jsonDecode(response.body);
          _allHospitals = data.map((json) => Hospital.fromJson(json)).toList();
          _filterHospitals(); // Apply current search query
        } on FormatException {
          // This catches errors if the server returns malformed JSON (e.g., a raw PHP error message)
          throw Exception("Received an invalid response from the server.");
        }
      } else {
        // Try to parse a specific error message from the backend, otherwise show a generic one.
        String errorMessage = 'Failed to load hospitals. Status code: ${response.statusCode}';
        try {
          final errorBody = jsonDecode(response.body);
          if(errorBody['error'] != null) {
            errorMessage = errorBody['error'];
          }
        } catch (_) {
          // Could not parse JSON, use the generic message. The response body might be HTML/text.
        }
        throw Exception(errorMessage);
      }
    } on TimeoutException {
      if (requestAttemptId == _hospitalRequestTracker && mounted) {
        setState(() => _error = "The request timed out. Please try again.");
      }
    } catch (e) {
      if (requestAttemptId == _hospitalRequestTracker && mounted) {
        setState(() { _error = e.toString().replaceFirst("Exception: ", ""); });
      }
    } finally {
      if (requestAttemptId == _hospitalRequestTracker && mounted) {
        setState(() { _isHospitalLoading = false; });
      }
    }
  }
  // END: MODIFICATION 3

  void _filterHospitals() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredHospitals = _allHospitals.where((hospital) {
        return hospital.hospitalName.toLowerCase().contains(query);
      }).toList();
    });
  }

  void _showCitySelectionSheet() {
    if (_allCities.isEmpty) return;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text("Select a City", style: Theme.of(context).textTheme.titleLarge),
            ),
            const Divider(height: 1),
            LimitedBox(
              maxHeight: MediaQuery.of(context).size.height * 0.5,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _allCities.length,
                itemBuilder: (context, index) {
                  final city = _allCities[index];
                  return ListTile(
                    title: Text(city),
                    onTap: () {
                      Navigator.pop(context);
                      if (_selectedCity != city) {
                        _onCityChanged(city);
                      }
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(widget.specialtyFilter != null
            ? "${widget.specialtyFilter}"
            : _selectedCity ?? "Find a Hospital"),
        backgroundColor: const Color(0xFF193C8D),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.location_on_outlined),
            tooltip: "Change City",
            onPressed: _isLoading ? null : _showCitySelectionSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            color: Colors.white,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  decoration: InputDecoration(
                    hintText: '', // Hint is now handled by the animation
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(30.0), borderSide: BorderSide.none),
                    filled: true,
                    fillColor: Colors.grey[200],
                  ),
                ),
                if (_searchController.text.isEmpty && !_searchFocusNode.hasFocus)
                  IgnorePointer(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 48.0),
                      child: AnimatedTextKit(
                        animatedTexts: [
                          _buildAnimatedText('Search in ${_selectedCity ?? "..."}'),
                          _buildAnimatedText('e.g., "City Hospital"'),
                        ],
                        isRepeatingAnimation: true,
                        repeatForever: true,
                        pause: const Duration(seconds: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  TypewriterAnimatedText _buildAnimatedText(String text) {
    return TypewriterAnimatedText(
      text,
      textStyle: TextStyle(
        color: Colors.grey.shade600,
        fontSize: 16.0,
      ),
      speed: const Duration(milliseconds: 100),
      cursor: '|',
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    // Error is now handled inside the loading/empty states
    if (_isHospitalLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
          child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 16), textAlign: TextAlign.center),
                ],
              )));
    }

    if (_filteredHospitals.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            _searchController.text.isNotEmpty
                ? "No hospitals found for your search."
                : widget.specialtyFilter != null
                ? "No hospitals in $_selectedCity for the selected specialty."
                : "No hospitals listed in $_selectedCity yet.",
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _filteredHospitals.length,
      itemBuilder: (context, index) {
        final hospital = _filteredHospitals[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          child: ListTile(
            leading: const Icon(Icons.local_hospital, color: Color(0xFF193C8D), size: 40),
            title: Text(hospital.hospitalName, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(hospital.city),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DoctorsListPage(
                    hospitalId: hospital.id,
                    hospitalName: hospital.hospitalName,
                    hospitalCity: hospital.city,
                    specialtyFilter: widget.specialtyFilter,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}