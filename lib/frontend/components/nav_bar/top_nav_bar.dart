import 'package:flutter/material.dart';

import '../../../constants.dart';
import '../../../backend/services/auth_service.dart';
import '../../../backend/services/cart_notifier.dart';
import '../../../routes/app_routes.dart';
import '../../pages/auth_user/login_screen.dart';
import '../../pages/auth_user/profile_screen.dart';
import 'hamburger_overlay.dart';

enum NavBarStyle {
  BrandedLight,
  DarkAuth,
  MinimalAccent,
  TransAuth,
  Shop,
}

class CustomTopNavBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final String? logoAsset;
  final NavBarStyle style;
  final bool showMenu;
  final bool showBack;
  final bool showProfile;
  final bool showSettings;
  final bool showBookings;
  final bool showCart;
  final bool showHelp;

  final List<Widget>? actions;

  const CustomTopNavBar({
    super.key,
    required this.title,
    this.logoAsset,
    this.style = NavBarStyle.BrandedLight,
    this.showMenu = false,
    this.showBack = false,
    this.showProfile = false,
    this.showSettings = false,
    this.showBookings = false,
    this.showHelp = false,
    this.showCart = false,
    this.actions,
  });

  // ============================================================
  // HAMBURGER MENU
  // ============================================================

  void _openHamburgerMenu(BuildContext context) {
  Navigator.push(
    context,
    PageRouteBuilder(
      opaque: false,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      transitionDuration: const Duration(milliseconds: 500),
      reverseTransitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (context, _, __) => const HamburgerOverlay(),
      transitionsBuilder: (
        context,
        animation,
        secondaryAnimation,
        child,
      ) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );

        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.0, 1.0), // Slides up from the bottom
            end: Offset.zero,
          ).animate(curvedAnimation),
          child: child,
        );
      },
    ),
  );
}

  // ============================================================
  // PROFILE
  // ============================================================

  Future<void> _handleProfileTap(
    BuildContext context,
  ) async {
    final loggedIn =
        await AuthService.isLoggedIn();

    if (!context.mounted) return;

    if (loggedIn) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const ProfileScreen(),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const LoginScreen(),
        ),
      );
    }
  }

  // ============================================================
  // CART
  // ============================================================

  Widget _buildCartButton(
    BuildContext context,
    Color iconAndTextColor,
  ) {
    return AnimatedBuilder(
    animation: cartNotifier,
    builder: (context, child) {
      final cartCount = cartNotifier.itemCount;
        return Stack(
          clipBehavior: Clip.none,
          children: [

            // ---------------- CART ICON ----------------

            IconButton(
              icon: Icon(
                Icons.shopping_bag_outlined,
                color: iconAndTextColor,
              ),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.cart,
                );
              },
            ),

            // ---------------- BADGE ----------------

            if (cartCount > 0)
              Positioned(
                top: 6,
                right: 5,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  constraints:
                      const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  decoration:
                      BoxDecoration(
                    color:
                        AppColors.maroonRed,
                    borderRadius:
                        BorderRadius.circular(
                      10,
                    ),
                    border: Border.all(
                      color: Colors.white,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    cartCount > 9
                        ? '9+'
                        : cartCount.toString(),
                    style:
                        const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight:
                          FontWeight.bold,
                    ),
                    textAlign:
                        TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    Color appBarBgColor;
    Color iconAndTextColor;
    double elevationValue;
    

    switch (style) {
      case NavBarStyle.DarkAuth:
        appBarBgColor = Colors.black;
        iconAndTextColor =
            Colors.white;
        elevationValue = 0.0;
        break;

      case NavBarStyle.MinimalAccent:
        appBarBgColor =
            AppColors.orangeMain;
        iconAndTextColor =
            Colors.white;
        elevationValue = 2.0;
        break;

      case NavBarStyle.BrandedLight:
        appBarBgColor = AppColors.bg;
        iconAndTextColor =
            AppColors.textDark;
        elevationValue = 0.0;
        break;

        case NavBarStyle.Shop:
        appBarBgColor = AppColors.orangeMain;
        iconAndTextColor = Colors.white;
        elevationValue = 0.0;
        break;

      case NavBarStyle.TransAuth:
      default:
        appBarBgColor =
            Colors.transparent;
        iconAndTextColor =
            Colors.black;
        elevationValue = 0.0;
        break;
    }

    return AppBar(
      backgroundColor:
          appBarBgColor,
      elevation: elevationValue,
      centerTitle: true,

      iconTheme: IconThemeData(
        color: iconAndTextColor,
      ),

      // ========================================================
      // LEADING
      // ========================================================

      leading: showBack
          ? IconButton(
              icon: const Icon(
                Icons.arrow_back,
              ),
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacementNamed(context, '/');
                }
              },
            )
          : (showMenu
              ? IconButton(
                  icon: Icon(
                    Icons.menu,
                    color: iconAndTextColor,
                  ),
                  onPressed: () => _openHamburgerMenu(context),
                )
              : null),

     // ========================================================
      // TITLE
      // ========================================================

      title: logoAsset != null
          ? ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.45,
                maxHeight: kToolbarHeight - 14,
              ),
              child: Image.asset(
                logoAsset!,
                height: (MediaQuery.sizeOf(context).width * 0.095)
                    .clamp(32.0, 42.0),
                fit: BoxFit.contain,
              ),
            )
          : Text(
              title,
              style: TextStyle(
                color: style == NavBarStyle.BrandedLight
                    ? AppColors.orangeMain
                    : iconAndTextColor,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),

      // ========================================================
      // ACTIONS
      // ========================================================

      actions: [

        ...(actions ?? []),

        // ------------------------------------------------------
        // SETTINGS
        // ------------------------------------------------------

        if (showSettings)
          IconButton(
            icon: Icon(
              Icons.settings,
              color:
                  iconAndTextColor,
            ),
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.settings,
              );
            },
          ),

        // ------------------------------------------------------
        // CART
        // ------------------------------------------------------

        if (showCart)
          _buildCartButton(
            context,
            iconAndTextColor,
          ),

        // ------------------------------------------------------
        // BOOKINGS
        // ------------------------------------------------------

        if (showBookings)
          IconButton(
            icon: Icon(
              Icons
                  .calendar_month_outlined,
              color:
                  iconAndTextColor,
            ),
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.bookings,
              );
            },
          ),

        // ------------------------------------------------------
        // PROFILE
        // ------------------------------------------------------

        if (showProfile)
          IconButton(
            icon: Icon(
              Icons.account_circle,
              color:
                  iconAndTextColor,
            ),
            onPressed: () =>
                _handleProfileTap(
              context,
            ),
          ),

        if (showHelp)
          IconButton(
            icon: Icon(
              Icons.help_outline,
              color:
                  iconAndTextColor,
            ),
           onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.supportHelp,
              );
            },
          ),
      ],
    );
  }

  @override
  Size get preferredSize =>
      const Size.fromHeight(
        kToolbarHeight,
      );
}