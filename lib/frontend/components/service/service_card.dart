import 'package:flutter/material.dart';
import '../utils/app_image.dart'; // Adjust path to your AppImage widget

class ServiceCard extends StatelessWidget {
  final String devanagariTitle;
  final String englishTitle;
  final String price;
  final String imageUrl;
  final VoidCallback onBookNow;

  const ServiceCard({
    super.key,
    required this.devanagariTitle,
    required this.englishTitle,
    required this.price,
    required this.imageUrl,
    required this.onBookNow,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double cardWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 170.0;

        final bool isCompact = cardWidth < 160;
        final double padding = isCompact ? 8.0 : 12.0;
        final double titleSize = (cardWidth * 0.092).clamp(14.0, 17.5);
        final double englishSize = (cardWidth * 0.072).clamp(11.0, 13.5);
        final double priceSize = (cardWidth * 0.082).clamp(13.0, 16.0);
        final double buttonHeight = isCompact ? 34.0 : 38.0;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              children: [
                // Flexible circular image area
                Expanded(
                  child: Center(
                    child: LayoutBuilder(
                      builder: (context, imageConstraints) {
                        final double maxAvailable = imageConstraints.maxHeight
                            .clamp(64.0, cardWidth * 0.62);
                        final double size = maxAvailable.clamp(64.0, 110.0);

                        return Container(
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: AppImage(
                              imageUrl: imageUrl,
                              width: size,
                              height: size,
                              fit: BoxFit.cover,
                              fallback: Container(
                                color: Colors.grey.shade200,
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.image_not_supported,
                                  color: Colors.grey,
                                  size: size * 0.4,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 7),

                // Devanagari title
                Text(
                  devanagariTitle,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: titleSize,
                    height: 1.15,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFC62828),
                  ),
                ),

                const SizedBox(height: 3),

                // English title
                Text(
                  englishTitle,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: englishSize,
                    height: 1.15,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 5),

                // Price
                Text(
                  price,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: priceSize,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFE0531A),
                  ),
                ),

                const SizedBox(height: 7),

                // Responsive Book Now button
                SizedBox(
                  width: double.infinity,
                  height: buttonHeight,
                  child: ElevatedButton(
                    onPressed: onBookNow,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFA6400),
                      foregroundColor: Colors.white,
                      disabledForegroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      minimumSize: Size(0, buttonHeight),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Book Now',
                        maxLines: 1,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isCompact ? 12.0 : 13.0,
                          fontWeight: FontWeight.bold,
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
    );
  }
}