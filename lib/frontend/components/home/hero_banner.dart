import 'package:flutter/material.dart';
import '../../../constants.dart';

class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isWide = screenWidth >= 600;

    final double titleSize = screenWidth < 360
        ? 20.0
        : (isWide ? 28.0 : 24.0);
    final double subtitleSize = screenWidth < 360
        ? 26.0
        : (isWide ? 40.0 : 32.0);
    final double verticalPad = isWide ? 76.0 : 56.0;

    const List<Shadow> textShadows = [
      Shadow(
        offset: Offset(0, 2),
        blurRadius: 8,
        color: Color.fromARGB(65, 0, 0, 0),
      ),
    ];

    return SizedBox(
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Image.asset(
              'lib/assets/images/main-banner.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.maroonRed,
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                   Colors.black.withValues(alpha: 0.10),
                   Colors.black.withValues(alpha: 0.25),
                   Colors.black.withValues(alpha: 0.35),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              vertical: verticalPad,
              horizontal: isWide ? 32.0 : 20.0,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Find The Best Guru",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: titleSize,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.3,
                      shadows: textShadows,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Anywhere in Australia",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: subtitleSize,
                      fontWeight: FontWeight.w800,
                      color: AppColors.orangeMain,
                      height: 1.15,
                      shadows: textShadows,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/guru',
                      );
                    },
                    icon: const Icon(Icons.search, size: 20),
                    label: const Text("Find a Guru"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orangeMain,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shadowColor: Colors.black.withValues(alpha: 0.35),
                      textStyle: TextStyle(
                        fontSize: isWide ? 16 : 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 30 : 24,
                        vertical: isWide ? 16 : 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
