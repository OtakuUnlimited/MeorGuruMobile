import 'package:flutter/material.dart';
import '../../../backend/services/content_services.dart';
import '../../components/nav_bar/top_nav_bar.dart';
import '../../components/service/service_card.dart';
import '../../components/nav_bar/bottom_nav_bar.dart';
import '../../../routes/app_routes.dart';
import '../../../constants.dart';
import '../../components/utils/section_skeletons.dart';
import '../../components/utils/skeleton_box.dart';


class AstrologyScreen extends StatefulWidget {
  const AstrologyScreen({super.key});

  @override
  State<AstrologyScreen> createState() => _AstrologyScreenState();
}

class _AstrologyScreenState extends State<AstrologyScreen> {
  final ContentService _contentService = ContentService();

  bool isLoading = true;
  List<dynamic> astrologyServices = [];

  @override
  void initState() {
    super.initState();
    loadAstrologyServices();
  }

  Future<void> loadAstrologyServices() async {
    try {
      final data = await _contentService.fetchAstrologyServices();
      if (!mounted) return;
      setState(() {
        astrologyServices = data;
        isLoading = false;
      });
    } catch (e) {
      debugPrint(e.toString());
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
    }
  }

  /// Fits 2 columns on phones up to a maximum of 4 columns on wide screens
  int _resolveColumns(double availableWidth) {
    final int cols = (availableWidth / 175.0).floor();
    return cols.clamp(2, 4);
  }

  Widget _buildAstrologySkeleton(
    double screenWidth,
    bool isWide,
    double horizontalPadding,
    double headingSize,
  ) {
    final int columns =
        _resolveColumns(screenWidth - (horizontalPadding * 2));
    final double spacing = isWide ? 18.0 : 14.0;
    final double aspectRatio = columns >= 3 ? 0.78 : 0.72;

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SkeletonBox(
            width: isWide ? 300 : 230,
            height: headingSize,
            borderRadius: 8,
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                children: [
                  SkeletonBox(height: 13, borderRadius: 6),
                  SizedBox(height: 6),
                  SkeletonBox(width: 260, height: 13, borderRadius: 6),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ShopGridSkeleton(
            columns: columns,
            childAspectRatio: aspectRatio,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            contentLength: columns * 2,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isWide = screenWidth >= 600;
    final double horizontalPadding = isWide ? 24.0 : 16.0;
    final double headingSize = isWide ? 32.0 : 26.0;
    final double subtitleSize = isWide ? 14.5 : 13.0;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: const CustomTopNavBar(
        title: 'Mero Guru',
        showBack: true,
        style: NavBarStyle.BrandedLight,
      ),
      body: isLoading
          ? _buildAstrologySkeleton(
              screenWidth,
              isWide,
              horizontalPadding,
              headingSize,
            )
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Astrology Services',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: headingSize,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFA6400),
                      height: 1.2,
                    ),
                  ),

                  const SizedBox(height: 14),

                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        'Experience the divine from the comfort of your home. Our Astrology services bring sacred rituals, expert priests and spiritual blessings directly to you – wherever you are.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: subtitleSize,
                          color: Colors.grey.shade700,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final int columns = _resolveColumns(constraints.maxWidth);
                      final double spacing = isWide ? 18.0 : 14.0;
                      // Slightly taller aspect ratio on 2-col phones, balanced on 3-4 col tablets
                      final double aspectRatio = columns >= 3 ? 0.78 : 0.72;

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: astrologyServices.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: spacing,
                          mainAxisSpacing: spacing,
                          childAspectRatio: aspectRatio,
                        ),
                        itemBuilder: (context, index) {
                          final service = astrologyServices[index];

                          return ServiceCard(
                            devanagariTitle: service['nepali_title'] ?? '',
                            englishTitle: service['title'] ?? '',
                            price: "\$${service['price']}",
                            imageUrl: service['image'] ?? '',
                            onBookNow: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.astrologyDetail,
                                arguments: service['slug'],
                              );
                            },
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
      bottomNavigationBar: const CustomBottomNavBar(
        activeIndex: 3,
      ),
    );
  }
}