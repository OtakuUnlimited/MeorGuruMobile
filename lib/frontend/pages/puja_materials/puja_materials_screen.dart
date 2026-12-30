import 'package:flutter/material.dart';

import '../../../backend/services/content_services.dart';
import '../../components/puja_material_card.dart';
import '../../../routes/app_routes.dart';
import '../../components/nav_bar/top_nav_bar.dart';
import '../../components/nav_bar/bottom_nav_bar.dart';
import '../../components/utils/skeleton_box.dart';

class PujaMaterialsScreen extends StatefulWidget {
  const PujaMaterialsScreen({super.key});

  @override
  State<PujaMaterialsScreen> createState() => _PujaMaterialsScreenState();
}

class _PujaMaterialsScreenState extends State<PujaMaterialsScreen> {
  final ContentService _contentService = ContentService();

  List<Map<String, dynamic>> _pujas = [];

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPujaMaterials();
  }

  Future<void> _loadPujaMaterials() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final result = await _contentService.fetchPujaMaterials();

      if (!mounted) return;

      setState(() {
        _pujas = result
            .map(
              (item) => Map<String, dynamic>.from(
                item as Map,
              ),
            )
            .toList();

        _isLoading = false;
      });
    } catch (e) {
      debugPrint('PUJA MATERIAL SCREEN ERROR: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  Widget _buildPujaMaterialsSkeleton({int contentLength = 5}) {
    final int itemCount = contentLength < 1 ? 1 : contentLength;

    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      itemCount: itemCount,
      itemBuilder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Row(
          children: [
            SkeletonBox(
              width: 64,
              height: 64,
              borderRadius: 12,
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(
                    width: 160,
                    height: 16,
                    borderRadius: 6,
                  ),
                  SizedBox(height: 8),
                  SkeletonBox(
                    height: 12,
                    borderRadius: 6,
                  ),
                  SizedBox(height: 6),
                  SkeletonBox(
                    width: 120,
                    height: 12,
                    borderRadius: 6,
                  ),
                ],
              ),
            ),
            SizedBox(width: 10),
            SkeletonBox(
              width: 24,
              height: 24,
              borderRadius: 12,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // App Bar matching the original design
      appBar: CustomTopNavBar(
        title: 'PUJA MATERIALS',
        style: NavBarStyle.BrandedLight,
        showBack: true,
      ),

      body: _buildBody(),
      bottomNavigationBar: const CustomBottomNavBar(
        activeIndex: 3,
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return _buildPujaMaterialsSkeleton(
        contentLength: _pujas.isNotEmpty ? _pujas.length : 5,
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 45,
                color: Colors.grey,
              ),

              const SizedBox(height: 12),

              const Text(
                'Unable to load Puja Materials',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: _loadPujaMaterials,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFA6400),
                ),
                child: const Text(
                  'Retry',
                  style: TextStyle(
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_pujas.isEmpty) {
      return const Center(
        child: Text(
          'No Puja Materials available.',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPujaMaterials,
      color: const Color(0xFFFA6400),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        itemCount: _pujas.length,
        itemBuilder: (context, index) {
          final puja = _pujas[index];

          final title =
              puja['nepali_title']?.toString().trim().isNotEmpty == true
                  ? puja['nepali_title'].toString()
                  : puja['title']?.toString() ?? '';

          final description =
              puja['sub_title']?.toString() ?? '';

          final imageUrl =
              puja['image']?.toString() ?? '';

          return PujaMaterialCard(
            title: title,
            description: description,
            imageUrl: imageUrl,
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.pujaMaterialDetail,
                arguments: puja['slug']?.toString(),
              );
            },
            
          );
          
        },
        
      ),

      
    );
    
  }
}