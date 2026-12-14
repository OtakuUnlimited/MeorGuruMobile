import 'package:flutter/material.dart';

class AppImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? fallback;

  const AppImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return fallback ?? const Icon(Icons.image_not_supported_outlined);
    }

    final dpr = MediaQuery.devicePixelRatioOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        // 1. Only use finite dimensions (ignore double.infinity)
        final double? targetW = (width != null && width!.isFinite)
            ? width
            : (constraints.hasBoundedWidth && constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : null);

        final double? targetH = (height != null && height!.isFinite)
            ? height
            : (constraints.hasBoundedHeight && constraints.maxHeight.isFinite
                ? constraints.maxHeight
                : null);

        // 2. Convert to physical pixels safely
        int? cacheW = (targetW != null && targetW > 0)
            ? (targetW * dpr).round().clamp(64, 1200)
            : null;
        int? cacheH = (targetH != null && targetH > 0)
            ? (targetH * dpr).round().clamp(64, 1200)
            : null;

        // Keep only the larger dimension so aspect ratio is preserved
        if (cacheW != null && cacheH != null) {
          if (cacheW >= cacheH) {
            cacheH = null;
          } else {
            cacheW = null;
          }
        }

        return Image.network(
          imageUrl,
          width: width,
          height: height,
          fit: fit,
          cacheWidth: cacheW,
          cacheHeight: cacheH,
          errorBuilder: (context, error, stackTrace) {
            return fallback ?? const Icon(Icons.broken_image_outlined);
          },
        );
      },
    );
  }
}