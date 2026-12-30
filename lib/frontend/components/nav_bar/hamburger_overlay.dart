import 'package:flutter/material.dart';
import '../../../constants.dart';
import '../../../routes/app_routes.dart';
import '../../../backend/services/auth_service.dart';
import '../../pages/auth_user/login_screen.dart';
import '../../pages/auth_user/profile_screen.dart';

class HamburgerOverlay extends StatelessWidget {
  const HamburgerOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isCompact = screenWidth < 360;
    final bool isWide = screenWidth >= 600;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          /// Close overlay when tapping outside
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.transparent,
            ),
          ),

          /// Menu Sheet
          SafeArea(
            child: Container(
              margin: const EdgeInsets.only(top: kToolbarHeight),
              decoration: const BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  /// Header
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 20 : 14,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Image.asset(
                            'lib/assets/images/main-logo.png',
                            height: (screenWidth * 0.10).clamp(34.0, 48.0),
                            fit: BoxFit.contain,
                            alignment: Alignment.centerLeft,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: AppColors.black,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),

                  Flexible(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 12 : (isWide ? 20 : 16),
                        vertical: isCompact ? 10 : 14,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// QUICK LINKS
                          Text(
                            "BROWSE",
                            style: TextStyle(
                              fontSize: isCompact ? 13.5 : 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          LayoutBuilder(
                            builder: (context, constraints) {
                              final double availableWidth = constraints.maxWidth;
                              // More columns on wide screens, trimmed spacing & compact height
                              final int columns = isWide
                                  ? (availableWidth / 115.0).floor().clamp(4, 6)
                                  : 3;
                              final double spacing = isCompact ? 6.0 : (isWide ? 8.0 : 8.0);
                              final double aspectRatio =
                                  isWide ? 1.32 : (isCompact ? 1.08 : 1.15);

                              final quickLinks = [
                                (
                                  icon: Icons.home,
                                  title: "Home",
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.pushNamed(context, '/');
                                  },
                                ),
                                (
                                  icon: Icons.star_outline,
                                  title: "Astrology\nServices",
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.astrology,
                                    );
                                  },
                                ),
                                (
                                  icon: Icons.calendar_today,
                                  title: "Auspicious\nDays",
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.pushNamed(
                                      context,
                                      '/auspicious-days',
                                    );
                                  },
                                ),
                                (
                                  icon: Icons.book_outlined,
                                  title: "MeroGuru\nBlogs",
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.blogs,
                                    );
                                  },
                                ),
                                (
                                  icon: Icons.chat_bubble_outline,
                                  title: "Ask\nMeroGuru",
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.askMeroGuru,
                                    );
                                  },
                                ),
                                (
                                  icon: Icons.notifications_none,
                                  title: "Online\nPuja",
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.onlinePuja,
                                    );
                                  },
                                ),
                                (
                                  icon: Icons.shopping_bag_outlined,
                                  title: "Shop",
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.shop,
                                    );
                                  },
                                ),
                                (
                                  icon: Icons.wb_sunny_outlined,
                                  title: "Patro",
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.patro,
                                    );
                                  },
                                ),
                                (
                                  icon: Icons.person_outline,
                                  title: "Find Gurus",
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.guru,
                                    );
                                  },
                                ),
                              ];

                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: quickLinks.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: spacing,
                                  mainAxisSpacing: spacing,
                                  childAspectRatio: aspectRatio,
                                ),
                                itemBuilder: (context, index) {
                                  final item = quickLinks[index];
                                  return _buildQuickLinkItem(
                                    context,
                                    item.icon,
                                    item.title,
                                    item.onTap,
                                  );
                                },
                              );
                            },
                          ),

                          const SizedBox(height: 18),

                          Text(
                            "YOUR ACCOUNT",
                            style: TextStyle(
                              fontSize: isCompact ? 13.5 : 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: 3,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final items = [
                                (
                                  icon: Icons.account_circle_outlined,
                                  title: "Profile",
                                  onTap: () async {
                                    final navigator = Navigator.of(context);
                                    final loggedIn = await AuthService.isLoggedIn();

                                    navigator.pop();
                                    navigator.push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            loggedIn ? const ProfileScreen() : const LoginScreen(),
                                      ),
                                    );
                                  },
                                ),
                                (
                                  icon: Icons.support_agent,
                                  title: "Support / Help",
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.supportHelp,
                                    );
                                  },
                                ),
                                (
                                  icon: Icons.settings_outlined,
                                  title: "Settings",
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.pushNamed(context, '/settings');
                                  },
                                ),
                              ];

                              final item = items[index];
                              return _buildPageListItem(
                                context,
                                item.icon,
                                item.title,
                                item.onTap,
                              );
                            },
                          ),
                        ],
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

  Widget _buildQuickLinkItem(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isCompact = screenWidth < 360;
    final bool isWide = screenWidth >= 600;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 4 : (isWide ? 6 : 5),
          vertical: isCompact ? 5 : (isWide ? 6 : 6),
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: AppColors.orangeMain,
              size: isCompact ? 19 : (isWide ? 20 : 21),
            ),
            SizedBox(height: isCompact ? 3 : 4),
            Flexible(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isCompact ? 10.0 : (isWide ? 10.5 : 10.5),
                  fontWeight: FontWeight.w500,
                  color: AppColors.black,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildPageListItem(
  BuildContext context,
  IconData icon,
  String title,
  VoidCallback onTap,
) {
  final screenWidth = MediaQuery.sizeOf(context).width;
  final isCompact = screenWidth < 360;

  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 12 : 14,
        vertical: isCompact ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.borderGray.withValues(alpha: 0.35),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isCompact ? 8 : 10),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: AppColors.orangeMain,
              size: isCompact ? 20 : 22,
            ),
          ),
          SizedBox(width: isCompact ? 12 : 14),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: isCompact ? 13.5 : 15,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: isCompact ? 14 : 16,
            color: Colors.black45,
          ),
        ],
      ),
    ),
  );
}