import 'package:flutter/material.dart';
import '../../../backend/services/content_services.dart';
import '../../../routes/app_routes.dart';
import '../utils/app_image.dart'; // Adjust path to your AppImage widget
import '../utils/skeleton_box.dart';

class BlogSection extends StatefulWidget {
  const BlogSection({super.key});

  @override
  State<BlogSection> createState() => _BlogSectionState();
}



class _BlogSectionState extends State<BlogSection> {
  late final Future<List<dynamic>> _blogsFuture;

  @override
  void initState() {
    super.initState();
    _blogsFuture = ContentService().fetchBlogs();
  }

  String _getImageUrl(dynamic image) {
    if (image == null || image.toString().isEmpty) {
      return '';
    }

    String url = image.toString();

    // Android emulator
    if (url.contains('127.0.0.1:8000')) {
      url = url.replaceFirst(
        '127.0.0.1:8000',
        '10.0.2.2:8000',
      );
    }

    return url;
  }

  Widget _buildBlogSkeletonCard({required bool isWide}) {
    final double imageHeight = isWide ? 145.0 : 180.0;
    final double padding = isWide ? 14.0 : 16.0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SkeletonBox(
            height: imageHeight,
            width: double.infinity,
            borderRadius: 18,
          ),
          Padding(
            padding: EdgeInsets.all(padding),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(height: 16, borderRadius: 6),
                SizedBox(height: 6),
                SkeletonBox(width: 160, height: 15, borderRadius: 6),
                SizedBox(height: 10),
                SkeletonBox(height: 12, borderRadius: 5),
                SizedBox(height: 6),
                SkeletonBox(height: 12, borderRadius: 5),
                SizedBox(height: 6),
                SkeletonBox(width: 140, height: 12, borderRadius: 5),
                SizedBox(height: 14),
                SkeletonBox(width: 86, height: 14, borderRadius: 5),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlogSkeleton(bool isWide, double horizontalPadding) {
    if (!isWide) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Column(
          children: List.generate(
            2,
            (_) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildBlogSkeletonCard(isWide: false),
            ),
          ),
        ),
      );
    }

    const double spacing = 16.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(3, (index) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: index == 2 ? 0 : spacing),
              child: _buildBlogSkeletonCard(isWide: true),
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
      future: _blogsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildBlogSkeleton(isWide, horizontalPadding);
        }

        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Unable to load blogs.',
              style: TextStyle(color: Colors.black54),
            ),
          );
        }

        if (!snapshot.hasData ||
            snapshot.data == null ||
            snapshot.data!.isEmpty) {
          return const Center(
            child: Text(
              'No blogs available.',
              style: TextStyle(color: Colors.black54),
            ),
          );
        }

        // Display a maximum of 3 blogs on all screens
        final blogs = snapshot.data!.take(3).toList();

        if (!isWide) {
          // Phone layout: vertical stack
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Column(
              children: blogs.map((blog) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildBlogCard(
                    context,
                    blog,
                    isWide: false,
                    cardWidth: screenWidth - (horizontalPadding * 2),
                  ),
                );
              }).toList(),
            ),
          );
        }

        // Wide screen / tablet layout: all 3 fit in a single row
        const double spacing = 16.0;
        final double cardWidth =
            ((screenWidth - (horizontalPadding * 2) - (spacing * 2)) / 3)
                .clamp(180.0, 420.0);

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(blogs.length, (index) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index == blogs.length - 1 ? 0 : spacing,
                  ),
                  child: _buildBlogCard(
                    context,
                    blogs[index],
                    isWide: true,
                    cardWidth: cardWidth,
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildBlogCard(
    BuildContext context,
    dynamic blog, {
    required bool isWide,
    required double cardWidth,
  }) {
    final String title = blog['title']?.toString() ?? '';
    final String shortDescription =
        blog['short_description']?.toString() ?? '';
    final String image = _getImageUrl(blog['image']);
    final String slug = blog['slug']?.toString() ?? '';

    final double imageHeight = isWide ? 145.0 : 180.0;
    final double titleSize = isWide ? 16.0 : 18.0;
    final double descSize = isWide ? 12.5 : 13.0;
    final double padding = isWide ? 14.0 : 16.0;

    return GestureDetector(
      onTap: slug.isEmpty
          ? null
          : () {
              Navigator.pushNamed(
                context,
                AppRoutes.blogDetails,
                arguments: slug,
              );
            },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // BLOG IMAGE
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: image.isEmpty
                  ? Container(
                      height: imageHeight,
                      width: double.infinity,
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.image_not_supported,
                        size: 46,
                        color: Colors.grey,
                      ),
                    )
                  : AppImage(
                      imageUrl: image,
                      width: cardWidth,
                      height: imageHeight,
                      fit: BoxFit.cover,
                      fallback: Container(
                        height: imageHeight,
                        width: double.infinity,
                        color: Colors.grey.shade200,
                        child: const Icon(
                          Icons.broken_image,
                          size: 46,
                          color: Colors.grey,
                        ),
                      ),
                    ),
            ),

            // BLOG CONTENT
            Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // TITLE (2-line min-height box on wide screens keeps cards aligned)
                  SizedBox(
                    height: isWide ? (titleSize * 1.3 * 2) : null,
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: titleSize,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        height: 1.3,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // SHORT DESCRIPTION (3-line height box on wide screens keeps cards aligned)
                  SizedBox(
                    height: isWide ? (descSize * 1.45 * 3) : null,
                    child: Text(
                      shortDescription,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: descSize,
                        color: Colors.black54,
                        height: 1.45,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // READ MORE
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'READ MORE',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFA6400),
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: Color(0xFFFA6400),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}