
import 'package:flutter/material.dart';
import '../utils/app_image.dart';

class EventPackageCard extends StatelessWidget {
  final Map<String, dynamic> package;
  final VoidCallback onBookNow;

  const EventPackageCard({
    super.key,
    required this.package,
    required this.onBookNow,
  });

  String _formatShortDescription(String description) {
    String text = description.trim();

    if (text.toLowerCase().startsWith('includes:')) {
      text = text.substring('Includes:'.length).trim();
    }

    final items = text
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    final buffer = StringBuffer();
    buffer.writeln('Includes:');

    for (int i = 0; i < items.length; i++) {
      buffer.writeln('${i + 1}. ${items[i]}');
    }

    return buffer.toString().trim();
  }

  @override
  Widget build(BuildContext context) {
    final String title =
        package['title']?.toString() ??
        package['name']?.toString() ??
        '';

    final String image =
        package['image']?.toString() ??
        package['thumbnail']?.toString() ??
        '';

    final String shortDescription =
        package['short_description']?.toString() ?? '';

    final String formattedDescription =
        shortDescription.isNotEmpty
            ? _formatShortDescription(shortDescription)
            : '';

    final String price =
        package['price'] != null
            ? '\$${package['price']}'
            : 'Contact';

    return LayoutBuilder(
      builder: (context, constraints) {
        final double cardWidth =
            constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : 170.0;

        final bool isCompact = cardWidth < 160;

        final double headerHeight =
            (cardWidth * 0.72).clamp(115.0, 155.0);

        final double avatarSize =
            (headerHeight * 0.72).clamp(80.0, 112.0);

        final double contentPadding =
            isCompact ? 10.0 : 12.0;

        final double titleSize =
            (cardWidth * 0.08).clamp(13.0, 16.0);

        final double labelSize =
            (cardWidth * 0.058).clamp(10.0, 12.0);

        final double descSize =
            (cardWidth * 0.064).clamp(10.5, 12.5);

        final double priceSize =
            (cardWidth * 0.095).clamp(15.0, 19.0);

        final double buttonHeight =
            isCompact ? 32.0 : 36.0;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFEFEFEF),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ================= IMAGE =================

                Container(
                  height: headerHeight,
                  color: const Color(0xFFF3EFEA),
                  child: Center(
                    child: Container(
                      width: avatarSize,
                      height: avatarSize,
                      clipBehavior: Clip.antiAlias,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                      ),
                      child: image.isNotEmpty
                          ? AppImage(
                              imageUrl: image,
                              width: avatarSize,
                              height: avatarSize,
                              fit: BoxFit.cover,
                              fallback: Icon(
                                Icons.image,
                                size: avatarSize * 0.4,
                                color: Colors.grey,
                              ),
                            )
                          : Icon(
                              Icons.image,
                              size: avatarSize * 0.4,
                              color: Colors.grey,
                            ),
                    ),
                  ),
                ),

                // ================= TITLE =================

                Padding(
                  padding: EdgeInsets.fromLTRB(
                    contentPadding,
                    contentPadding,
                    contentPadding,
                    6,
                  ),
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: titleSize,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFB33A0F),
                      height: 1.2,
                    ),
                  ),
                ),

                // ================= DESCRIPTION =================
                // Flexible area prevents long descriptions
                // from pushing the price and button outside.

                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: contentPadding,
                    ),
                    child: formattedDescription.isNotEmpty
                        ? SingleChildScrollView(
                            physics:
                                const ClampingScrollPhysics(),
                            child: Text(
                              formattedDescription,
                              style: TextStyle(
                                fontSize: descSize,
                                color: const Color(0xFF333333),
                                height: 1.4,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),

                // ================= PRICE + BUTTON =================

                Padding(
                  padding: EdgeInsets.fromLTRB(
                    contentPadding,
                    8,
                    contentPadding,
                    contentPadding,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Starts at',
                        style: TextStyle(
                          fontSize: labelSize,
                          color: Colors.grey.shade600,
                        ),
                      ),

                      Text(
                        price,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: priceSize,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFFA6400),
                        ),
                      ),

                      const SizedBox(height: 8),

                      SizedBox(
                        width: double.infinity,
                        height: buttonHeight,
                        child: ElevatedButton(
                          onPressed: onBookNow,
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFFFA6400),
                            elevation: 0,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(8),
                            ),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Book Now',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize:
                                    isCompact ? 11.0 : 12.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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
