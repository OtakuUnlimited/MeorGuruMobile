import 'package:flutter/material.dart';

import '../../../backend/services/content_services.dart';
import '../../../constants.dart';
import '../../pages/guru/guru_profile_screen.dart';
import '../utils/app_image.dart'; // Adjust path to your AppImage widget
import '../utils/skeleton_box.dart';

class VerifiedGuruSection extends StatefulWidget {
  const VerifiedGuruSection({super.key});

  @override
  State<VerifiedGuruSection> createState() => _VerifiedGuruSectionState();
}

class _VerifiedGuruSectionState extends State<VerifiedGuruSection> {
  late final Future<List<dynamic>> _gurusFuture;

  @override
  void initState() {
    super.initState();
    _gurusFuture = ContentService().fetchAllGurus();
  }


  Widget _buildGuruSkeleton({
    required bool isWide,
    required double cardWidth,
    required double avatarDiameter,
    required double horizontalGap,
    required double textBlockHeight,
    required double sectionHeight,
  }) {
    return SizedBox(
      height: sectionHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: isWide ? 24 : 16),
        itemCount: isWide ? 6 : 4,
        itemBuilder: (context, index) {
          return Container(
            width: cardWidth,
            margin: EdgeInsets.only(right: horizontalGap),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SkeletonBox(
                  width: avatarDiameter,
                  height: avatarDiameter,
                  shape: BoxShape.circle,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: textBlockHeight + 2,
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 82, height: 12, borderRadius: 5),
                      SizedBox(height: 5),
                      SkeletonBox(width: 60, height: 11, borderRadius: 5),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isWide = screenWidth >= 600;

    final double cardWidth = isWide
        ? (screenWidth * 0.16).clamp(120.0, 165.0)
        : (screenWidth * 0.30).clamp(104.0, 140.0);
    final double avatarRadius = (cardWidth * 0.37).clamp(38.0, 52.0);
    final double avatarDiameter = avatarRadius * 2;
    final double horizontalGap = isWide ? 18.0 : 14.0;
    final double fontSize = screenWidth < 360 ? 12.0 : (isWide ? 14.5 : 13.5);
    const double lineHeight = 1.25;
    final double textBlockHeight = fontSize * lineHeight * 2;

    // Enough room for avatar + gap + full 2 lines of text + vertical breathing room
    final double sectionHeight = avatarDiameter + 10 + textBlockHeight + 12;

    return FutureBuilder<List<dynamic>>(
      future: _gurusFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildGuruSkeleton(
            isWide: isWide,
            cardWidth: cardWidth,
            avatarDiameter: avatarDiameter,
            horizontalGap: horizontalGap,
            textBlockHeight: textBlockHeight,
            sectionHeight: sectionHeight,
          );
        }

        if (snapshot.hasError) {
          return SizedBox(
            height: sectionHeight,
            child: const Center(
              child: Text(
                "Failed to load gurus",
                style: TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return SizedBox(
            height: sectionHeight,
            child: const Center(
              child: Text("No gurus found"),
            ),
          );
        }

        final gurus = snapshot.data!;
        final displayCount = gurus.length > 10 ? 11 : gurus.length;

        return SizedBox(
          height: sectionHeight,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: isWide ? 24 : 16),
            itemCount: displayCount,
            itemBuilder: (context, index) {
              // SEE MORE CARD
              if (gurus.length > 10 && index == 10) {
                return GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/guru');
                  },
                  child: Container(
                    width: cardWidth,
                    margin: EdgeInsets.only(right: horizontalGap),
                    decoration: BoxDecoration(
                      color: AppColors.orangeMain.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.orangeMain),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: avatarRadius * 0.55,
                          color: AppColors.orangeMain,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "See More",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.orangeMain,
                            fontSize: fontSize,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final guru = gurus[index];
              final String imageUrl = guru['avatar']?.toString() ?? '';
              final String fullName = [
                guru['first_name'],
                guru['middle_name'],
                guru['last_name'],
              ]
                  .where((e) => e != null && e.toString().trim().isNotEmpty)
                  .join(' ');

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GuruProfileScreen(slug: guru['slug']),
                    ),
                  );
                },
                child: Container(
                  width: cardWidth,
                  margin: EdgeInsets.only(right: horizontalGap),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: avatarDiameter,
                        height: avatarDiameter,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey.shade200,
                          border: Border.all(
                            color: AppColors.orangeMain.withValues(alpha: 0.25),
                            width: 1.5,
                          ),
                        ),
                        child: ClipOval(
                          child: imageUrl.isNotEmpty
                              ? AppImage(
                                  imageUrl: imageUrl,
                                  width: avatarDiameter,
                                  height: avatarDiameter,
                                  fit: BoxFit.cover,
                                  fallback: Icon(
                                    Icons.person,
                                    size: avatarRadius,
                                    color: Colors.grey,
                                  ),
                                )
                              : Icon(
                                  Icons.person,
                                  size: avatarRadius,
                                  color: Colors.grey,
                                ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: textBlockHeight + 2,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Text(
                            fullName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.maroonRed,
                              fontWeight: FontWeight.bold,
                              fontSize: fontSize,
                              height: lineHeight,
                            ),
                          ),
                        ),
                      ),
                    ],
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
