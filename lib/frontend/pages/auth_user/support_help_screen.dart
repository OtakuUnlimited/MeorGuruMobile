import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../backend/services/faq_services.dart';
import '../../../backend/services/stripe_payment_services.dart';
import '../../components/nav_bar/top_nav_bar.dart';
import '../../components/utils/skeleton_box.dart';

class SupportHelpScreen extends StatefulWidget {
  const SupportHelpScreen({super.key});

  @override
  State<SupportHelpScreen> createState() => _SupportHelpScreenState();
}

class _SupportHelpScreenState extends State<SupportHelpScreen> {
  final FaqService _faqService = FaqService();
  final GlobalKey<FormState> _contactFormKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _donationController = TextEditingController();

  final ScrollController _faqScrollController = ScrollController();

  static const String _supportPhone = '+61412345678';
  static const String _supportEmail = 'support@meroguru.com';

  String _selectedCountryCode = '+61';
  bool _submittingMessage = false;
  bool _loadingFaqs = true;
  int? _selectedCategoryId;

  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _allFaqs = [];
  List<Map<String, dynamic>> _displayedFaqs = [];

  final List<double> _donationAmounts = [10, 15, 50];
  int _selectedDonationIndex = 2; // Default selected $50
  bool _processingDonation = false;

  @override
  void initState() {
    super.initState();
    _loadFaqData();
  }

  @override
  void dispose() {
    _donationController.dispose();
    _faqScrollController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  int _asInt(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;

  double? _getDonationAmount() {
    final customText = _donationController.text.trim();

    if (customText.isNotEmpty) {
      final customAmount = double.tryParse(customText);
      if (customAmount != null && customAmount > 0) {
        return customAmount;
      }
      return null;
    }

    if (_selectedDonationIndex >= 0 &&
        _selectedDonationIndex < _donationAmounts.length) {
      return _donationAmounts[_selectedDonationIndex];
    }

    return null;
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _makeDonation() async {
    if (_processingDonation) return;

    final amount = _getDonationAmount();

    if (amount == null || amount < 1) {
      _showErrorMessage('Please select or enter a valid donation amount.');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _processingDonation = true;
    });

    try {
      final paymentIntentId = await StripePaymentService.instance.makeDonation(
        amount: amount,
      );

      if (!mounted) return;
      if (paymentIntentId == null) return;

      _showSuccessMessage('Thank you! Your donation was successful.');
      _donationController.clear();

      setState(() {
        _selectedDonationIndex = 2;
      });
    } catch (error, stackTrace) {
      debugPrint('DONATION ERROR: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;
      _showErrorMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _processingDonation = false;
        });
      }
    }
  }

  Future<void> _loadFaqData() async {
    try {
      final results = await Future.wait([
        _faqService.fetchFaqCategories(),
        _faqService.fetchFaqs(),
      ]);

      if (!mounted) return;

      final categories = List<Map<String, dynamic>>.from(results[0]);
      final faqs = List<Map<String, dynamic>>.from(results[1]);

      categories.sort(
        (a, b) => _asInt(a['position']).compareTo(_asInt(b['position'])),
      );
      faqs.sort(
        (a, b) => _asInt(a['position']).compareTo(_asInt(b['position'])),
      );

      setState(() {
        _categories = categories;
        _allFaqs = faqs;
        _loadingFaqs = false;

        if (_categories.isNotEmpty) {
          _selectedCategoryId = _asInt(_categories.first['id']);
          _filterFaqs(_selectedCategoryId!, updateState: false);
        } else {
          _displayedFaqs = List<Map<String, dynamic>>.from(_allFaqs);
        }
      });
    } catch (error, stackTrace) {
      debugPrint('FAQ PAGE ERROR: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;
      setState(() => _loadingFaqs = false);
    }
  }

  Future<void> _submitContactMessage() async {
    if (_submittingMessage) return;

    FocusScope.of(context).unfocus();

    if (!(_contactFormKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _submittingMessage = true;
    });

    try {
      final response = await _faqService.submitMessage(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        countryCode: _selectedCountryCode,
        phone: _phoneController.text.trim(),
        message: _messageController.text.trim(),
      );

      debugPrint('SUBMIT MESSAGE RESPONSE: $response');

      if (!mounted) return;

      final status = int.tryParse(response['status']?.toString() ?? '');

      if (status != 200) {
        throw Exception(
          response['message']?.toString() ?? 'Unable to submit your message.',
        );
      }

      _showSuccessMessage(
        response['message']?.toString() ?? 'Message submitted successfully.',
      );

      _contactFormKey.currentState?.reset();
      _nameController.clear();
      _emailController.clear();
      _phoneController.clear();
      _messageController.clear();

      setState(() {
        _selectedCountryCode = '+977';
      });
    } catch (error, stackTrace) {
      debugPrint('SUBMIT MESSAGE ERROR: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;
      _showErrorMessage(
        error
            .toString()
            .replaceFirst('Exception: ', '')
            .replaceFirst('HttpException: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          _submittingMessage = false;
        });
      }
    }
  }

  Future<void> _callSupport() async {
    final phone = _supportPhone.replaceAll(RegExp(r'\s+'), '');
    final uri = Uri.parse('tel:$phone');

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && mounted) {
        _showErrorMessage('Unable to open the phone application.');
      }
    } catch (error) {
      if (!mounted) return;
      _showErrorMessage('Unable to call support.');
    }
  }

  Future<void> _emailSupport() async {
    final uri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      queryParameters: {
        'subject': 'Mero Guru Support Request',
        'body': 'Hello Mero Guru Support,\n\n',
      },
    );

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && mounted) {
        _showErrorMessage('Unable to open an email application.');
      }
    } catch (error) {
      if (!mounted) return;
      _showErrorMessage('Unable to open an email application.');
    }
  }

  void _filterFaqs(int categoryId, {bool updateState = true}) {
    final filtered = _allFaqs.where((faq) {
      return _asInt(faq['category_id']) == categoryId;
    }).toList();

    if (updateState) {
      setState(() {
        _selectedCategoryId = categoryId;
        _displayedFaqs = filtered;
      });
    } else {
      _displayedFaqs = filtered;
    }
  }

  IconData _categoryIcon(String slug) {
    switch (slug) {
      case 'general-questions':
        return Icons.logout;
      case 'login-issues':
        return Icons.help_outline;
      case 'online-puja':
        return Icons.auto_awesome;
      case 'astrology-services':
        return Icons.star_outline;
      default:
        return Icons.help_outline;
    }
  }

  int _resolveCategoryColumns(double width) {
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  // ============================================================
  // SKELETON LOADING
  // ============================================================

  Widget _buildCategoryGridSkeleton({
    required int columns,
    int itemCount = 4,
  }) {
    final int safeCount = itemCount < 2 ? 2 : itemCount;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: safeCount,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 58,
      ),
      itemBuilder: (_, __) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Row(
          children: [
            SkeletonBox(width: 22, height: 22, shape: BoxShape.circle),
            SizedBox(width: 10),
            Expanded(
              child: SkeletonBox(height: 14, borderRadius: 6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqListSkeleton({int itemCount = 4}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 2),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: List.generate(
          itemCount,
          (index) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: SkeletonBox(height: 14, borderRadius: 6),
                    ),
                    SizedBox(width: 12),
                    SkeletonBox(width: 18, height: 18, borderRadius: 6),
                  ],
                ),
                if (index == 0) ...const [
                  SizedBox(height: 12),
                  SkeletonBox(height: 12, borderRadius: 6),
                  SizedBox(height: 6),
                  SkeletonBox(width: 210, height: 12, borderRadius: 6),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isWide = screenWidth >= 600;
    final bool isDesktop = screenWidth >= 900;
    final double horizontalPadding = isWide ? 24 : 16;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: const CustomTopNavBar(
        title: 'Mero Guru',
        style: NavBarStyle.BrandedLight,
        showBack: true,
        showCart: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: isWide ? 20 : 12,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Page Title
                Text(
                  'Support/ Help',
                  style: TextStyle(
                    fontSize: isWide ? 30 : 26,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFFA6400),
                  ),
                ),
                const SizedBox(height: 12),

                // Responsive FAQ Category Grid
                LayoutBuilder(
                  builder: (context, constraints) {
                    final int columns =
                        _resolveCategoryColumns(constraints.maxWidth);

                    if (_loadingFaqs) {
                      return _buildCategoryGridSkeleton(
                        columns: columns,
                        itemCount: isDesktop ? 4 : 4,
                      );
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _categories.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        mainAxisExtent: isWide ? 62 : 58,
                      ),
                      itemBuilder: (context, index) {
                        final category = _categories[index];
                        final categoryId = _asInt(category['id']);
                        final slug = category['slug']?.toString() ?? '';
                        final isHighlighted =
                            _selectedCategoryId == categoryId;

                        return InkWell(
                          onTap: () => _filterFaqs(categoryId),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isHighlighted
                                  ? const Color(0xFFA13E00)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isHighlighted
                                    ? Colors.transparent
                                    : Colors.grey.shade200,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.02),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _categoryIcon(slug),
                                  color: isHighlighted
                                      ? Colors.white
                                      : const Color(0xFFA13E00),
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    category['title']?.toString() ?? '',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: isWide ? 14 : 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: isHighlighted
                                          ? Colors.white
                                          : Colors.black87,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Accordion FAQs Section
                if (_loadingFaqs)
                  _buildFaqListSkeleton(itemCount: 4)
                else if (_displayedFaqs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'No frequently asked questions found in this category.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: isWide ? 480 : 430,
                      ),
                      child: Scrollbar(
                        controller: _faqScrollController,
                        thumbVisibility: _displayedFaqs.length > 5,
                        radius: const Radius.circular(10),
                        thickness: 5,
                        child: ListView.builder(
                          controller: _faqScrollController,
                          shrinkWrap: true,
                          padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
                          physics: _displayedFaqs.length > 5
                              ? const BouncingScrollPhysics()
                              : const NeverScrollableScrollPhysics(),
                          itemCount: _displayedFaqs.length,
                          itemBuilder: (context, index) {
                            final faq = _displayedFaqs[index];

                            return KeyedSubtree(
                              key: ValueKey(faq['id'] ?? index),
                              child: _buildFaqItem(
                                title: faq['question']?.toString() ?? '',
                                content: faq['answer']?.toString() ?? '',
                                initiallyExpanded: index == 0,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 24),

                // Donate + Ask Us (side-by-side on desktop, stacked on mobile/tablet)
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildDonateCard()),
                      const SizedBox(width: 20),
                      Expanded(child: _buildAskUsCard()),
                    ],
                  )
                else ...[
                  _buildDonateCard(),
                  const SizedBox(height: 24),
                  _buildAskUsCard(),
                ],

                const SizedBox(height: 24),

                // Bottom "Still have questions?" Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    vertical: 24,
                    horizontal: isWide ? 24 : 16,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F4F7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFA6400),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chat_bubble,
                          color: Colors.black87,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Still have questions?',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth < 340) {
                            return Column(
                              children: [
                                _buildContactAction(
                                  icon: Icons.phone_outlined,
                                  label: 'CALL SUPPORT',
                                  value: _supportPhone,
                                  onTap: _callSupport,
                                ),
                                const SizedBox(height: 12),
                                _buildContactAction(
                                  icon: Icons.email_outlined,
                                  label: 'EMAIL US',
                                  value: _supportEmail,
                                  onTap: _emailSupport,
                                ),
                              ],
                            );
                          }

                          return Row(
                            children: [
                              Expanded(
                                child: _buildContactAction(
                                  icon: Icons.phone_outlined,
                                  label: 'CALL SUPPORT',
                                  value: _supportPhone,
                                  onTap: _callSupport,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildContactAction(
                                  icon: Icons.email_outlined,
                                  label: 'EMAIL US',
                                  value: _supportEmail,
                                  onTap: _emailSupport,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Donate Card Container
  Widget _buildDonateCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DONATE',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFFA13E00),
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your donation helps Mero Guru research and spread knowledge about auspicious dates, rituals, festivals, and their deep religious and cultural significance—empowering communities and keeping our heritage alive for future generations.',
            style: TextStyle(fontSize: 12.5, color: Colors.black54, height: 1.4),
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(
              _donationAmounts.length,
              (index) {
                final amount = _donationAmounts[index];
                final selected = _selectedDonationIndex == index;

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index < _donationAmounts.length - 1 ? 8 : 0,
                    ),
                    child: OutlinedButton(
                      onPressed: _processingDonation
                          ? null
                          : () {
                              setState(() {
                                _selectedDonationIndex = index;
                                _donationController.clear();
                              });
                            },
                      style: OutlinedButton.styleFrom(
                        backgroundColor:
                            selected ? const Color(0xFFFF5A00) : Colors.white,
                        foregroundColor:
                            selected ? Colors.white : const Color(0xFFFF5A00),
                        side: const BorderSide(color: Color(0xFFFF5A00)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        '\$${amount.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _donationController,
            enabled: !_processingDonation,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                RegExp(r'^\d{0,6}(\.\d{0,2})?$'),
              ),
            ],
            onChanged: (value) {
              final hasCustomAmount = value.trim().isNotEmpty;

              if (hasCustomAmount && _selectedDonationIndex != -1) {
                setState(() {
                  _selectedDonationIndex = -1;
                });
              }

              if (!hasCustomAmount && _selectedDonationIndex == -1) {
                setState(() {
                  _selectedDonationIndex = 2;
                });
              }
            },
            onSubmitted: (_) {
              if (!_processingDonation) {
                _makeDonation();
              }
            },
            decoration: InputDecoration(
              labelText: 'Custom amount',
              hintText: 'Enter amount',
              prefixText: '\$ ',
              suffixText: 'AUD',
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFFFF5A00),
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedDonationIndex >= 0
                ? 'Selected: \$${_donationAmounts[_selectedDonationIndex].toStringAsFixed(2)} AUD'
                : _donationController.text.trim().isNotEmpty
                    ? 'Custom amount: \$${_donationController.text.trim()} AUD'
                    : 'Enter a custom donation amount',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _processingDonation ? null : _makeDonation,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF5A00),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFFFA675),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _processingDonation
                  ? const SizedBox(
                      width: 23,
                      height: 23,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'DONATE',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // "Ask Us" Contact Form Card
  Widget _buildAskUsCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Form(
        key: _contactFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ask Us',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            _buildFormLabel('NAME*'),
            TextFormField(
              controller: _nameController,
              enabled: !_submittingMessage,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your name';
                }
                return null;
              },
              decoration: _contactDecoration('Your Name'),
            ),
            const SizedBox(height: 12),
            _buildFormLabel('EMAIL*'),
            TextFormField(
              controller: _emailController,
              enabled: !_submittingMessage,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) {
                  return 'Please enter your email';
                }
                final validEmail = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
                if (!validEmail.hasMatch(email)) {
                  return 'Please enter a valid email';
                }
                return null;
              },
              decoration: _contactDecoration('your@email.com'),
            ),
            const SizedBox(height: 12),
            _buildFormLabel('PHONE*'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 49,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCountryCode,
                      items: const [
                        DropdownMenuItem(value: '+977', child: Text('+977')),
                        DropdownMenuItem(value: '+61', child: Text('+61')),
                      ],
                      onChanged: _submittingMessage
                          ? null
                          : (value) {
                              if (value == null) return;
                              setState(() {
                                _selectedCountryCode = value;
                              });
                            },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _phoneController,
                    enabled: !_submittingMessage,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(15),
                    ],
                    validator: (value) {
                      final phone = value?.trim() ?? '';
                      if (phone.isEmpty) {
                        return 'Enter phone number';
                      }
                      if (phone.length < 7) {
                        return 'Invalid phone number';
                      }
                      return null;
                    },
                    decoration: _contactDecoration('Phone Number'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildFormLabel('QUERY*'),
            TextFormField(
              controller: _messageController,
              enabled: !_submittingMessage,
              minLines: 4,
              maxLines: 6,
              textInputAction: TextInputAction.newline,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your message';
                }
                return null;
              },
              decoration: _contactDecoration('How can we help?'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _submittingMessage ? null : _submitContactMessage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC62828),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFE38C8C),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _submittingMessage
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.3,
                        ),
                      )
                    : const Text(
                        'SUBMIT',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FAQ Expandable Container Item
  Widget _buildFaqItem({
    required String title,
    required String content,
    required bool initiallyExpanded,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          iconColor: const Color(0xFFA13E00),
          collapsedIconColor: const Color(0xFFA13E00),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 14),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Html(
                  data: content,
                  style: {
                    'body': Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                      color: Colors.black54,
                      fontSize: FontSize(12),
                      lineHeight: const LineHeight(1.4),
                    ),
                    'p': Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                    ),
                    'span': Style(
                      color: Colors.black54,
                      fontSize: FontSize(12),
                    ),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactAction({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 115),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFA13E00).withValues(alpha: 0.22),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFEEE5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFFA13E00),
                  size: 24,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  InputDecoration _contactDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
      filled: true,
      fillColor: const Color(0xFFF3F4F6),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      errorMaxLines: 2,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Color(0xFFFF5A00),
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.5,
        ),
      ),
    );
  }
}
