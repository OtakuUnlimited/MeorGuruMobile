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

    // Use explicit finite dimensions when provided; otherwise cap at 600px
    // so full-width cards still decode crisp without blocking the UI thread.
    int? cacheW = (width != null && width!.isFinite && width! > 0)
        ? (width! * dpr).round().clamp(64, 1200)
        : null;
    int? cacheH = (height != null && height!.isFinite && height! > 0)
        ? (height! * dpr).round().clamp(64, 1200)
        : null;

    if (cacheW == null && cacheH == null) {
      cacheW = (320 * dpr).round().clamp(240, 900);
    } else if (cacheW != null && cacheH != null) {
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
  }
}