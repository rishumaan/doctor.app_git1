import 'dart:convert';
import 'package:flutter/foundation.dart'; // <-- ADDED THIS IMPORT
import 'package:http/http.dart' as http;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:askmydok/hospital_list_page.dart';
import 'package:askmydok/hair_skin_specialist_page.dart';
import 'package:askmydok/women_health_page.dart';
import 'package:askmydok/dental_care.dart';
import 'package:askmydok/child_specialist_page.dart';
import 'package:askmydok/ent_page.dart';
import 'package:askmydok/mental_wellness_page.dart';
import 'package:askmydok/more.dart';
import 'package:askmydok/home_drawer.dart';
import 'package:askmydok/ask_question_page.dart';
import 'package:askmydok/join_amd_club.dart';
import 'package:askmydok/general_physician_page.dart';
import 'package:askmydok/read_tq.dart';
import 'package:askmydok/festive_page.dart';
import 'package:askmydok/doctor_full_profile_page.dart';
import 'package:askmydok/all_answers_page.dart';
import 'package:askmydok/all_blogs_page.dart';

// --- Constants ---
const kGradientStartColor = Color(0xFF173D9E);
const kGradientEndColor = Color(0xFF1146CB);
const kAccentColor = Color.fromARGB(255, 74, 233, 197);
const kBackgroundColor = Color(0xFFF4F7FF);
const kTextColor = Color(0xFF333333);
const kSubtleTextColor = Color(0xFF666666);
const kDefaultPadding = 16.0;
const kBorderColor = Color(0xFFE8E8E8);

class DoctorBlog {
  final int doctorId;
  final String title;
  final String content;
  final String doctorName;
  final String? specialty;
  final String? hospitalName;
  final String? city;
  final String? imageUrl;

  DoctorBlog({
    required this.doctorId,
    required this.title,
    required this.content,
    required this.doctorName,
    this.specialty,
    this.hospitalName,
    this.city,
    this.imageUrl,
  });

  factory DoctorBlog.fromJson(Map<String, dynamic> json) {
    return DoctorBlog(
      doctorId: int.tryParse(json['doctor_id'].toString()) ?? 0,
      title: json['title'] ?? 'No Title',
      content: json['content'] ?? 'No Content',
      doctorName: json['doctor_name'] ?? 'Anonymous',
      specialty: json['specialty'],
      hospitalName: json['hospital_name'],
      city: json['city'],
      imageUrl: json['image_url'],
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late final List<Map<String, dynamic>> _headerBannerData;
  List<Map<String, dynamic>>? _fetchedQaData;
  List<DoctorBlog>? _fetchedBlogs;

  @override
  void initState() {
    super.initState();
    _fetchAnsweredQuestions();
    _fetchBlogs();
    _headerBannerData = [
      {'image': 'assets/images/appointment_banner.png', 'title': 'Book an Appointment', 'description': 'Your Health, Your Schedule', 'page': () => HospitalListPage()},
      {'image': 'assets/images/join_amd_club.png', 'title': 'Join AMD Club', 'description': 'For Best Experience', 'page': () => JoinAmdClubPage()},
      {'image': 'assets/images/dental_care.png', 'title': 'Dental Care', 'description': 'Your Smile is Our Priority', 'page': () => const DentalCarePage()},
      {'image': 'assets/images/mental_wellness_banner.png', 'title': 'Mental Wellness', 'description': 'Reclaim Your Calm, Rebuild Your Strength', 'page': () => const MentalWellnessPage()}
    ];
  }

  Future<void> _launchMapsUrl(String location) async {
    final String query = Uri.encodeComponent(location);
    final Uri mapUri = Uri.parse("https://www.google.com/maps/search/?api=1&query=$query");
    try {
      if (await canLaunchUrl(mapUri)) {
        await launchUrl(mapUri);
      } else {
        throw 'Could not launch $mapUri';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open maps for "$location"')),
        );
      }
    }
  }

  Future<void> _fetchBlogs() async {
    final url = Uri.parse('https://receptionist.askmydok.com/app_backend/get_blogs.php');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> decodedResponse = json.decode(response.body);
        if (decodedResponse['status'] == 'success' && decodedResponse['data'] is List) {
          final List<dynamic> data = decodedResponse['data'];
          if (mounted) {
            setState(() {
              _fetchedBlogs = data.map((json) => DoctorBlog.fromJson(json)).toList();
            });
          }
        } else {
          throw Exception('Failed to load blogs: Invalid response format from server.');
        }
      } else {
        throw Exception('Failed to load blogs from server. Status code: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _fetchedBlogs = []);
      }
      // --- MODIFIED: The debugPrint call is now guarded ---
      if (kDebugMode) {
        debugPrint('Error fetching blogs: $e');
      }
    }
  }

  Future<void> _fetchAnsweredQuestions() async {
    final url = Uri.parse('https://receptionist.askmydok.com/app_backend/get_homepage_qna.php');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (mounted) setState(() => _fetchedQaData = List<Map<String, dynamic>>.from(data));
      } else { throw Exception('Failed to load questions from server.'); }
    } catch (e) {
      if (mounted) setState(() => _fetchedQaData = []);
      // --- MODIFIED: The debugPrint call is now guarded ---
      if (kDebugMode) {
        debugPrint('Error fetching questions: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: kBackgroundColor,
      drawer: const HomeDrawer(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGradientHeader(context),
            const SizedBox(height: kDefaultPadding),
            _SectionWidget(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPrimaryActions(context),
                  const SizedBox(height: kDefaultPadding),
                  _buildSectionHeader(title: "Find a Doctor by Specialities"),
                  const SizedBox(height: kDefaultPadding/4),
                  _buildHealthProblemsGrid(context),
                ],
              ),
            ),
            _buildDiseaseCarousel(),
            const SizedBox(height: kDefaultPadding),
            _SectionWidget(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(title: "Answers by Doctors", description: "Get answers to your health concerns"),
                  const SizedBox(height: kDefaultPadding),
                  _buildAnsweredQuestionsCarousel(),
                  const SizedBox(height: 8),
                  _buildReadTrendingQuestionsButton(context),
                  const SizedBox(height: kDefaultPadding),
                  _buildAskQuestionSection(context),
                ],
              ),
            ),
            const SizedBox(height: kDefaultPadding),
            _SectionWidget(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(title: "Blogs by your loved Doctors", icon: Icons.article_rounded),
                  const SizedBox(height: kDefaultPadding),
                  _buildBlogCarousel(),
                  const SizedBox(height: 8),
                  _buildReadMoreBlogsButton(context),
                ],
              ),
            ),
            const SizedBox(height: kDefaultPadding * 2),
            _buildVisionFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildReadMoreBlogsButton(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AllBlogsPage())),
        child: IntrinsicWidth(
          child: Column(
            children: [
              Text(
                'Read more blogs',
                style: GoogleFonts.lato(
                  fontWeight: FontWeight.bold,
                  color: kGradientEndColor,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 2),
              Container(height: 1.5, color: kGradientEndColor),
            ],
          ),
        ),
      ),
    );
  }

  // --- MODIFIED: Added onViewMore callback and a "Read more" button ---
  Widget _buildQnACard({
    required String question,
    required String answer,
    required String doctorName,
    required String doctorSpecialty,
    required String? hospitalName,
    required String? city,
    required VoidCallback onViewMore, // New parameter to handle tap
  }) {
    List<String> locationParts = [];
    if (hospitalName != null && hospitalName.isNotEmpty) { locationParts.add(hospitalName); }
    if (city != null && city.isNotEmpty) { locationParts.add(city); }
    String displayLocation = locationParts.join(', ');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
      padding: const EdgeInsets.all(kDefaultPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kBorderColor, width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.help_outline_rounded, color: kGradientEndColor, size: 24),
              const SizedBox(width: 8),
              Expanded(child: Text(question, maxLines: 2, overflow: TextOverflow.ellipsis, style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 15, color: kTextColor))),
            ],
          ),
          const Divider(height: 20, thickness: 1, color: kBorderColor),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.verified, color: Colors.blue, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(answer, maxLines: 2, overflow: TextOverflow.ellipsis, style: GoogleFonts.lato(fontSize: 14, color: kSubtleTextColor, height: 1.4))),
                  ],
                ),
                const SizedBox(height: 12),
                Text('   - Dr. $doctorName ($doctorSpecialty)', style: GoogleFonts.lato(fontSize: 12, fontWeight: FontWeight.bold, color: kTextColor)),
                if (displayLocation.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2.0),
                    child: Text('      $displayLocation', style: GoogleFonts.lato(fontSize: 12, color: kSubtleTextColor), overflow: TextOverflow.ellipsis),
                  ),
                const Spacer(),
                // --- MODIFIED: Added a dedicated button for navigation ---
                Align(
                  alignment: Alignment.bottomRight,
                  child: TextButton(
                    onPressed: onViewMore,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Read more', style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: kGradientEndColor)),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_ios, size: 14, color: kGradientEndColor),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- MODIFIED: Removed GestureDetector and use the new `onViewMore` parameter ---
  Widget _buildAnsweredQuestionsCarousel() {
    if (_fetchedQaData == null) return const SizedBox(height: 260, child: Center(child: CircularProgressIndicator()));
    if (_fetchedQaData!.isEmpty) return const SizedBox(height: 260, child: Center(child: Text("No answered questions yet.")));

    return CarouselSlider(
      options: CarouselOptions(height: 260, viewportFraction: 0.9, autoPlay: true, autoPlayInterval: const Duration(seconds: 5), enlargeCenterPage: true, enlargeFactor: 0.1),
      items: _fetchedQaData!.map((qa) {
        final questionId = int.tryParse(qa['question_id'].toString()) ?? 0;
        final hospitalName = qa['hospital_name'];
        final doctorName = qa['doctor_name'] ?? 'Dr. Anonymous';
        final doctorSpecialty = qa['doctor_specialty'] ?? 'Specialist';
        final question = qa['question_text'] ?? 'No question text';
        final answer = qa['answer_text'] ?? 'No answer provided';
        final city = qa['city'];

        return Builder(builder: (context) {
          // --- MODIFIED: The GestureDetector is removed from here. ---
          return _buildQnACard(
            question: question,
            answer: answer,
            doctorName: doctorName,
            doctorSpecialty: doctorSpecialty,
            hospitalName: hospitalName,
            city: city,
            // --- MODIFIED: Navigation logic is now passed to the button inside the card. ---
            onViewMore: () {
              if (questionId > 0) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QuestionAnswersPage(questionId: questionId, questionText: question),
                  ),
                );
              }
            },
          );
        });
      }).toList(),
    );
  }

  // --- MODIFIED: Added `onView` callback and a "Tap to view" button ---
  // --- MODIFIED: The entire card is now tappable, and the button is removed. ---
  Widget _blogCard({
    required DoctorBlog blog,
    required VoidCallback onView, // This callback is now triggered by the whole card.
  }) {
    List<String> locationParts = [];
    if (blog.hospitalName != null && blog.hospitalName!.isNotEmpty) {
      locationParts.add(blog.hospitalName!);
    }
    if (blog.city != null && blog.city!.isNotEmpty) {
      locationParts.add(blog.city!);
    }
    String displayLocation = locationParts.join(', ');

    String doctorInfo = "- Dr. ${blog.doctorName}";
    if (blog.specialty != null && blog.specialty!.isNotEmpty) {
      doctorInfo += " (${blog.specialty})";
    }

    // MODIFICATION: Added GestureDetector for tap functionality on the entire card.
    return GestureDetector(
      onTap: onView,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: kGradientStartColor,
          borderRadius: BorderRadius.circular(20),
          image: blog.imageUrl != null && blog.imageUrl!.isNotEmpty
              ? DecorationImage(
            image: NetworkImage(blog.imageUrl!),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.5), BlendMode.darken),
          )
              : null,
          gradient: blog.imageUrl == null || blog.imageUrl!.isEmpty
              ? const LinearGradient(colors: [kGradientStartColor, kGradientEndColor])
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(blog.title, style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 6),
              Text(blog.content, style: GoogleFonts.lato(fontSize: 13, color: Colors.white.withOpacity(0.9)), maxLines: 2, overflow: TextOverflow.ellipsis),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(doctorInfo, style: const TextStyle(color: Colors.white, fontStyle: FontStyle.italic), overflow: TextOverflow.ellipsis),
                        if (displayLocation.isNotEmpty)
                          Text("  $displayLocation", style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12), overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  // MODIFICATION: The "Tap to view" TextButton has been removed from here.
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFullBlogDialog(BuildContext context, DoctorBlog blog) {
    List<String> locationParts = [];
    if (blog.hospitalName != null && blog.hospitalName!.isNotEmpty) {
      locationParts.add(blog.hospitalName!);
    }
    if (blog.city != null && blog.city!.isNotEmpty) {
      locationParts.add(blog.city!);
    }
    String displayLocation = locationParts.join(', ');

    String doctorInfoText = 'Dr. ${blog.doctorName}';
    if (blog.specialty != null && blog.specialty!.isNotEmpty) {
      doctorInfoText += ' (${blog.specialty})';
    }

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(blog.title, style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 18, color: kTextColor)),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                if (blog.imageUrl != null && blog.imageUrl!.isNotEmpty) ...[
                  ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(blog.imageUrl!)),
                  const SizedBox(height: 16),
                ],
                Text(blog.content, style: GoogleFonts.lato(fontSize: 15, color: kSubtleTextColor, height: 1.5)),
                const Divider(height: 24, thickness: 1),
                InkWell(
                  onTap: () {
                    if (blog.doctorId > 0) {
                      Navigator.of(dialogContext).pop();
                      Navigator.push(context, MaterialPageRoute(builder: (context) => DoctorFullProfilePage(doctorId: blog.doctorId)));
                    }
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(8.0),
                    decoration: BoxDecoration(color: Colors.blue.withOpacity(0.05), borderRadius: BorderRadius.circular(8)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('- $doctorInfoText', style: GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.bold, color: kGradientStartColor)),
                        if (displayLocation.isNotEmpty) Text('   $displayLocation', style: GoogleFonts.lato(fontSize: 13, color: kSubtleTextColor)),
                        if (blog.doctorId > 0) ...[
                          const SizedBox(height: 4),
                          Text('Tap to view profile', style: GoogleFonts.lato(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue)),
                        ]
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Close', style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: kGradientEndColor)),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ],
        );
      },
    );
  }

  // --- MODIFIED: Removed GestureDetector and use the new `onView` parameter ---
  Widget _buildBlogCarousel() {
    if (_fetchedBlogs == null) return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
    if (_fetchedBlogs!.isEmpty) return const SizedBox(height: 200, child: Center(child: Text("No blogs available yet.")));

    return CarouselSlider(
      options: CarouselOptions(
        height: 200,
        viewportFraction: 0.9,
        autoPlay: true,
        autoPlayInterval: const Duration(seconds: 5),
        autoPlayAnimationDuration: const Duration(milliseconds: 800),
        enlargeCenterPage: true,
      ),
      items: _fetchedBlogs!.map((blog) {
        // --- MODIFIED: The GestureDetector is removed from here. ---
        return _blogCard(
          blog: blog,
          // --- MODIFIED: The tap logic is now passed to the button inside the card. ---
          onView: () => _showFullBlogDialog(context, blog),
        );
      }).toList(),
    );
  }

  // --- Other Widgets (No Changes) ---
  Widget _buildGradientHeader(BuildContext context) { final screenHeight = MediaQuery.of(context).size.height; return Stack( children: [ CarouselSlider( options: CarouselOptions( height: screenHeight * 0.3, viewportFraction: 1, autoPlay: true, autoPlayInterval: const Duration(milliseconds: 2500), autoPlayAnimationDuration: const Duration(milliseconds: 400), ), items: _headerBannerData.map((itemData) { return GestureDetector( onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => itemData['page']())), child: Container( width: MediaQuery.of(context).size.width, decoration: BoxDecoration( image: DecorationImage( image: AssetImage(itemData['image']), fit: BoxFit.cover, colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.4), BlendMode.darken), ), ), child: Padding( padding: const EdgeInsets.all(kDefaultPadding), child: Column( mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [ Text(itemData['title'], style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, shadows: [const Shadow(blurRadius: 2.0, color: Colors.black54)])), const SizedBox(height: 4), Text(itemData['description'], style: GoogleFonts.lato(color: Colors.white.withOpacity(0.9), fontSize: 13)), ], ), ), ), ); }).toList(), ), Positioned( top: MediaQuery.of(context).padding.top + 8, left: 16, right: 16, child: Row( mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [ IconButton(icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 30), onPressed: () => _scaffoldKey.currentState?.openDrawer()), IconButton(icon: const Icon(Icons.celebration_rounded, color: Colors.white, size: 30), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FestivePage()))), ], ), ), ], ); }
  Widget _buildPrimaryActions(BuildContext context) { return IntrinsicHeight( child: Row( crossAxisAlignment: CrossAxisAlignment.stretch, children: [ Expanded(child: _PrimaryActionButton(title: 'Book an Appointment', description: 'In-clinic Consultation', icon: Icons.event_available, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const HospitalListPage())))), const SizedBox(width: kDefaultPadding), Expanded(child: _PrimaryActionButton(title: 'Join AMD Club', description: 'Become a volunteer today', icon: Icons.workspace_premium_rounded, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => JoinAmdClubPage())))), ], ), ); }
  Widget _buildHealthProblemsGrid(BuildContext context) { final List<Map<String, dynamic>> gridItems = [ {"label": "General", "icon": Icons.person_search_rounded, "page": () => const GeneralPhysicianPage()}, {"label": "Skin", "icon": Icons.face_retouching_natural_rounded, "page": () => const HairSkinSpecialistPage()}, {"label": "Women", "icon": Icons.pregnant_woman_rounded, "page": () => const WomenHealthPage()}, {"label": "Dental", "icon": Icons.sentiment_very_satisfied_rounded, "page": () => const DentalCarePage()}, {"label": "Child", "icon": Icons.child_care_rounded, "page": () => const ChildSpecialtyPage()}, {"label": "ENT", "icon": Icons.hearing_rounded, "page": () => const ENTPage()}, {"label": "Mental", "icon": Icons.psychology_alt_rounded, "page": () => const MentalWellnessPage()}, {"label": "More", "icon": Icons.apps_rounded, "page": () => const MorePage()}, ]; return GridView.builder( physics: const NeverScrollableScrollPhysics(), shrinkWrap: true, gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent( maxCrossAxisExtent: 100.0, crossAxisSpacing: 12.0, mainAxisSpacing: 12.0, childAspectRatio: 0.9, ), itemCount: gridItems.length, itemBuilder: (context, index) { final item = gridItems[index]; return _SpecialtyGridTile(label: item['label'], icon: item['icon'], onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => item['page']()))); }, ); }
  CarouselSlider _buildDiseaseCarousel() { final List<Map<String, dynamic>> _diseaseData = [ { 'name': "Dengue", 'points': ["Fever, headache, muscle pains", "Transmitted by Aedes mosquito", "Tap to learn more from our doctors."], }, { 'name': "Diabetes (Sugar)", 'points': ["High blood sugar levels", "Frequent urination, increased thirst", "Tap to consult a specialist."], }, { 'name': "Cervical Cancer", 'points': ["Caused by HPV infection", "Regular screenings are crucial", "Tap to connect with a women's health expert."], }, { 'name': "Hypertension (High BP)", 'points': ["Often has no symptoms", "Can lead to heart/kidney disease", "Tap for a consultation."], }, ]; return CarouselSlider( options: CarouselOptions( height: 180, viewportFraction: 0.85, autoPlay: true, autoPlayInterval: const Duration(seconds: 5), autoPlayAnimationDuration: const Duration(milliseconds: 800), enlargeCenterPage: true, enlargeFactor: 0.2, ), items: _diseaseData.map((itemData) { return GestureDetector( onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MorePage())), child: _diseaseCard( diseaseName: itemData['name'], descriptionPoints: List<String>.from(itemData['points']), gradient: const LinearGradient(colors: [kGradientStartColor, kGradientEndColor]), darkText: false, ), ); }).toList(), ); }
  Widget _buildAskQuestionSection(BuildContext context) { return Padding(padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding), child: ElevatedButton(onPressed: () { Navigator.push(context, MaterialPageRoute(builder: (context) => const AskQuestionPage())); }, style: ElevatedButton.styleFrom(backgroundColor: kGradientEndColor.withOpacity(0.08), foregroundColor: kGradientEndColor, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: kGradientEndColor, width: 1.5),), padding: const EdgeInsets.symmetric(vertical: 16.0),), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.question_answer_outlined), const SizedBox(width: 8), Text('Ask a Free Question', style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold)),],),),); }
  Widget _buildReadTrendingQuestionsButton(BuildContext context) { return Center(child: TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DoctorQnA())), child: IntrinsicWidth(child: Column(children: [Text('Read trending questions', style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: kGradientEndColor, fontSize: 15)), const SizedBox(height: 2), Container(height: 1.5, color: kGradientEndColor),],),),),); }
  Widget _diseaseCard({required String diseaseName, required List<String> descriptionPoints, required Gradient gradient, required bool darkText ,}) { return Container(margin: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0), padding: const EdgeInsets.all(16), decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(20), border: Border(left: BorderSide(color: darkText ? kGradientEndColor : kAccentColor, width: 5,)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, spreadRadius: 1, offset: const Offset(0, 4))],), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(diseaseName, style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: darkText ? kTextColor : Colors.white),), const SizedBox(height: 12), ...descriptionPoints.map((point) => Padding(padding: const EdgeInsets.only(bottom: 6.0), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.info_outline, size: 16, color: darkText ? kGradientEndColor : kAccentColor), const SizedBox(width: 8), Expanded(child: Text(point, style: GoogleFonts.lato(fontSize: 12, color: darkText ? kTextColor : Colors.white),),),],),)),],),); }
  Widget _buildVisionFooter() { return Container(width: double.infinity, color: const Color(0xFF151B54), padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding * 1.5, vertical: kDefaultPadding * 2), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('AskMyDok', style: GoogleFonts.lato(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.5)), const SizedBox(height: 16), Text('Our mission is to improve lives by ensuring healthcare is easy to access, cost-effective, and focused on lasting well-being.', style: GoogleFonts.lato(color: Colors.white70, fontSize: 16, height: 1.5)), const SizedBox(height: 24), Row(children: [Text('Made with ', style: GoogleFonts.lato(color: Colors.white70)), const Icon(Icons.favorite, color: Colors.pinkAccent, size: 18), Text(' by AskMyDok', style: GoogleFonts.lato(color: Colors.white70)),],),],),); }
  Widget _buildSectionHeader({required String title, String? description, IconData? icon}) { return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [if (icon != null) ...[CircleAvatar(radius: 18, backgroundColor: kAccentColor.withOpacity(0.1), child: Icon(icon, color: kAccentColor, size: 20),), const SizedBox(width: 12),], Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: kTextColor)), if (description != null) ...[const SizedBox(height: 2), Text(description, style: GoogleFonts.lato(fontSize: 12, color: kSubtleTextColor)),]],),],); }
}
class _SectionWidget extends StatelessWidget {
  final Widget child;
  const _SectionWidget({required this.child});
  @override
  Widget build(BuildContext context) { return Container(width: double.infinity, color: Colors.white, margin: const EdgeInsets.only(bottom: kDefaultPadding), padding: const EdgeInsets.all(kDefaultPadding), child: child); }
}
class _PrimaryActionButton extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;
  const _PrimaryActionButton({required this.title, required this.description, required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(kDefaultPadding),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kBorderColor, width: 1),
          boxShadow: [BoxShadow(color: kGradientStartColor.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5))],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [kAccentColor.withOpacity(0.1), kAccentColor.withOpacity(0.3)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, size: 32, color: kAccentColor),
            ),
            const SizedBox(height: 12),
            Text(title, textAlign: TextAlign.center, style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 14, color: kTextColor)),
            const SizedBox(height: 4),
            Text(description, textAlign: TextAlign.center, style: GoogleFonts.lato(fontSize: 12, color: kSubtleTextColor), maxLines: 2),
          ],
        ),
      ),
    );
  }
}
class _SpecialtyGridTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _SpecialtyGridTile({required this.label, required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(color: kBackgroundColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30, color: kGradientEndColor), const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: GoogleFonts.lato(fontSize: 12, fontWeight: FontWeight.w600, color: kTextColor), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}