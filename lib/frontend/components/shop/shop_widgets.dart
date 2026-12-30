import 'package:flutter/material.dart';
import '../../../constants.dart';
import '../../components/utils/app_image.dart';

/// Shared helper for Shop Grids: fits 2 columns on phones up to a max of 5 on wide tablets
int responsiveShopColumns(double availableWidth) {
  final int cols = (availableWidth / 165.0).floor();
  return cols.clamp(2, 5);
}

/// Product Grid/List Card used in Shop layout grids and Detail section related lists
class ProductCard extends StatelessWidget {
  final double? width;

  final String title;
  final String? englishName;

  final String priceString;
  final String? discountedPriceString;

  final String imagePathUrl;
  final bool? inStock;

  // Discount information
  final double? discountPercentage;
  final double? discountAmount;

  const ProductCard({
    super.key,
    this.width,
    required this.title,
    this.englishName,
    required this.priceString,
    this.discountedPriceString,
    required this.imagePathUrl,
    this.inStock,
    this.discountPercentage,
    this.discountAmount,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isCompact = screenWidth < 360;
    final bool isWide = screenWidth >= 600;

    final hasDiscount = discountedPriceString != null &&
        discountedPriceString!.isNotEmpty &&
        discountedPriceString != priceString;

    String? discountText;
    if (discountPercentage != null && discountPercentage! > 0) {
      discountText = '${discountPercentage!.toStringAsFixed(0)}% OFF';
    } else if (discountAmount != null && discountAmount! > 0) {
      discountText = '\$${discountAmount!.toStringAsFixed(2)} OFF';
    }

    final double badgeFontSize = isCompact ? 9.5 : 11.0;
    final double titleFontSize = isCompact ? 13.0 : (isWide ? 15.0 : 14.0);
    final double subTitleFontSize = isCompact ? 11.0 : 12.0;
    final double priceFontSize = isCompact ? 13.0 : (isWide ? 15.0 : 14.0);
    final double contentPadding = isCompact ? 10.0 : 12.0;

    return Container(
      width: width,
      margin: width != null
          ? const EdgeInsets.only(right: 12)
          : EdgeInsets.zero,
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
        children: [
          // IMAGE + BADGES
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: double.infinity,
                    child: imagePathUrl.isEmpty
                        ? Container(
                            color: Colors.grey.shade100,
                            child: const Icon(
                              Icons.image_not_supported_outlined,
                              color: Colors.grey,
                            ),
                          )
                        : AppImage(
                            imageUrl: imagePathUrl,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            fallback: Container(
                              color: Colors.grey.shade100,
                              child: const Icon(
                                Icons.broken_image_outlined,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                  ),
                ),

                // DISCOUNT - TOP RIGHT
                if (discountText != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        discountText,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: badgeFontSize,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                // STOCK - BOTTOM LEFT
                if (inStock != null)
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: inStock! ? Colors.green : Colors.red.shade600,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        inStock! ? 'In Stock' : 'Out of Stock',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: badgeFontSize,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // PRODUCT INFORMATION
          Padding(
            padding: EdgeInsets.all(contentPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // ORIGINAL / LOCAL NAME
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: titleFontSize,
                    color: AppColors.maroonRed,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                // ENGLISH NAME
                if (englishName != null && englishName!.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      englishName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: subTitleFontSize,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),

                SizedBox(height: isCompact ? 6 : 8),

                // PRICE
                if (hasDiscount)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        priceString,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: subTitleFontSize,
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        discountedPriceString!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: priceFontSize,
                          color: AppColors.orangeMain,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    priceString,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: priceFontSize,
                      color: AppColors.orangeMain,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal Categorization pill chips used for filtering context
class CategoryPillChip extends StatelessWidget {
  final String categoryName;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryPillChip({
    super.key,
    required this.categoryName,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isCompact = screenWidth < 360;
    final bool isWide = screenWidth >= 600;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(right: isWide ? 10 : 8),
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 12 : (isWide ? 18 : 16),
          vertical: isCompact ? 5 : 6,
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? Colors.grey[200] : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : AppColors.orangeMain.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          categoryName,
          style: TextStyle(
            fontSize: isCompact ? 12.5 : (isWide ? 14.5 : 13.5),
            color: isSelected ? Colors.black : AppColors.orangeMain,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// Inline Quantity Modifier Incrementer Controls (used inside Cart & Product Details)
class InlineQtyCounter extends StatelessWidget {
  final int currentCount;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final bool compactStyle;

  const InlineQtyCounter({
    super.key,
    required this.currentCount,
    required this.onAdd,
    required this.onRemove,
    this.compactStyle = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isCompact = MediaQuery.sizeOf(context).width < 360;

    if (compactStyle) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: onRemove,
              child: Padding(
                padding: EdgeInsets.all(isCompact ? 3 : 4),
                child: Icon(Icons.remove, size: isCompact ? 14 : 16),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isCompact ? 6.0 : 8.0),
              child: Text(
                '$currentCount',
                style: TextStyle(
                  fontSize: isCompact ? 12.5 : 14.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            GestureDetector(
              onTap: onAdd,
              child: Padding(
                padding: EdgeInsets.all(isCompact ? 3 : 4),
                child: Icon(Icons.add, size: isCompact ? 14 : 16),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 12 : 16,
        vertical: isCompact ? 6 : 10,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              'Quantity',
              style: TextStyle(
                fontSize: isCompact ? 15 : 18,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(Icons.remove, size: isCompact ? 20 : 24),
                onPressed: onRemove,
              ),
              Text(
                '$currentCount',
                style: TextStyle(
                  fontSize: isCompact ? 17 : 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: Icon(Icons.add, size: isCompact ? 20 : 24),
                onPressed: onAdd,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Structured Standard Input Text Field Form Controls for Checkout screens
class CheckoutInputField extends StatelessWidget {
  final String labelTitle;
  final String formPlaceholder;
  final TextEditingController? fieldController;

  const CheckoutInputField({
    super.key,
    required this.labelTitle,
    required this.formPlaceholder,
    this.fieldController,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isCompact = screenWidth < 360;

    return Padding(
      padding: EdgeInsets.only(bottom: isCompact ? 12.0 : 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            labelTitle,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isCompact ? 13.5 : 15.0,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: fieldController,
            style: TextStyle(fontSize: isCompact ? 14.0 : 15.5),
            decoration: InputDecoration(
              hintText: formPlaceholder,
              hintStyle: const TextStyle(color: Colors.black26),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.black26),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: AppColors.orangeMain),
              ),
            ),
          ),
        ],
      ),
    );
  }
}