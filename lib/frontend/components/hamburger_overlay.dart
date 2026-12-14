import 'package:flutter/material.dart';
import '../../constants.dart';
import 'category_grid_view.dart';
import '../../routes/app_routes.dart';

class HamburgerOverlay extends StatelessWidget {
  const HamburgerOverlay({super.key});

  @override
  Widget build(BuildContext context) {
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
                color: AppColors.orangeBg,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  /// Header
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Image.asset(
                            'lib/assets/images/main-logo.png', // Replace with your asset path
                            height: (MediaQuery.sizeOf(context).width * 0.11).clamp(36.0, 56.0),
                            fit: BoxFit.contain,
                            alignment: Alignment.centerLeft,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: AppColors.black,
                          ),
                          onPressed: () =>
                              Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),

              

                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          /// QUICK LINKS
                          const Text(
                            "BROWSE",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 16),

                          GridView.count(
                            shrinkWrap: true,
                            physics:
                                const NeverScrollableScrollPhysics(),
                            crossAxisCount: 3,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 16,
                            children: [
                              _buildQuickLinkItem(
                                context,
                                Icons.home,
                                "Home",
                                () {
                                  Navigator.pop(context);
                                  Navigator.pushNamed(
                                    context,
                                    '/',
                                  );
                                },
                              ),

                              _buildQuickLinkItem(
                                context,
                                Icons.star_outline,
                                "Astrology\nServices",
                                () {
                                  Navigator.pop(context);
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.astrology,
                                  );
                                },
                              ),

                              _buildQuickLinkItem(
                                context,
                                Icons.calendar_today,
                                "Auspicious\nDays",
                                () {
                                  Navigator.pop(context);
                                  Navigator.pushNamed(
                                    context,
                                    '/auspicious-days',
                                  );
                                },
                              ),

                              _buildQuickLinkItem(
                                context,
                                Icons.book_outlined,
                                "MeroGuru\nBlogs",
                                () {
                                  Navigator.pop(context);
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.blogs,
                                  );
                                },
                              ),

                              _buildQuickLinkItem(
                                context,
                                Icons.chat_bubble_outline,
                                "Ask\nMeroGuru",
                                () {
                                  Navigator.pop(context);
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.askMeroGuru,
                                  );
                                },
                              ),

                              _buildQuickLinkItem(
                                context,
                                Icons.notifications_none,
                                "Online\nPuja",
                                () {
                                  Navigator.pop(context);
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.onlinePuja,
                                  );
                                },
                              ),

                              _buildQuickLinkItem(
                                context,
                                Icons.shopping_bag_outlined,
                                "Shop",
                                () {
                                  Navigator.pop(context);
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.shop,
                                  );
                                },
                              ),

                              _buildQuickLinkItem(
                                context,
                                Icons.wb_sunny_outlined,
                                "Patro",
                                () {
                                  Navigator.pop(context);
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.patro,
                                  );
                                },
                              ),

                              _buildQuickLinkItem(
                                context,
                                Icons.person_outline,
                                "Find Gurus",
                                () {
                                  Navigator.pop(context);
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.guru,
                                  );
                                },
                              ),

                              // _buildQuickLinkItem(
                              //   context,
                              //   Icons.account_circle_outlined,
                              //   "Profile",
                              //   () {
                              //     Navigator.pop(context);
                              //     Navigator.pushNamed(
                              //       context,
                              //       AppRoutes.profile,
                              //     );
                              //   },
                              // ),

                              // _buildQuickLinkItem(
                              //   context,
                              //   Icons.support_agent,
                              //   "Support/Help",
                              //   () {
                              //     Navigator.pop(context);
                              //     Navigator.pushNamed(
                              //       context,
                              //       AppRoutes.supportHelp,
                              //     );
                              //   },
                              // ),
                            ],
                          ),
                            const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                            ),

                            const Text(
                            "YOUR ACCOUNT",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 16),

                          ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: 3,
                          separatorBuilder: (context, index) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final items = [
                              (
                                icon: Icons.account_circle_outlined,
                                title: "Profile",
                                onTap: () {
                                  Navigator.pop(context);
                                  Navigator.pushNamed(context, AppRoutes.profile);
                                },
                              ),
                              (
                                icon: Icons.support_agent,
                                title: "Support / Help",
                                onTap: () {
                                  Navigator.pop(context);
                                  Navigator.pushNamed(context, AppRoutes.supportHelp);
                                },
                              ),
                              (
                                icon: Icons.settings_outlined,
                                title: "Settings",
                                onTap: () {
                                  Navigator.pop(context);
                                  Navigator.pushNamed(context, '/settings'); // Replace with your route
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



                          // const Padding(
                          //   padding: EdgeInsets.symmetric(
                          //     vertical: 16,
                          //   ),
                          //   child: Divider(
                          //     color: AppColors.borderGray,
                          //     thickness: 1,
                          //   ),
                          // ),

                          // /// RELATED SERVICES
                          // const Text(
                          //   "Related Services",
                          //   style: TextStyle(
                          //     fontSize: 16,
                          //     fontWeight: FontWeight.bold,
                          //   ),
                          // ),

                          // const SizedBox(height: 16),

                          // CategoryGridView(
                          //   crossAxisCount: 3,
                          //   childAspectRatio: 1.10,
                          //   isCompact: true,
                          //   shrinkWrap: true,
                          //   physics:
                          //       const NeverScrollableScrollPhysics(),
                          //   onCategoryTap: (category) {
                          //     Navigator.pop(context);

                          //     Navigator.pushNamed(
                          //       context,
                          //       '/services-by-category',
                          //       arguments: {
                          //         'slug': category['slug'],
                          //         'title': category['title'],
                          //       },
                          //     );
                          //   },
                          // ),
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child:  Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
            ),
        child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children:
         [
          
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: AppColors.orangeMain,
              size: 26,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.black,
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      )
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
          // 1. Leading Icon with background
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

          // 2. Responsive Title Text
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

          // 3. Trailing Arrowhead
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