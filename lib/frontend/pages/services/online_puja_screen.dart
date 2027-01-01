import 'package:flutter/material.dart';
import '../../../backend/services/content_services.dart';
import '../../components/nav_bar/top_nav_bar.dart';
import '../../components/service/service_card.dart';
import '../../components/nav_bar/bottom_nav_bar.dart';
import '../../../routes/app_routes.dart';
import '../../../constants.dart';
import '../../components/utils/section_skeletons.dart';
import '../../components/utils/skeleton_box.dart';

class OnlinePujaScreen extends StatefulWidget {
  const OnlinePujaScreen({super.key});

  @override
  State<OnlinePujaScreen> createState() => _OnlinePujaScreenState();
}

class _OnlinePujaScreenState extends State<OnlinePujaScreen> {
  final ContentService _contentService = ContentService();

  bool isLoading = true;
  List<dynamic> pujaServices = [];

  @override
  void initState() {
    super.initState();
    loadPujas();
  }

  Future<void> loadPujas() async {
    try {
      final data = await _contentService.fetchOnlinePujas();

      setState(() {
        pujaServices = data;
      });
    } catch (e) {
      debugPrint(e.toString());
    }

    setState(() {
      isLoading = false;
    });
  }

  int _resolveColumns(double availableWidth) {
    final int cols = (availableWidth / 175.0).floor();
    return cols.clamp(2, 4);
  }

  Widget _buildOnlinePujaSkeleton(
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
                  SkeletonBox(height: 24, borderRadius: 6),
                  SizedBox(height: 14),
                  SkeletonBox(width: 260, height: 24, borderRadius: 6),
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
          ? _buildOnlinePujaSkeleton(
              screenWidth,
              isWide,
              horizontalPadding,
              headingSize,
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'List of Online Puja\nServices',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFA6400),
                      height: 1.2,
                    ),
                  ),

                  const SizedBox(height: 14),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      'Experience the divine from the comfort of your home. Our online Puja services bring sacred rituals, expert priests and spiritual blessings directly to you - wherever you are.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                        height: 1.4,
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
                        itemCount: pujaServices.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: spacing,
                          mainAxisSpacing: spacing,
                          childAspectRatio: aspectRatio,
                        ),
                        itemBuilder: (context, index) {
                          final service = pujaServices[index];

                          return ServiceCard(
                            devanagariTitle: service['nepali_title'] ?? '',
                            englishTitle: service['title'] ?? '',
                            price: "\$${service['price']}",
                            imageUrl: service['image'] ?? '',
                            onBookNow: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.onlinePujaDetail,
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