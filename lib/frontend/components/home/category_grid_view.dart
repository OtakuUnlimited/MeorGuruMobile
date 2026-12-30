import 'package:flutter/material.dart';
import '../../../constants.dart';
import '../../../backend/services/content_services.dart';
import '../../../routes/app_routes.dart';
import '../utils/app_image.dart';
import '../utils/section_skeletons.dart';

class CategoryGridView extends StatefulWidget {
  final int? crossAxisCount;
  final double? childAspectRatio;
  final bool shrinkWrap;
  final bool isCompact;
  final ScrollPhysics? physics;
  final void Function(Map<String, dynamic> category)? onCategoryTap;
    final int? contentLength;

  const CategoryGridView({
    super.key,
    this.crossAxisCount,
    this.childAspectRatio,
    this.shrinkWrap = true,
    this.isCompact = false,
    this.physics = const NeverScrollableScrollPhysics(),
    this.onCategoryTap,
    this.contentLength,
  });

  @override
  State<CategoryGridView> createState() => _CategoryGridViewState();
}

class _CategoryGridViewState extends State<CategoryGridView> {
  final ContentService _contentService = ContentService();

  List<dynamic> categories = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    categories = await _contentService.getCachedCategories();

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }

    try {
      final freshCategories = await _contentService.refreshCategories();
      if (!mounted) return;
      setState(() {
        categories = freshCategories;
      });
    } catch (e) {
      debugPrint("Category refresh failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isWide = screenWidth >= 600;
    final int columns = widget.crossAxisCount ?? (isWide ? 6 : 3);
    final double spacing = widget.isCompact ? 10.0 : (isWide ? 14.0 : 12.0);
    final double horizontalMargin = widget.isCompact ? 0.0 : (isWide ? 24.0 : 16.0);
    final double containerPadding = widget.isCompact ? 0.0 : (isWide ? 20.0 : 16.0);

    final double innerWidth =
        screenWidth - (horizontalMargin * 2) - (containerPadding * 2);
    final double tileWidth =
        ((innerWidth - (spacing * (columns - 1))) / columns).clamp(72.0, 180.0);

    final visibleCategories = categories.take(6).toList();
    final int rowCount = (visibleCategories.length / columns).ceil();

    final int skeletonCount =
        categories.isNotEmpty ? categories.length : (widget.contentLength ?? 6);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalMargin),
      padding: EdgeInsets.all(containerPadding),
      decoration: widget.isCompact
          ? null
          : BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: AppColors.borderGray.withValues(alpha: 0.4),
                width: 0.8,
              ),
            ),
      child: isLoading
          ? CategoryGridSkeleton(
              columns: columns,
              spacing: spacing,
              tileWidth: tileWidth,
              isCompact: widget.isCompact,
              contentLength: skeletonCount,
            )
          : visibleCategories.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text("Unable to load services at this time."),
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(rowCount, (rowIndex) {
                    final int startIndex = rowIndex * columns;

                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: rowIndex == rowCount - 1 ? 0 : spacing,
                      ),
                      child: Row(
                        children: List.generate(columns, (colIndex) {
                          final int itemIndex = startIndex + colIndex;

                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: colIndex == columns - 1 ? 0 : spacing,
                              ),
                              child: itemIndex < visibleCategories.length
                                  ? _buildCategoryItem(
                                      context,
                                      visibleCategories[itemIndex]
                                          as Map<String, dynamic>,
                                      tileWidth,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          );
                        }),
                      ),
                    );
                  }),
                ),
    );
  }

  Widget _buildCategoryItem(
    BuildContext context,
    Map<String, dynamic> category,
    double tileWidth,
  ) {
    final String imageUrl = category['image'] ?? '';
    final String title = category['title'] ?? '';
    final String slug = category['slug'] ?? '';

    final double circleSize = (tileWidth * 0.54).clamp(
      widget.isCompact ? 44.0 : 50.0,
      widget.isCompact ? 56.0 : 66.0,
    );
    final double iconPadding = (circleSize * 0.18).clamp(8.0, 12.0);
    final double fontSize = (tileWidth * 0.105).clamp(
      widget.isCompact ? 10.0 : 11.0,
      13.0,
    );
    final double tileHeight =
        circleSize + (widget.isCompact ? 6 : 8) + (fontSize * 1.25 * 2) + 20;

    return GestureDetector(
      onTap: () {
        if (widget.onCategoryTap != null) {
          widget.onCategoryTap!(category);
          return;
        }
        Navigator.pushNamed(
          context,
          AppRoutes.services,
          arguments: {
            'slug': slug,
            'title': title,
          },
        );
      },
      child: Container(
        height: tileHeight,
        padding: EdgeInsets.symmetric(
          horizontal: widget.isCompact ? 4 : 6,
          vertical: widget.isCompact ? 6 : 10,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.borderGray.withValues(alpha: 0.3),
            width: 0.6,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(iconPadding),
              height: circleSize,
              width: circleSize,
              decoration: BoxDecoration(
                color: AppColors.bg,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.orangeMain.withValues(alpha: 0.4),
                  width: 1,
                ),
              ),
              child: imageUrl.isNotEmpty
                  ? AppImage(
                      imageUrl: imageUrl,
                      width: circleSize - (iconPadding * 2),
                      height: circleSize - (iconPadding * 2),
                      fit: BoxFit.contain,
                      fallback: Icon(
                        Icons.category,
                        color: AppColors.orangeMain,
                        size: circleSize * 0.38,
                      ),
                    )
                  : Icon(
                      Icons.category,
                      color: AppColors.orangeMain,
                      size: circleSize * 0.38,
                    ),
            ),
            SizedBox(height: widget.isCompact ? 6 : 8),
            Flexible(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: fontSize,
                  color: Colors.black87,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}