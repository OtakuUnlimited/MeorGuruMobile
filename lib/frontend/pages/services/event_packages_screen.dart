import 'package:flutter/material.dart';
import '../../components/service/event_package_card.dart';
import '../../../backend/services/content_services.dart';
import '../../../routes/app_routes.dart';
import '../../components/nav_bar/top_nav_bar.dart';
import '../../components/nav_bar/bottom_nav_bar.dart';
import '../../../constants.dart';
import '../../components/utils/section_skeletons.dart';
import '../../components/utils/skeleton_box.dart';

class EventPackagesScreen extends StatefulWidget {
  const EventPackagesScreen({super.key});

  @override
  State<EventPackagesScreen> createState() =>
      _EventPackagesScreenState();
}

class _EventPackagesScreenState
    extends State<EventPackagesScreen> {
  final ContentService _contentService = ContentService();

  bool _loading = true;

  List<Map<String, dynamic>> _packages = [];

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    try {
      final packages =
          await _contentService.fetchEvents();

      print("===== EVENT PACKAGES =====");
      print(packages);

      setState(() {
        _packages = packages;
        _loading = false;
      });
    } catch (e) {
      print(e);

      setState(() {
        _loading = false;
      });
    }
  }

  int _resolveColumns(double availableWidth) {
    final int cols = (availableWidth / 175.0).floor();
    return cols.clamp(2, 4);
  }

  Widget _buildEventPackagesSkeleton(
    double screenWidth,
    bool isWide,
    double horizontalPadding,
    double headingSize,
  ) {
    final int columns =
        _resolveColumns(screenWidth - (horizontalPadding * 2));
    final double spacing = isWide ? 18.0 : 14.0;
    final double aspectRatio = columns >= 3 ? 0.58 : 0.50;
    final int expectedCount =
        _packages.isNotEmpty ? _packages.length : columns * 2;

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
            width: isWide ? 320 : 240,
            height: headingSize * 1.8,
            borderRadius: 8,
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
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
            contentLength: expectedCount,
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
    final double headingSize = isWide ? 34.0 : 28.0;
    final double subtitleSize = isWide ? 14.5 : 13.0;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: const CustomTopNavBar(
        title: 'Mero Guru',
        showBack: true,
        style: NavBarStyle.BrandedLight,
      ),
      body: _loading
          ? _buildEventPackagesSkeleton(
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
                children: [
                  const Text(
                    'List of Event\nPackages',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFA6400),
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 12,
                    ),
                    child: Text(
                      'Discover our diamond, platinum, and gold tiers, meticulously curated to transform your milestones into legendary celebrations.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                        height: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  _packages.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.only(
                            top: 40,
                          ),
                          child: Text(
                            "No event packages found.",
                          ),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final int columns =
                                _resolveColumns(constraints.maxWidth);
                            final double spacing = isWide ? 18.0 : 14.0;
                            final double mainAxisExtent =
                                columns >= 3 ? 460 : 540;

                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _packages.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                crossAxisSpacing: spacing,
                                mainAxisSpacing: spacing,
                                mainAxisExtent: mainAxisExtent,
                              ),

                          itemBuilder:
                              (context, index) {
                                final services = _packages[index];
                            return EventPackageCard(
                              package:
                                  _packages[index],
                              onBookNow: () {
                               Navigator.pushNamed(
                                context,
                                AppRoutes.eventPackagesDetail,
                                arguments: services['slug'],
                              );
                              },
                            );
                          },
                            );
                          },
                        ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            bottomNavigationBar: const CustomBottomNavBar(
        activeIndex: 3,
      ),
    );
  }
}