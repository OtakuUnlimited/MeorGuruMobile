import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

import '../../../backend/services/content_services.dart';
import '../../components/nav_bar/top_nav_bar.dart';
import '../../components/nav_bar/bottom_nav_bar.dart';
import '../../components/service/service_header_widget.dart';
import '../../components/location_details_widget.dart';
import '../../components/service/service_contact_widget.dart';
import '../../components/utils/skeleton_box.dart';


class ServicesDetailsScreen extends StatefulWidget {
  final String slug;

  const ServicesDetailsScreen({
    super.key,
    required this.slug,
  });

  @override
  State<ServicesDetailsScreen> createState() =>
      _ServicesDetailsScreenState();
}

class _ServicesDetailsScreenState extends State<ServicesDetailsScreen> {
  final ContentService _contentService = ContentService();

  Map<String, dynamic>? service;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadService();
  }

  Future<void> _loadService() async {
    try {
      final response =
          await _contentService.serviceDetails(widget.slug);

      if (mounted) {
        setState(() {
          service = response['data'];
        });
      }
    } catch (e) {
      debugPrint('Service Details Error: $e');
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  /// Convert any value into list of chips
  List<String> _normalizeValue(dynamic value) {
    if (value == null) return [];

    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }

    if (value is String) {
      return value
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    return [value.toString()];
  }

  /// Build dynamic specialties map (EXCLUDING used fields)
  List<MapEntry<String, List<String>>> _buildSpecialties(Map data) {
  final excludeKeys = {
    "id",
    "category_id",
    "title",
    "nepali_title",
    "sub_title",
    "type",
    "price",
    "slug",
    "image",
    "short_description",
    "description",
    "country",
    "state",
    "suburb",
    "address",
    "phone",
    "email",
    "seo_title",
    "seo_description",
    "status",
  };

  final List<MapEntry<String, List<String>>> result = [];

  data.forEach((key, value) {
    if (excludeKeys.contains(key)) return;

    // 🔥 FIX: handle ALL types properly
    List<String> chips = [];

    if (value is List) {
      chips = value.map((e) => e.toString()).toList();
    } 
    else if (value != null) {
      final str = value.toString().trim();

      // ❗ IMPORTANT FIX: show even "empty-looking" values if not null
      if (str.isNotEmpty) {
        chips = str.contains(',')
            ? str.split(',').map((e) => e.trim()).toList()
            : [str];
      } else {
        chips = ["N/A"]; // fallback so UI is NOT empty
      }
    }

    // 🔥 Always show key if it's not excluded
    result.add(
      MapEntry(
        key.toString().toUpperCase().replaceAll('_', ' '),
        chips,
      ),
    );
  });

  return result;
}

Widget _buildServiceDetailsSkeleton() {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header skeleton
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9FA),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFECEEF0)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(
                  width: double.infinity,
                  height: 190,
                  borderRadius: 12,
                ),
                SizedBox(height: 14),
                SkeletonBox(width: 220, height: 22, borderRadius: 6),
                SizedBox(height: 8),
                SkeletonBox(width: 150, height: 14, borderRadius: 6),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Location card skeleton
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9FA),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFECEEF0)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 140, height: 16, borderRadius: 6),
                SizedBox(height: 12),
                SkeletonBox(width: 190, height: 13, borderRadius: 6),
                SizedBox(height: 8),
                SkeletonBox(width: 160, height: 13, borderRadius: 6),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Specialties skeleton
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: SkeletonBox(width: 185, height: 20, borderRadius: 6),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(
                2,
                (_) => const Padding(
                  padding: EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 110, height: 12, borderRadius: 4),
                      SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          SkeletonBox(width: 84, height: 28, borderRadius: 6),
                          SkeletonBox(width: 108, height: 28, borderRadius: 6),
                          SkeletonBox(width: 72, height: 28, borderRadius: 6),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // About Us skeleton
          const SkeletonBox(width: 105, height: 20, borderRadius: 6),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(height: 14, borderRadius: 6),
                SizedBox(height: 8),
                SkeletonBox(height: 14, borderRadius: 6),
                SizedBox(height: 8),
                SkeletonBox(width: 220, height: 14, borderRadius: 6),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Contact skeleton
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9FA),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFECEEF0)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 130, height: 16, borderRadius: 6),
                SizedBox(height: 12),
                SkeletonBox(height: 44, borderRadius: 10),
                SizedBox(height: 10),
                SkeletonBox(height: 44, borderRadius: 10),
              ],
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
  
    final data = service ?? {};

    final specialties = _buildSpecialties(data);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CustomTopNavBar(
        title: 'Mero Guru',
        showBack: true,
        style: NavBarStyle.BrandedLight,
      ),
      bottomNavigationBar:
          const CustomBottomNavBar(activeIndex: 3),
      body: isLoading
          ? _buildServiceDetailsSkeleton()
          : SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// HEADER
            ServiceHeaderWidget(
              image: data['image'] ?? '',
              title: data['title'] ?? '',
              subtitle: data['sub_title'] ?? '',
              shareUrl:
                'https://meroguru.com/service-detail/${service?['slug']}',
            ),

            const SizedBox(height: 24),

            /// LOCATION
            LocationDetailsWidget(
              country: data['country'] ?? '-',
              state: data['state'] ?? '-',
              suburb: data['suburb'] ?? '-',
              address: data['address'] ?? '-',
            ),

            const SizedBox(height: 24),

            /// SERVICES & SPECIALTIES (DYNAMIC)
            if (specialties.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: const Text(
                  'Services & Specialties',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: specialties.map((entry) {
                  return _buildChipGroup(entry.key, entry.value);
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            /// ABOUT
            const Text(
              'About Us',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Html(
                data: data['description'] ?? '',
              ),
            ),

            const SizedBox(height: 24),

            /// CONTACT
            ServiceContactWidget(
              phone: data['phone'] ?? '-',
              email: data['email'] ?? '-',
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /// CHIP UI (UNCHANGED DESIGN)
  Widget _buildChipGroup(String heading, List<String> chips) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              heading,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFFAD4000),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: chips.map((chipText) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E5A27),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    chipText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}