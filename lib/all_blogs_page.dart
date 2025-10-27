import 'dart:convert';
import 'package:flutter/foundation.dart'; // <-- ADDED THIS IMPORT
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:askmydok/doctor_full_profile_page.dart';
import 'package:askmydok/home_page.dart'; // To access DoctorBlog model and constants

class AllBlogsPage extends StatefulWidget {
  const AllBlogsPage({super.key});

  @override
  State<AllBlogsPage> createState() => _AllBlogsPageState();
}

class _AllBlogsPageState extends State<AllBlogsPage> {
  List<DoctorBlog>? _allBlogs;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAllBlogs();
  }

  Future<void> _fetchAllBlogs() async {
    // --- MODIFIED: URL now points to the new PHP script ---
    final url = Uri.parse('https://receptionist.askmydok.com/app_backend/get_older_blogs.php');
    try {
      final response = await http.get(url);
      if (!mounted) return;

      if (response.statusCode == 200) {
        final Map<String, dynamic> decodedResponse = json.decode(response.body);
        if (decodedResponse['status'] == 'success' && decodedResponse['data'] is List) {
          final List<dynamic> data = decodedResponse['data'];
          setState(() {
            _allBlogs = data.map((json) => DoctorBlog.fromJson(json)).toList();
            _isLoading = false;
          });
        } else {
          throw Exception('Failed to load blogs: Invalid response format.');
        }
      } else {
        throw Exception('Failed to load blogs. Status code: ${response.statusCode}');
      }
    } catch (e) {
      // --- MODIFIED: The debugPrint call is now guarded ---
      if (kDebugMode) {
        debugPrint('Error fetching all blogs: $e');
      }
      if (mounted) {
        setState(() {
          _allBlogs = [];
          _isLoading = false;
        });
      }
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: Text('Health Blogs', style: GoogleFonts.lato(color: kTextColor)),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: kTextColor),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_allBlogs == null || _allBlogs!.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(kDefaultPadding),
          child: Text(
            'No older blogs available at the moment.',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(fontSize: 16, color: kSubtleTextColor),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(kDefaultPadding),
      itemCount: _allBlogs!.length,
      itemBuilder: (context, index) {
        final blog = _allBlogs![index];
        return _BlogListItem(
          blog: blog,
          onTap: () => _showFullBlogDialog(context, blog),
        );
      },
    );
  }
}

class _BlogListItem extends StatelessWidget {
  final DoctorBlog blog;
  final VoidCallback onTap;

  const _BlogListItem({required this.blog, required this.onTap});

  @override
  Widget build(BuildContext context) {
    String doctorInfo = "Dr. ${blog.doctorName}";
    if (blog.specialty != null && blog.specialty!.isNotEmpty) {
      doctorInfo += " (${blog.specialty})";
    }

    return Card(
      margin: const EdgeInsets.only(bottom: kDefaultPadding),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(kDefaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (blog.imageUrl != null && blog.imageUrl!.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    blog.imageUrl!,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.broken_image, size: 40, color: kSubtleTextColor),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(
                blog.title,
                style: GoogleFonts.lato(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: kTextColor,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                blog.content,
                style: GoogleFonts.lato(
                  fontSize: 14,
                  color: kSubtleTextColor,
                  height: 1.4,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      doctorInfo,
                      style: GoogleFonts.lato(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: kGradientStartColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    "Read More...",
                    style: GoogleFonts.lato(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: kGradientEndColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}