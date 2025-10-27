import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:askmydok/model/campaign_model.dart';
import 'package:askmydok/festival_details_page.dart';

// NEW: Import the reusable widget
import 'package:askmydok/model/campaign_card.dart';

const Color kGradientStartColor = Color(0xFF6A11CB);
const Color kGradientEndColor = Color(0xFF2575FC);
const Color kBackgroundColor = Color(0xFFF4F7FF);
const Color kTextColor = Color(0xFF333333);

class FestivePage extends StatefulWidget {
  const FestivePage({super.key});

  @override
  State<FestivePage> createState() => _FestivePageState();
}

class _FestivePageState extends State<FestivePage> {
  bool _isLoading = true;
  String? _error;
  List<Campaign> _campaigns = [];

  @override
  void initState() {
    super.initState();
    _fetchFestivals();
  }

  Future<void> _fetchFestivals() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final url =
    Uri.parse("https://receptionist.askmydok.com/app_backend/get_festivals.php");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _campaigns = data.map((json) => Campaign.fromJson(json)).toList();
            _isLoading = false;
          });
        }
      } else {
        throw Exception('Failed to load festivals from the server.');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst("Exception: ", "");
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.festival_rounded, size: 60, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text("No festivals scheduled yet",
              style: GoogleFonts.lato(fontSize: 18, color: Colors.grey[600])),
          const SizedBox(height: 8),
          Text("Check back soon for upcoming events!",
              style: GoogleFonts.lato(fontSize: 14, color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
        child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              "Error: $_error",
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            )));
  }

  Widget _buildCampaignList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _campaigns.length,
      itemBuilder: (context, index) {
        final campaign = _campaigns[index];
        return GestureDetector(
          onTap: () {
            // Navigation remains the same, but FestivalDetailsPage will handle payment
            Navigator.push(context,
                MaterialPageRoute(builder: (context) => FestivalDetailsPage(campaign: campaign)));
          },
          child: CampaignCard(campaign: campaign),
        );
      },
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return _buildErrorState();
    }
    if (_campaigns.isEmpty) {
      return _buildEmptyState();
    }
    return _buildCampaignList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: Text('Our Festivals',
            style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
            onPressed: () => Navigator.pop(context)),
        flexibleSpace: Container(
            decoration: const BoxDecoration(
                gradient: LinearGradient(
                    colors: [kGradientStartColor, kGradientEndColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight))),
      ),
      body: _buildBody(),
    );
  }
}