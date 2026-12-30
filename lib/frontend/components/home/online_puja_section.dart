import 'package:flutter/material.dart';
import '../../../backend/services/content_services.dart';
import '../../../routes/app_routes.dart';
import '../utils/app_image.dart';
import '../utils/section_skeletons.dart';

class OnlinePujaSection extends StatefulWidget {
  const OnlinePujaSection({
    super.key,
    this.contentLength,
  });

  /// Optional hint for how many puja cards to show while loading.
  final int? contentLength;

  @override
  State<OnlinePujaSection> createState() => _OnlinePujaSectionState();
}

class _OnlinePujaSectionState extends State<OnlinePujaSection> {
  late final Future<List<dynamic>> _pujasFuture;

  @override
  void initState() {
    super.initState();
    _pujasFuture = ContentService().fetchOnlinePujas();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isWide = screenWidth >= 600;
    final double horizontalPadding = isWide ? 24.0 : 16.0;

    final double cardWidth = isWide
        ? ((screenWidth - 48 - (14 * 3)) / 4).clamp(155.0, 220.0)
        : (screenWidth * 0.40).clamp(145.0, 185.0);
    final double titleFontSize =
        screenWidth < 360 ? 12.0 : (isWide ? 14.0 : 13.0);
    const double titleLineHeight = 1.25;
    final double titleBlockHeight = titleFontSize * titleLineHeight * 2;
    final double footerPaddingVertical = isWide ? 10.0 : 8.0;
    final double imageHeight = isWide ? 135.0 : 118.0;
    final double sectionHeight =
        imageHeight + titleBlockHeight + (footerPaddingVertical * 2) + 8;

    return FutureBuilder<List<dynamic>>(
      future: _pujasFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting ||
            (!snapshot.hasData && !snapshot.hasError)) {
          return PujaRowSkeleton(
            cardWidth: cardWidth,
            imageHeight: imageHeight,
            sectionHeight: sectionHeight,
            horizontalPadding: horizontalPadding,
            contentLength: widget.contentLength ?? 10,
          );
        }

        if (snapshot.hasError) {
          return SizedBox(
            height: sectionHeight,
            child: const Center(
              child: Text(
                "Failed to load online pujas",
                style: TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        final pujas = snapshot.data ?? const [];
        if (pujas.isEmpty) {
          return SizedBox(
            height: sectionHeight,
            child: const Center(
              child: Text("No online pujas available"),
            ),
          );
        }

        // Show max 10 pujas + 1 See More card
        final displayCount = pujas.length > 10 ? 11 : pujas.length;

        return SizedBox(
          height: sectionHeight,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: displayCount,
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            itemBuilder: (context, index) {
              // Last card = See More
              if (pujas.length > 10 && index == 10) {
                return Container(
                  width: cardWidth,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.orange),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.onlinePuja,
                      );
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 28,
                          color: Colors.orange,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "See More",
                          style: TextStyle(
                            fontSize: titleFontSize,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final puja = pujas[index];
              final String imageUrl = puja['image']?.toString() ?? '';
              final String title = puja['title']?.toString() ?? '';

              return GestureDetector(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.onlinePujaDetail,
                    arguments: puja['slug'],
                  );
                },
                child: Container(
                  width: cardWidth,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: imageHeight,
                        width: double.infinity,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(18),
                          ),
                        ),
                        child: imageUrl.isNotEmpty
                            ? AppImage(
                                imageUrl: imageUrl,
                                width: cardWidth - 12,
                                height: imageHeight - 12,
                                fit: BoxFit.contain,
                                fallback: const Icon(
                                  Icons.image_not_supported_outlined,
                                  color: Colors.grey,
                                ),
                              )
                            : const Icon(
                                Icons.image_not_supported_outlined,
                                color: Colors.grey,
                              ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: footerPaddingVertical,
                        ),
                        child: SizedBox(
                          height: titleBlockHeight + 2,
                          child: Center(
                            child: Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: titleFontSize,
                                fontWeight: FontWeight.w600,
                                height: titleLineHeight,
                                color: Colors.black87,
                              ),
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
