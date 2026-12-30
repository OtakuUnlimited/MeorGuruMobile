import 'package:flutter/material.dart';
import '../../../constants.dart';
import '../../../backend/services/content_services.dart';
import '../../../routes/app_routes.dart';
import '../utils/app_image.dart';
import '../utils/skeleton_box.dart';

class TopDecorationSection extends StatefulWidget {
  const TopDecorationSection({super.key});

  @override
  State<TopDecorationSection> createState() => _TopDecorationSectionState();
}

class _TopDecorationSectionState extends State<TopDecorationSection> {
  late final Future<List<dynamic>> _decorationsFuture;

  @override
  void initState() {
    super.initState();
    _decorationsFuture = ContentService().fetchTopDecorations();
  }

  Widget _buildDecorationSkeletonCard(bool isWide) {
    final double thumbWidth = isWide ? 110.0 : 96.0;
    final double thumbHeight = isWide ? 88.0 : 78.0;

    return Container(
      constraints: BoxConstraints(minHeight: thumbHeight + (isWide ? 28 : 24)),
      padding: EdgeInsets.all(isWide ? 14 : 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SkeletonBox(
            width: thumbWidth,
            height: thumbHeight,
            borderRadius: 12,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SkeletonBox(height: 15, borderRadius: 6),
                SizedBox(height: 6),
                SkeletonBox(width: 130, height: 14, borderRadius: 6),
                SizedBox(height: 8),
                SkeletonBox(width: 90, height: 12, borderRadius: 5),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const SkeletonBox(width: 36, height: 36, shape: BoxShape.circle),
        ],
      ),
    );
  }

  Widget _buildDecorationSkeleton(bool isWide, double horizontalPadding) {
    if (!isWide) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Column(
          children: List.generate(
            3,
            (_) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildDecorationSkeletonCard(false),
            ),
          ),
        ),
      );
    }

    const int columns = 2;
    const double spacing = 16.0;
    const int rowCount = 2;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        children: List.generate(rowCount, (rowIndex) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: rowIndex == rowCount - 1 ? 0 : spacing,
            ),
            child: Row(
              children: List.generate(columns, (colIndex) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: colIndex == columns - 1 ? 0 : spacing,
                    ),
                    child: _buildDecorationSkeletonCard(true),
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isWide = screenWidth >= 600;
    final double horizontalPadding = isWide ? 24.0 : 16.0;

    return FutureBuilder<List<dynamic>>(
      future: _decorationsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildDecorationSkeleton(isWide, horizontalPadding);
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              "Error: ${snapshot.error}",
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        if (!snapshot.hasData ||
            snapshot.data == null ||
            snapshot.data!.isEmpty) {
          return const Center(child: Text("No decorations found"));
        }

        final services = snapshot.data!.take(4).toList();

        if (!isWide) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Column(
              children: services
                  .map(
                    (service) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildDecorationCard(context, service, false),
                    ),
                  )
                  .toList(),
            ),
          );
        }

        const int columns = 2;
        const double spacing = 16.0;
        final int rowCount = (services.length / columns).ceil();

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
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
                        child: itemIndex < services.length
                            ? _buildDecorationCard(
                                context,
                                services[itemIndex],
                                true,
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
      },
    );
  }

  Widget _buildDecorationCard(
    BuildContext context,
    dynamic service,
    bool isWide,
  ) {
    final image = (service['image'] ?? '').toString();
    final title =
        (service['title'] ?? service['name'] ?? 'No Title').toString();
    final location =
        (service['location'] ?? service['city'] ?? 'Australia').toString();

    final double thumbWidth = isWide ? 110.0 : 96.0;
    final double thumbHeight = isWide ? 88.0 : 78.0;

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.serviceDetails,
          arguments: service['slug'],
        );
      },
      child: Container(
        constraints: BoxConstraints(minHeight: thumbHeight + (isWide ? 28 : 24)),
        padding: EdgeInsets.all(isWide ? 14 : 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: image.isNotEmpty
                  ? AppImage(
                      imageUrl: image,
                      width: thumbWidth,
                      height: thumbHeight,
                      fit: BoxFit.cover,
                      fallback: Container(
                        width: thumbWidth,
                        height: thumbHeight,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.image),
                      ),
                    )
                  : Container(
                      width: thumbWidth,
                      height: thumbHeight,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.image),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isWide ? 15.5 : 14.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: isWide ? 12.5 : 12.0,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              height: 36,
              width: 36,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.borderGray),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward_ios,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}