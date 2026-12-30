import 'package:flutter/material.dart';
import '../../../constants.dart';
import '../../components/nav_bar/bottom_nav_bar.dart';
import '../../components/nav_bar/top_nav_bar.dart';
import '../../components/shop/shop_search_banner.dart';
import '../../components/shop/shop_category_scroller.dart';
import '../../components/shop/popular_item_carousel.dart';
import '../../components/shop/shop_widgets.dart';
import '../../../backend/services/shop_service.dart';
import '../../../routes/app_routes.dart';
import '../../components/utils/section_skeletons.dart';
import '../../components/utils/skeleton_box.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final ShopService _shopService = ShopService();

  bool _loading = true;
  bool _productsLoading = false;

  String _activeCategory = 'All';

 List<Map<String, dynamic>> _categories = [];
List<Map<String, dynamic>> _popularItems = [];
List<Map<String, dynamic>> _featuredItems = [];

  @override
  void initState() {
    super.initState();
    _loadShop();
  }

  Future<void> _loadShop() async {
  try {
    final results = await Future.wait([
      _shopService.getCategories(),
      _shopService.getPopularProducts(),
      _shopService.getProducts(),
    ]);

    if (!mounted) return;

    setState(() {
      _categories =
          results[0];

      _popularItems =
          results[1];

      _featuredItems =
          results[2];

      _activeCategory = 'All';
      _loading = false;
    });
  } catch (error, stackTrace) {
    debugPrint('SHOP ERROR: $error');
    debugPrintStack(stackTrace: stackTrace);

    if (!mounted) return;

    setState(() {
      _loading = false;
    });
  }
}



Future<void> _searchProducts(String query) async {
  final search = query.trim();

  setState(() {
    _productsLoading = true;
  });

  try {
    String? categorySlug;

    if (_activeCategory != 'All') {
      final selectedCategory = _categories.firstWhere(
        (item) =>
            item['name']?.toString() ==
            _activeCategory,
      );

      categorySlug =
          selectedCategory['slug']?.toString();
    }

    final products = await _shopService.getProducts(
      search: search,
      category: categorySlug,
    );

    if (!mounted) return;

    setState(() {
      _featuredItems = products;
      _productsLoading = false;
    });
  } catch (error, stackTrace) {
    debugPrint('SEARCH ERROR: $error');
    debugPrintStack(stackTrace: stackTrace);

    if (!mounted) return;

    setState(() {
      _loading = false;
    });
  }
}
 Widget _buildShopPageSkeleton(
    double screenWidth,
    double horizontalPadding,
    double headingSize,
    double spacing,
  ) {
    final int columns =
        responsiveShopColumns(screenWidth - (horizontalPadding * 2));
    final double cardWidth =
        ((screenWidth - (horizontalPadding * 2) - 18.0 - spacing) / 2)
            .clamp(140.0, 220.0);
    final double carouselHeight = (cardWidth * 1.52).clamp(235.0, 310.0);

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          const SkeletonBox(height: 48, borderRadius: 10),
          const SizedBox(height: 16),
          SkeletonBox(width: 130, height: headingSize, borderRadius: 6),
          const SizedBox(height: 12),
          SizedBox(
            height: carouselHeight,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 6,
              itemBuilder: (_, __) => Container(
                width: cardWidth,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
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
                          SkeletonBox(height: 13, borderRadius: 6),
                          SizedBox(height: 6),
                          SkeletonBox(width: 80, height: 12, borderRadius: 6),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: const [
              SkeletonBox(width: 64, height: 32, borderRadius: 20),
              SizedBox(width: 8),
              SkeletonBox(width: 88, height: 32, borderRadius: 20),
              SizedBox(width: 8),
              SkeletonBox(width: 78, height: 32, borderRadius: 20),
            ],
          ),
          const SizedBox(height: 24),
          SkeletonBox(width: 140, height: headingSize, borderRadius: 6),
          const SizedBox(height: 12),
          ShopGridSkeleton(
            columns: columns,
            childAspectRatio: 0.72,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            contentLength: columns * 2,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isWide = screenWidth >= 600;
    final double horizontalPadding = isWide ? 24.0 : 16.0;
    final double headingSize = isWide ? 20.0 : 18.0;
    final double spacing = isWide ? 16.0 : 12.0;
    return Scaffold(
      // Integrated custom shared top bar with your actions config context
      appBar: CustomTopNavBar(
        title: 'SHOP',
        style: NavBarStyle.BrandedLight,
        showMenu: true,
        showCart: true,
      ),
      body: _loading
          ? _buildShopPageSkeleton(
              screenWidth,
              horizontalPadding,
              headingSize,
              spacing,
            )
    : SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),

            ShopSearchBanner(
              onSearch: _searchProducts,
            ),

            const SizedBox(height: 16),

            

            const Text(
              'Popular Items',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),

            const SizedBox(height: 12),

            PopularItemsCarousel(
              items: _popularItems,
              onItemTap: (item) {
                Navigator.pushNamed(
                  context,
                  AppRoutes.itemDetail,
                  arguments: item['slug'],
                );
              },
            ), 

            const SizedBox(height: 24),

            ShopCategoryScroller(
              categories: [
                'All',
                ..._categories.map((e) => e['name'].toString()),
              ],
              selectedCategory: _activeCategory,
             onCategorySelected: (category) async {
              if (category == _activeCategory) return;

              setState(() {
                _activeCategory = category;
                _productsLoading = true;
              });

              try {
                late List<Map<String, dynamic>> items;

                if (category == 'All') {
                  items = await _shopService.getProducts();
                } else {
                  final selectedCategory = _categories.firstWhere(
                    (item) =>
                        item['name']?.toString() == category,
                  );

                  final slug =
                      selectedCategory['slug']?.toString() ?? '';

                  items = await _shopService.getProducts(
                    category: slug,
                  );
                }

                if (!mounted) return;

                setState(() {
                  _featuredItems = items;
                  _productsLoading = false;
                });
              } catch (error, stackTrace) {
                debugPrint(
                  'CATEGORY PRODUCTS ERROR: $error',
                );
                debugPrintStack(stackTrace: stackTrace);

                if (!mounted) return;

                setState(() {
                  _productsLoading = false;
                });
              }
            },
            ),

            const SizedBox(height: 24),

            Text(
              _activeCategory == 'All'
                  ? 'All Products'
                  : _activeCategory,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),

            const SizedBox(height: 12),
              if (_productsLoading)
                LayoutBuilder(
                  builder: (context, constraints) {
                    final int columns = responsiveShopColumns(
                      constraints.maxWidth,
                    );
                    final int expectedCount = _featuredItems.isNotEmpty
                        ? _featuredItems.length
                        : columns * 2;

                    return ShopGridSkeleton(
                      columns: columns,
                      childAspectRatio: 0.72,
                      crossAxisSpacing: spacing,
                      mainAxisSpacing: spacing,
                      contentLength: expectedCount,
                    );
                  },
                )
              else if (_featuredItems.isEmpty)
                const SizedBox(
                  height: 180,
                  child: Center(
                    child: Text('No products found'),
                  ),
                )
              else
                LayoutBuilder(
            builder: (context, constraints) {
              final int columns = responsiveShopColumns(
                constraints.maxWidth,
              );
              final double spacing = isWide ? 16.0 : 12.0;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: spacing,
                ),
              itemCount: _featuredItems.length,
              itemBuilder: (context, index) {
                final product = _featuredItems[index];

                  final image = (product['images'] as List).isNotEmpty
                      ? product['images'][0]
                      : '';

                  final originalPrice = double.tryParse(
                    product['price']?.toString() ?? '0',
                  ) ??
                  0;

                  final discountedPrice = double.tryParse(
                    product['discounted_price']?.toString() ??
                        '',
                  );
                  

                  final hasDiscount =
                      discountedPrice != null &&
                      discountedPrice < originalPrice;

                  final rawStock = product['in_stock'];

                  final inStock = rawStock == true ||
                      rawStock == 1 ||
                      rawStock?.toString() == '1';

                  return GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.itemDetail,
                        arguments: product['slug'],
                      );
                    },
                    child: ProductCard(
                      title:
                          product['name']?.toString() ?? '',
                      englishName:
                          product['english_name']?.toString() ?? '',
                      priceString:
                          '\$${originalPrice.toStringAsFixed(2)} ',
                      discountedPriceString: hasDiscount
                          ? '\$${discountedPrice.toStringAsFixed(2)} '
                          : null,
                      discountPercentage: hasDiscount
                      ? (product['discount']?['type']?.toString() =='percentage'
                          ? double.tryParse(
                              product['discount']?['value']
                                  ?.toString() ?? '0',
                            )
                          : null)
                        : null,
                        discountAmount: hasDiscount
                      ? (product['discount']?['type']?.toString() =='fixed'
                          ? double.tryParse(
                              product['discount']?['value']
                                  ?.toString() ?? '0',
                            )
                          : null)
                        : null,
                      imagePathUrl: image.toString(),
                      inStock: inStock,
                    ),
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
        activeIndex: 2,
      ),
    );
  }
}