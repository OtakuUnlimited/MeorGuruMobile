import 'package:flutter/material.dart';
import 'skeleton_box.dart';

class PujaRowSkeleton extends StatelessWidget {
  const PujaRowSkeleton({
    super.key,
    required this.cardWidth,
    required this.imageHeight,
    required this.sectionHeight,
    required this.horizontalPadding,
    this.contentLength = 3,
    this.maxVisibleItems = 10,
  });

  final double cardWidth;
  final double imageHeight;
  final double sectionHeight;
  final double horizontalPadding;

  /// Expected number of content items to mirror in the skeleton layout.
  final int contentLength;
  final int maxVisibleItems;

  @override
  Widget build(BuildContext context) {
    final int safeLength = contentLength < 1 ? 1 : contentLength;
    final int itemCount =
        safeLength > maxVisibleItems ? maxVisibleItems : safeLength;

    return SizedBox(
      height: sectionHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        itemCount: itemCount,
        itemBuilder: (_, __) => Container(
          width: cardWidth,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SkeletonBox(
                height: imageHeight,
                borderRadius: 18,
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  children: const [
                    SkeletonBox(height: 12, borderRadius: 6),
                    SizedBox(height: 6),
                    SkeletonBox(width: 90, height: 12, borderRadius: 6),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class CategoryGridSkeleton extends StatelessWidget {
  const CategoryGridSkeleton({
    super.key,
    required this.columns,
    required this.spacing,
    required this.tileWidth,
    this.isCompact = false,
    this.contentLength = 6,
  });

  final int columns;
  final double spacing;
  final double tileWidth;
  final bool isCompact;

  /// Expected number of category items to mirror in the skeleton grid.
  final int contentLength;

  @override
  Widget build(BuildContext context) {
    final int safeLength = contentLength < 1 ? 1 : contentLength;
    final int visibleCount = safeLength > 6 ? 6 : safeLength;
    final int rowCount = (visibleCount / columns).ceil();

    final double circleSize = (tileWidth * 0.54).clamp(
      isCompact ? 44.0 : 50.0,
      isCompact ? 56.0 : 66.0,
    );
    final double fontSize = (tileWidth * 0.105).clamp(
      isCompact ? 10.0 : 11.0,
      13.0,
    );
    final double tileHeight =
        circleSize + (isCompact ? 6 : 8) + (fontSize * 1.25 * 2) + 20;

    return Column(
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
                  child: itemIndex < visibleCount
                      ? Container(
                          height: tileHeight,
                          padding: EdgeInsets.symmetric(
                            horizontal: isCompact ? 4 : 6,
                            vertical: isCompact ? 6 : 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SkeletonBox(
                                width: circleSize,
                                height: circleSize,
                                shape: BoxShape.circle,
                              ),
                              SizedBox(height: isCompact ? 6 : 8),
                              SkeletonBox(
                                width: tileWidth * 0.72,
                                height: fontSize,
                                borderRadius: 6,
                              ),
                              const SizedBox(height: 4),
                              SkeletonBox(
                                width: tileWidth * 0.48,
                                height: fontSize,
                                borderRadius: 6,
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              );
            }),
          ),
        );
      }),
    );
  }
}

class ShopGridSkeleton extends StatelessWidget {
  const ShopGridSkeleton({
    super.key,
    required this.columns,
    required this.childAspectRatio,
    required this.crossAxisSpacing,
    required this.mainAxisSpacing,
    this.contentLength = 6,
  });

  final int columns;
  final double childAspectRatio;
  final double crossAxisSpacing;
  final double mainAxisSpacing;

  /// Expected number of product cards to mirror in the skeleton grid.
  final int contentLength;

  @override
  Widget build(BuildContext context) {
    final int itemCount = contentLength < 1 ? 1 : contentLength;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        childAspectRatio: childAspectRatio,
        crossAxisSpacing: crossAxisSpacing,
        mainAxisSpacing: mainAxisSpacing,
      ),
      itemCount: itemCount,
      itemBuilder: (_, __) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Expanded(
              child: SkeletonBox(
                width: double.infinity,
                borderRadius: 16,
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(height: 14, borderRadius: 6),
                  SizedBox(height: 6),
                  SkeletonBox(width: 90, height: 12, borderRadius: 6),
                  SizedBox(height: 10),
                  SkeletonBox(width: 75, height: 14, borderRadius: 6),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


