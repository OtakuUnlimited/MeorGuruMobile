import 'package:flutter/material.dart';
import '../../constants.dart';
import '../../backend/services/content_services.dart';
import '../../routes/app_routes.dart';
import 'utils/app_image.dart'; // Adjust path to your AppImage widget

class CategoryGridView extends StatefulWidget {
  /// Optional override; when null, columns adjust automatically to available width
  final int? crossAxisCount;
  final double? childAspectRatio;
  final bool shrinkWrap;
  final bool isCompact;
  final ScrollPhysics? physics;
  final void Function(Map<String, dynamic> category)? onCategoryTap;

  const CategoryGridView({
    super.key,
    this.crossAxisCount,
    this.childAspectRatio,
    this.shrinkWrap = true,
    this.isCompact = false,
    this.physics = const NeverScrollableScrollPhysics(),
    this.onCategoryTap,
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

  /// Calculates optimal column count so wide screens/tablets show more items per row
  int _resolveColumns(double availableWidth) {
    if (widget.crossAxisCount != null) return widget.crossAxisCount!;

    // Target ~105px per tile in normal mode, ~90px in compact mode
    final double targetTileWidth = widget.isCompact ? 92.0 : 108.0;
    final int calculated = (availableWidth / targetTileWidth).floor();

    // Minimum 3 columns on phones; up to 6–8 columns on wide tablets
    return calculated.clamp(3, 8);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final bool isWide = screenWidth >= 600;

    return Container(
      margin: widget.isCompact
          ? EdgeInsets.zero
          : EdgeInsets.symmetric(horizontal: isWide ? 24 : 16),
      padding: widget.isCompact
          ? EdgeInsets.zero
          : EdgeInsets.all(isWide ? 20 : 16),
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
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(
                  color: AppColors.orangeMain,
                ),
              ),
            )
          : categories.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text("Unable to load services at this time."),
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final double availableWidth = constraints.maxWidth;
                    final int columns = _resolveColumns(availableWidth);
                    final double spacing = widget.isCompact
                        ? 10.0
                        : (isWide ? 16.0 : 12.0);

                    // Compute exact tile width so icon & aspect ratio never stretch
                    final double tileWidth =
                        (availableWidth - (spacing * (columns - 1))) / columns;

                    // Keep aspect ratio balanced (~0.85–0.92) across all tile widths
                    final double aspectRatio = widget.childAspectRatio ??
                        (widget.isCompact ? 0.88 : 0.86);

                    return GridView.builder(
                      shrinkWrap: widget.shrinkWrap,
                      physics: widget.physics,
                      itemCount:
                          categories.length > 20 ? 20 : categories.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                        childAspectRatio: aspectRatio,
                      ),
                      itemBuilder: (context, index) {
                        final category =
                            categories[index] as Map<String, dynamic>;
                        return _buildCategoryItem(
                          context,
                          category,
                          tileWidth,
                        );
                      },
                    );
                  },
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

    // Size the icon circle relative to the actual tile width (clamped so it never gets huge)
    final double circleSize = (tileWidth * 0.54).clamp(
      widget.isCompact ? 44.0 : 52.0,
      widget.isCompact ? 56.0 : 68.0,
    );
    final double iconPadding = (circleSize * 0.18).clamp(8.0, 13.0);
    final double fontSize = (tileWidth * 0.105).clamp(
      widget.isCompact ? 10.0 : 11.0,
      13.0,
    );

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