// lib/components/home/about_section.dart

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../constants.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({
    super.key,
  });

  static final Uri _aboutUsUrl = Uri.parse(
    'https://meroguru.com/about-us',
  );

  Future<void> _openAboutUs(
    BuildContext context,
  ) async {
    try {
      final opened = await launchUrl(
        _aboutUsUrl,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && context.mounted) {
        _showError(context);
      }
    } catch (error) {
      debugPrint(
        'OPEN ABOUT US ERROR: $error',
      );

      if (context.mounted) {
        _showError(context);
      }
    }
  }

  void _showError(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to open the About Us page.',
            style: TextStyle(
              color: Colors.white,
            ),
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
      ),
      child: Column(
        children: [
          const Text(
            'About MeroGuru',
            style: TextStyle(
              color: AppColors.orangeMain,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Your Trusted Spiritual Companion',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'MeroGuru.com is your trusted platform for accessing verified, experienced Gurus and religious service providers—no matter where you are in the world.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 30),

          OutlinedButton(
            onPressed: () {
              _openAboutUs(context);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor:
                  AppColors.orangeMain,
              side: const BorderSide(
                color: AppColors.orangeMain,
              ),
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 26,
                vertical: 14,
              ),
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(30),
              ),
            ),
            child: const Text(
              'Know More',
            ),
          ),

          const SizedBox(height: 30),

          Image.asset(
            'lib/assets/images/guru.png',
            height: 260,
          ),
        ],
      ),
    );
  }
}