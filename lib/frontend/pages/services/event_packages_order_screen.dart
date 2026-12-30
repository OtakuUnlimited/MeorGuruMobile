import 'package:flutter/material.dart';
import '../../components/form/event_package_form.dart';
import '../../components/nav_bar/top_nav_bar.dart';
import '../../../constants.dart';

class EventPackagesOrderScreen
    extends StatelessWidget {
  final Map<String, dynamic>
      eventPackageData;

  const EventPackagesOrderScreen({
    super.key,
    required this.eventPackageData,
  });

  @override
  Widget build(BuildContext context) {
    final String title =
        eventPackageData['title']
                ?.toString() ??
            'Event Package';

    final String image =
        eventPackageData['image']
                ?.toString() ??
            '';

    final String price =
        eventPackageData['price']
                ?.toString() ??
            '0';

    return Scaffold(
      backgroundColor:
          AppColors.bg,

      appBar: const CustomTopNavBar(
        title: 'Mero Guru',
        showBack: true,
        style: NavBarStyle.BrandedLight,
      ),

      body:
          SingleChildScrollView(
        padding:
            const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.center,

          children: [
            // ==========================================
            // IMAGE
            // ==========================================

            Center(
              child:
                  Container(
                width: 140,
                height: 140,

                decoration:
                    BoxDecoration(
                  shape:
                      BoxShape.circle,

                  border:
                      Border.all(
                    color:
                        Colors.white,
                    width: 2,
                  ),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withValues(
                        alpha: 0.05,
                      ),
                      blurRadius:
                          10,
                      offset:
                          const Offset(
                        0,
                        4,
                      ),
                    ),
                  ],
                ),

                child:
                    ClipOval(
                  child:
                      image.isNotEmpty
                          ? Image.network(
                              image,
                              fit: BoxFit
                                  .cover,
                              errorBuilder:
                                  (
                                _,
                                __,
                                ___,
                              ) {
                                return const Icon(
                                  Icons
                                      .auto_awesome,
                                  size:
                                      60,
                                  color:
                                      Color(
                                    0xFFFA6400,
                                  ),
                                );
                              },
                            )
                          : const Icon(
                              Icons
                                  .auto_awesome,
                              size: 60,
                              color:
                                  Color(
                                0xFFFA6400,
                              ),
                            ),
                ),
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            // ==========================================
            // TITLE
            // ==========================================

            Text(
              title,
              textAlign:
                  TextAlign.center,

              style:
                  const TextStyle(
                fontSize: 28,
                fontWeight:
                    FontWeight.bold,
                color:
                    Color(0xFFFA6400),
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            // ==========================================
            // PRICE
            // ==========================================

            Text(
              '\$$price',

              style:
                  const TextStyle(
                fontSize: 18,
                fontWeight:
                    FontWeight.bold,
                color:
                    Colors.black87,
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            // ==========================================
            // EVENT FORM
            // ==========================================

            EventPackageForm(
              eventPackageData:
                  eventPackageData,

              onPaymentSubmit: () {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Event booking payment completed successfully.',
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                      backgroundColor: Colors.green,
                      behavior:
                          SnackBarBehavior.floating,
                    ),
                  );
              },
            ),

            const SizedBox(
              height: 24,
            ),
          ],
        ),
      ),
    );
  }
}