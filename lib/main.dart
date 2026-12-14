import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stripe/flutter_stripe.dart'
    as stripe;

import 'constants.dart';
import 'routes/app_routes.dart';
import 'backend/services/auth_service.dart';
import 'backend/services/cart_notifier.dart';
import 'package:google_fonts/google_fonts.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Stripe publishable key.
  // A pk_test key is safe for client-side use.
  stripe.Stripe.publishableKey =
      'pk_test_51NzwtfGMKZucybpY6Eoc1imXAcgK7bje4CKl8flvauEHMcbAIEdUzsZ1AI5gWECpBgnyiVL5dbtcmo4E4REaOUU900Xyux5H9o';

  stripe.Stripe.urlScheme = 'meroguru';

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  await stripe.Stripe.instance
      .applySettings();

  // Restore the saved token before making
  // any authenticated API request.
  await AuthService.initializeAuth();

  final isLoggedIn =
      await AuthService.isLoggedIn();

  if (isLoggedIn) {
    await cartNotifier.refresh();
  } else {
    cartNotifier.clearAfterLogout();
  }

  runApp(const MeroGuruApp());
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox.expand(
        child: Image.asset(
          'lib/assets/images/main-logo.png',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class MeroGuruApp extends StatelessWidget {
  const MeroGuruApp({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mero Guru',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        primaryColor:
            AppColors.orangeMain,
        scaffoldBackgroundColor:
            AppColors.bg,
        fontFamily: 'poppins',
        textTheme: GoogleFonts.poppinsTextTheme(),
        colorScheme:
            ColorScheme.fromSeed(
          seedColor:
              AppColors.orangeMain,
        ),
        useMaterial3: true,
      ),

      initialRoute: AppRoutes.home,
      routes: AppRoutes.routes,
      onGenerateRoute:
          AppRoutes.onGenerateRoute,
    );
  }
}