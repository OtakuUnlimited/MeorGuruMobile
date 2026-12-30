import 'package:flutter/material.dart';
import '../../../backend/services/content_services.dart';
import '../../components/guru/service_details_card.dart';
import '../../components/guru/professional_profile_card.dart';
import '../../components/guru/location_details_block.dart';
import '../../components/nav_bar/top_nav_bar.dart';
import '../../components/nav_bar/bottom_nav_bar.dart';
import 'package:share_plus/share_plus.dart';
import '../../components/utils/skeleton_box.dart';

class GuruProfileScreen extends StatefulWidget {
  final String slug;

  const GuruProfileScreen({
    super.key,
    required this.slug,
  });

  @override
  State<GuruProfileScreen> createState() => _GuruProfileScreenState();
}

class _GuruProfileScreenState extends State<GuruProfileScreen> {
  final ContentService _contentService = ContentService();

  bool _loading = true;
  Map<String, dynamic>? guru;

  @override
  void initState() {
    super.initState();
    _loadGuru();
  }

  Future<void> _loadGuru() async {
    try {
      final response =
          await _contentService.fetchGuruDetails(widget.slug);

      print(response);

      setState(() {
        guru = Map<String, dynamic>.from(response['data'][0]);
        _loading = false;
      });
    } catch (e) {
      print(e);

      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _shareGuruProfile(
  BuildContext buttonContext,
) async {
  if (guru == null) return;

  final firstName =
      guru!['first_name']?.toString().trim() ??
      '';

  final middleName =
      guru!['middle_name']?.toString().trim() ??
      '';

  final lastName =
      guru!['last_name']?.toString().trim() ??
      '';

  final fullName = [
    firstName,
    middleName,
    lastName,
  ].where((name) => name.isNotEmpty).join(' ');

  final guruSlug =
      guru!['slug']?.toString().trim().isNotEmpty ==
              true
          ? guru!['slug'].toString().trim()
          : widget.slug;

  final encodedSlug =
      Uri.encodeComponent(guruSlug);

  // Change /guru/ if the website uses
  // a different route for guru profiles.
  final shareUrl =
      'https://meroguru.com/guru/$encodedSlug';

  final renderBox =
      buttonContext.findRenderObject()
          as RenderBox?;

  try {
    await SharePlus.instance.share(
      ShareParams(
        title: fullName.isNotEmpty
            ? fullName
            : 'Mero Guru Profile',
        subject: fullName.isNotEmpty
            ? 'View $fullName on Mero Guru'
            : 'View this Guru on Mero Guru',
        text: fullName.isNotEmpty
            ? 'View $fullName on Mero Guru:\n$shareUrl'
            : 'View this Guru profile on Mero Guru:\n$shareUrl',
        sharePositionOrigin: renderBox != null
            ? renderBox.localToGlobal(
                  Offset.zero,
                ) &
                renderBox.size
            : null,
      ),
    );
  } catch (error) {
    debugPrint(
      'GURU SHARE ERROR: $error',
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to share this profile.',
            style: TextStyle(
              color: Colors.white,
            ),
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

Widget _buildSectionCardSkeleton({double height = 132}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9FA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFECEEF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(width: 140, height: 16, borderRadius: 6),
          const SizedBox(height: 12),
          const SkeletonBox(height: 13, borderRadius: 6),
          const SizedBox(height: 8),
          SkeletonBox(height: height - 64, borderRadius: 10),
        ],
      ),
    );
  }

  Widget _buildGuruProfileSkeleton() {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: SkeletonBox(
              width: 140,
              height: 140,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(height: 14),
          const Center(
            child: SkeletonBox(width: 210, height: 28, borderRadius: 8),
          ),
          const SizedBox(height: 8),
          const Center(
            child: SkeletonBox(width: 185, height: 14, borderRadius: 6),
          ),
          const SizedBox(height: 24),
          const SkeletonBox(width: 82, height: 12, borderRadius: 6),
          const SizedBox(height: 10),
          const SkeletonBox(height: 13, borderRadius: 6),
          const SizedBox(height: 6),
          const SkeletonBox(height: 13, borderRadius: 6),
          const SizedBox(height: 6),
          const SkeletonBox(width: 240, height: 13, borderRadius: 6),
          const SizedBox(height: 24),
          _buildSectionCardSkeleton(height: 136),
          const SizedBox(height: 20),
          _buildSectionCardSkeleton(height: 118),
          const SizedBox(height: 20),
          _buildSectionCardSkeleton(height: 136),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFB34200),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 140, height: 22, borderRadius: 6),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      SkeletonBox(width: 36, height: 36, shape: BoxShape.circle),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SkeletonBox(width: 90, height: 10, borderRadius: 4),
                            SizedBox(height: 6),
                            SkeletonBox(width: 150, height: 16, borderRadius: 6),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      SkeletonBox(width: 36, height: 36, shape: BoxShape.circle),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SkeletonBox(width: 95, height: 10, borderRadius: 4),
                            SizedBox(height: 6),
                            SkeletonBox(width: 185, height: 16, borderRadius: 6),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: const CustomTopNavBar(
          title: "Mero Guru",
          style: NavBarStyle.BrandedLight,
          showBack: true,
          showProfile: true,
        ),
        body: _buildGuruProfileSkeleton(),
        bottomNavigationBar: const CustomBottomNavBar(
          activeIndex: 4,
        ),
      );
    }

    if (guru == null) {
      return const Scaffold(
        body: Center(
          child: Text("Guru not found"),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomTopNavBar(
        title: "Mero Guru",
        style: NavBarStyle.BrandedLight,
        showBack: true,
        showProfile: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: NetworkImage(
                          guru!['avatar'] ??
                              'https://via.placeholder.com/150',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 4,
                    child: Builder(
                      builder: (shareButtonContext) {
                        return Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: InkWell(
                            customBorder:
                                const CircleBorder(),
                            onTap: () {
                              _shareGuruProfile(
                                shareButtonContext,
                              );
                            },
                            child: SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(
                                Icons.share_outlined,
                                size: 18,
                                color:
                                    Colors.amber.shade900,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 12),

            Center(
              child: Text(
                "${guru!['first_name']} "
                "${guru!['middle_name'] ?? ''} "
                "${guru!['last_name']}",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                  height: 1.1,
                ),
              ),
            ),

            const SizedBox(height: 4),

            Center(
              child: Text(
                '"Preserving Tradition, Inspiring Faith"',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.amber.shade900,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              "ABOUT ME",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.5,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              guru!['about_us'] ?? "No description available.",
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade800,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 24),

            ServiceDetailsCard(
              guru: guru!,
            ),

            const SizedBox(height: 20),

            LocationDetailsBlock(
              guru: guru!,
            ),

            const SizedBox(height: 20),

            ProfessionalProfileCard(
              guru: guru!,
            ),

            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFB34200),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Get in Touch",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Icon(
                        Icons.help_outline,
                        color: Colors.white.withValues(alpha: .8),
                      )
                    ],
                  ),

                  const SizedBox(height: 16),

                  _buildContactRow(
                    Icons.phone_outlined,
                    "PHONE NUMBER",
                    "+${guru!['country_code']} ${guru!['phone']}",
                  ),

                  const SizedBox(height: 12),

                  _buildContactRow(
                    Icons.mail_outline,
                    "EMAIL ADDRESS",
                    guru!['email'] ?? "-",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(
        activeIndex: 4,
      ),
    );
  }

  Widget _buildContactRow(
    IconData icon,
    String label,
    String text,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white.withValues(alpha: .2),
            child: Icon(
              icon,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  color: Colors.white.withValues(alpha: .6),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}