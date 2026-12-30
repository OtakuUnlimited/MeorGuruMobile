import 'package:flutter/material.dart';
import '../../../backend/services/content_services.dart';
import '../../components/nav_bar/top_nav_bar.dart';
import '../../components/nav_bar/bottom_nav_bar.dart';
import '../../components/service/service_vendor_card.dart';
import '../../components/utils/app_image.dart';
import '../../../routes/app_routes.dart';
import '../../../constants.dart';
import '../../components/utils/skeleton_box.dart';

class ServicesPageScreen extends StatefulWidget {
  final String slug;
  const ServicesPageScreen({super.key, required this.slug});

  @override
  State<ServicesPageScreen> createState() => _ServicesPageScreenState();
}

class _ServicesPageScreenState extends State<ServicesPageScreen> {
  final ContentService _contentService = ContentService();

  List<dynamic> categories = [];
  List<dynamic> services = [];

  String? selectedCategorySlug;
  String selectedCategoryTitle = '';

  bool isLoadingCategories = true;
  bool isLoadingServices = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  List<dynamic> _extractServicesList(dynamic response) {
    if (response == null) return [];
    if (response is List) return response;
    if (response is Map) {
      if (response['services'] is List) {
        return List<dynamic>.from(response['services'] as List);
      }
      final data = response['data'];
      if (data is List) {
        return List<dynamic>.from(data);
      }
      if (data is Map) {
        if (data['services'] is List) {
          return List<dynamic>.from(data['services'] as List);
        }
        if (data['data'] is List) {
          return List<dynamic>.from(data['data'] as List);
        }
      }
    }
    return [];
  }

  Future<void> _loadCategories() async {
    try {
      final data = await _contentService.getCachedCategories();

      if (data.isNotEmpty && mounted) {
        final matched = data.firstWhere(
          (c) =>
              widget.slug.isNotEmpty &&
              c['slug']?.toString() == widget.slug,
          orElse: () => data.first,
        );

        final initialSlug = matched['slug']?.toString() ?? '';
        final initialTitle = matched['title']?.toString() ?? '';

        setState(() {
          categories = data;
          selectedCategorySlug = initialSlug;
          selectedCategoryTitle = initialTitle;
        });

        if (initialSlug.isNotEmpty) {
          await _loadServices(initialSlug);
        }
      }
    } catch (e) {
      debugPrint('Category Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoadingCategories = false;
        });
      }
    }
  }

  Future<void> _loadServices(String slug) async {
    if (!mounted) return;
    setState(() {
      isLoadingServices = true;
    });

    try {
      final response = await _contentService.servicesDetails(slug);
      if (!mounted) return;
      final parsed = _extractServicesList(response);
      setState(() {
        services = parsed;
      });
    } catch (e) {
      debugPrint('Services Error: $e');
      if (!mounted) return;
      setState(() {
        services = [];
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoadingServices = false;
        });
      }
    }
  }

  /// 1 column on phones, 2 on medium tablets, max 3 on large screens
  int _resolveColumns(double availableWidth) {
    if (availableWidth >= 900) return 3;
    if (availableWidth >= 600) return 2;
    return 1;
  }

   Widget _buildCategoryStripSkeleton({
    required bool isWide,
    required double avatarDiameter,
    int contentLength = 5,
  }) {
    final int itemCount = contentLength < 1 ? 1 : contentLength;
    final double barSidePad = isWide ? 24.0 : 12.0;
    final double itemWidth = isWide ? 104.0 : 84.0;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: barSidePad),
      child: Row(
        children: List.generate(
          itemCount,
          (_) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: SizedBox(
              width: itemWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SkeletonBox(
                    width: avatarDiameter,
                    height: avatarDiameter,
                    shape: BoxShape.circle,
                  ),
                  const SizedBox(height: 6),
                  SkeletonBox(
                    width: itemWidth * 0.72,
                    height: isWide ? 12 : 11,
                    borderRadius: 6,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVendorCardSkeleton() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(
            height: 140,
            borderRadius: 12,
          ),
          SizedBox(height: 12),
          SkeletonBox(
            width: 180,
            height: 16,
            borderRadius: 6,
          ),
          SizedBox(height: 8),
          SkeletonBox(
            width: 120,
            height: 13,
            borderRadius: 6,
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SkeletonBox(height: 36, borderRadius: 10),
              ),
              SizedBox(width: 10),
              SkeletonBox(width: 96, height: 36, borderRadius: 10),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServicesSkeleton({
    required double horizontalPadding,
    required bool isWide,
    int contentLength = 3,
  }) {
    final int safeLength = contentLength < 1 ? 1 : contentLength;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final int columns = _resolveColumns(constraints.maxWidth);
          final double spacing = isWide ? 18.0 : 16.0;

          if (columns == 1) {
            return Column(
              children: List.generate(safeLength, (index) {
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == safeLength - 1 ? 0 : 16,
                  ),
                  child: _buildVendorCardSkeleton(),
                );
              }),
            );
          }

          final int rowCount = (safeLength / columns).ceil();

          return Column(
            children: List.generate(rowCount, (rowIndex) {
              final int startIndex = rowIndex * columns;

              return Padding(
                padding: EdgeInsets.only(
                  bottom: rowIndex == rowCount - 1 ? 0 : spacing,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(columns, (colIndex) {
                    final int itemIndex = startIndex + colIndex;

                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: colIndex == columns - 1 ? 0 : spacing,
                        ),
                        child: itemIndex < safeLength
                            ? _buildVendorCardSkeleton()
                            : const SizedBox.shrink(),
                      ),
                    );
                  }),
                ),
              );
            }),
          );
        },
      ),
    );
  }

  Widget _buildCategoryChip(
    Map<dynamic, dynamic> cat, {
    required bool isWide,
    required double avatarDiameter,
    required double itemWidth,
  }) {
    final String catSlug = cat['slug']?.toString() ?? '';
    final String catTitle = cat['title']?.toString() ?? '';
    final bool isCurrent = selectedCategorySlug == catSlug;

    return GestureDetector(
      onTap: () async {
        if (catSlug.isEmpty) return;
        setState(() {
          selectedCategorySlug = catSlug;
          selectedCategoryTitle = catTitle;
        });

        await _loadServices(catSlug);
      },
      child: SizedBox(
        width: itemWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: avatarDiameter,
              height: avatarDiameter,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCurrent
                    ? const Color(0xFFB33A0F)
                    : const Color(0xFFFFFFFF),
              ),
              padding: const EdgeInsets.all(10),
              child: ClipOval(
                child: AppImage(
                  imageUrl: cat['image']?.toString() ?? '',
                  width: avatarDiameter - 20,
                  height: avatarDiameter - 20,
                  fit: BoxFit.contain,
                  fallback: Icon(
                    Icons.category,
                    size: 22,
                    color: isCurrent ? Colors.white : Colors.grey,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              catTitle,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isWide ? 12 : 11,
                fontWeight: FontWeight.w600,
                color: isCurrent ? const Color(0xFFB33A0F) : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isWide = screenWidth >= 600;
    final double horizontalPadding = isWide ? 24.0 : 16.0;
    final double avatarDiameter = isWide ? 56.0 : 50.0;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: const CustomTopNavBar(
        title: 'Mero Guru',
        showMenu: true,
        style: NavBarStyle.BrandedLight,
      ),
      bottomNavigationBar: const CustomBottomNavBar(
        activeIndex: 3,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Categories
            Container(
              width: double.infinity,
              color: AppColors.bg,
              padding: EdgeInsets.symmetric(vertical: isWide ? 18 : 14),
              child: isLoadingCategories
                  ? _buildCategoryStripSkeleton(
                      isWide: isWide,
                      avatarDiameter: avatarDiameter,
                      contentLength: categories.isNotEmpty ? categories.length : 5,
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final double barSidePad = isWide ? 24.0 : 12.0;
                        final double usableWidth =
                            constraints.maxWidth - (barSidePad * 2);
                        final double baseItemWidth = isWide ? 104.0 : 84.0;
                        final double totalNeededWidth =
                            categories.length * baseItemWidth;

                        // On wide screens, stretch items across full width when they fit
                        if (isWide &&
                            categories.isNotEmpty &&
                            totalNeededWidth <= usableWidth) {
                          final double evenWidth =
                              usableWidth / categories.length;
                          return Padding(
                            padding:
                                EdgeInsets.symmetric(horizontal: barSidePad),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: categories.map((cat) {
                                final map = cat is Map
                                    ? cat
                                    : <dynamic, dynamic>{};
                                return _buildCategoryChip(
                                  map,
                                  isWide: isWide,
                                  avatarDiameter: avatarDiameter,
                                  itemWidth: evenWidth,
                                );
                              }).toList(),
                            ),
                          );
                        }

                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding:
                              EdgeInsets.symmetric(horizontal: barSidePad),
                          child: Row(
                            children: categories.map((cat) {
                              final map =
                                  cat is Map ? cat : <dynamic, dynamic>{};
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: _buildCategoryChip(
                                  map,
                                  isWide: isWide,
                                  avatarDiameter: avatarDiameter,
                                  itemWidth: baseItemWidth,
                                ),
                              );
                            }).toList(),
                          ),
                        );
                      },
                    ),
            ),

            const SizedBox(height: 20),

            // Header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedCategoryTitle.isEmpty
                              ? 'Services'
                              : selectedCategoryTitle,
                          style: TextStyle(
                            fontSize: isWide ? 26 : 22,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF212529),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Found ${services.length} professional providers',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: isWide ? 15 : 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.tune),
                    onPressed: () {},
                    color: Colors.black87,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Responsive Services List / Grid (max 3 per row)
            if (isLoadingServices)
              _buildServicesSkeleton(
                horizontalPadding: horizontalPadding,
                isWide: isWide,
                contentLength: services.isNotEmpty ? services.length : 3,
              )
            else if (services.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Text(
                    'No services found',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ),
              )
            else
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final int columns = _resolveColumns(constraints.maxWidth);
                    final double spacing = isWide ? 18.0 : 16.0;

                    if (columns == 1) {
                      return Column(
                        children: List.generate(services.length, (index) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: index == services.length - 1 ? 0 : 16,
                            ),
                            child: ServiceVendorCard(service: services[index]),
                          );
                        }),
                      );
                    }

                    final int rowCount = (services.length / columns).ceil();

                    return Column(
                      children: List.generate(rowCount, (rowIndex) {
                        final int startIndex = rowIndex * columns;

                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: rowIndex == rowCount - 1 ? 0 : spacing,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: List.generate(columns, (colIndex) {
                              final int itemIndex = startIndex + colIndex;

                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right:
                                        colIndex == columns - 1 ? 0 : spacing,
                                  ),
                                  child: itemIndex < services.length
                                      ? ServiceVendorCard(
                                          service: services[itemIndex],
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              );
                            }),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}   