import 'package:flutter/material.dart';

import '../../../backend/services/content_services.dart';
import '../../components/nav_bar/top_nav_bar.dart';
import '../../components/booking_card.dart';
import '../../../backend/services/shop_service.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({
    super.key,
  });

  @override
  State<BookingsScreen> createState() =>
      _BookingsScreenState();
}

class _BookingsScreenState
    extends State<BookingsScreen>
    with SingleTickerProviderStateMixin {
  final ContentService _contentService =
      ContentService();

      final ShopService _shopService =
    ShopService();

  final TextEditingController _searchController =
      TextEditingController();

  late final TabController _tabController;

  List<Map<String, dynamic>> _bookings = [];
  List<Map<String, dynamic>> _orders = [];

  Map<String, dynamic> _normalizeBooking(
  Map<String, dynamic> booking,
) {
  final type = booking['type']?.toString() ?? '';

  dynamic service;

  switch (type) {
    case 'puja':
      service = booking['puja'];
      break;
    case 'astrology':
      service = booking['astrology'];
      break;
    case 'event':
      service = booking['event'];
      break;
  }

  final serviceMap = service is Map
      ? Map<String, dynamic>.from(service)
      : <String, dynamic>{};

  final dynamic rawImage = serviceMap['image_url'];

  String imageUrl = '';

  if (rawImage is Map) {
    imageUrl = rawImage['url']?.toString() ??
        rawImage['path']?.toString() ??
        '';
  } else if (rawImage is String) {
    imageUrl = rawImage;
  }

  return {
    ...booking,

    'title': serviceMap['title']?.toString() ??
        _bookingTypeTitle(type),

    'nepali_title': serviceMap['nepali_title']?.toString() ?? '',
    'slug': serviceMap['slug']?.toString() ?? '',

    'image_url': imageUrl,

    // Fields expected by BookingCard
    'category': type.isNotEmpty
        ? type[0].toUpperCase() + type.substring(1)
        : 'Booking',

    'booking_type': type,

    'created_at': booking['created_at'] ??
        booking['updated_at'] ??
        booking['date'] ??
        booking['event_date'] ??
        '',

    'display_booking_id': booking['booking_number'] ??
        booking['id'] ??
        '',

    'date': booking['date'] ??
        booking['event_date'] ??
        booking['updated_at'] ??
        booking['created_at'],

        'receipt_file': booking['receipt_file'] ?? '',
    'receipt_file_url': booking['receipt_file_url'] ?? '',
  };
}

String _bookingTypeTitle(String type) {
  switch (type) {
    case 'puja':
      return 'Online Puja';

    case 'astrology':
      return 'Astrology Service';

    case 'event':
      return 'Event Package';

    default:
      return 'Booking';
  }
}

  bool _initialLoading = true;
  bool _refreshing = false;

  String? _error;

  String _selectedBookingStatus = 'All';
  String _selectedOrderStatus = 'All';

  int _selectedMainTab = 0;

  bool get _showingBookings =>
      _selectedMainTab == 0;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: 2,
      vsync: this,
    );

    _tabController.addListener(
      _handleMainTabChanged,
    );

    _searchController.addListener(
      _handleSearchChanged,
    );

    _loadData();
  }

  void _handleMainTabChanged() {
    if (_tabController.indexIsChanging) {
      return;
    }

    if (_selectedMainTab ==
        _tabController.index) {
      return;
    }

    setState(() {
      _selectedMainTab =
          _tabController.index;
    });
  }

  void _handleSearchChanged() {
    if (mounted) {
      setState(() {});
    }
  }


String _formatOrderDate(dynamic value) {
  if (value == null) return 'Date unavailable';

  final date = DateTime.tryParse(value.toString());

  if (date == null) return value.toString();

  final localDate = date.toLocal();

  return '${localDate.day.toString().padLeft(2, '0')}/'
      '${localDate.month.toString().padLeft(2, '0')}/'
      '${localDate.year}';
}

Widget _buildOrderCard(Map<String, dynamic> order) {
  final cart = order['cart'] is Map
      ? Map<String, dynamic>.from(order['cart'])
      : <String, dynamic>{};

  final cartItems = cart['items'] is List
      ? cart['items'] as List
      : [];

  final orderNumber =
      order['order_number']?.toString() ?? 'N/A';

  final status =
      order['status']?.toString() ?? 'Unknown';

  final paymentStatus =
      order['payment_status']?.toString() ?? 'Unknown';

  final amount = order['total_amount'] ?? 0;

  final receipt =
    order['receipt_file']?.toString() ?? '';

final receiptUrl =
    order['receipt_file_url']?.toString() ?? '';

final bool hasReceipt =
    receipt.isNotEmpty || receiptUrl.isNotEmpty;

  return Card(
    margin: const EdgeInsets.only(bottom: 16),
    elevation: 2,
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: Colors.grey.shade200),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order number and amount
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order Number',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      orderNumber,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${amount.toString()} \$',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE0531A),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            'Ordered on: ${_formatOrderDate(order['created_at'])}',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 14),
          const Divider(),

          // Order and payment statuses
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildStatusBadge(
                'Order: $status',
                status,
              ),
              _buildStatusBadge(
                'Payment: $paymentStatus',
                paymentStatus,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Purchased products
          const Text(
            'Ordered Items',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          if (cartItems.isEmpty)
            const Text(
              'No item details available',
              style: TextStyle(color: Colors.grey),
            ),

          ...cartItems.map((cartItem) {
            if (cartItem is! Map) {
              return const SizedBox.shrink();
            }

            final product = cartItem['item'] is Map
                ? Map<String, dynamic>.from(cartItem['item'])
                : <String, dynamic>{};

            final nepaliName =
                product['name']?.toString() ?? 'Unknown item';

            final englishName =
                product['english_name']?.toString() ?? '';

            final quantity =
                cartItem['quantity']?.toString() ?? '1';

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.shopping_bag_outlined,
                    color: Color(0xFFE0531A),
                    size: 21,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nepaliName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        if (englishName.isNotEmpty)
                          Text(
                            englishName,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    'x$quantity',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }),

          const Divider(),

          // Receipt information
          if (receipt.isNotEmpty)
            Row(
              children: [
                const Icon(
                  Icons.picture_as_pdf,
                  color: Colors.red,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    receipt,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),

          const SizedBox(height: 8),

          const SizedBox(height: 16),


          Row(
            children: [
              // VIEW BUTTON
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: order.isNotEmpty
                        ? () {
                            // TODO: Implement order details screen.
                          }
                        : null,
                    icon: const Icon(
                      Icons.visibility_outlined,
                      size: 18,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'VIEW',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD35400),
                      disabledBackgroundColor: Colors.grey.shade300,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // RECEIPT BUTTON
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: receipt.isNotEmpty
                        ? () => _downloadOrderReceipt(order)
                        : null,
                    icon: const Icon(
                      Icons.download_outlined,
                      size: 18,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'RECEIPT',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD35400),
                      disabledBackgroundColor: Colors.grey.shade300,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),


          Text(
            'Items: ${order['cart_items_count'] ?? cartItems.length}',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    ),
  );
}

Future<void> _downloadOrderReceipt(
  Map<String, dynamic> order,
) async {
  final orderId = int.tryParse(
    order['id']?.toString() ?? '',
  );

  if (orderId == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Invalid order ID.')),
    );
    return;
  }

  try {
    final pdfBytes = await _shopService.downloadOrderReceipt(orderId);

    final orderNumber =
        order['order_number']?.toString() ?? 'order_$orderId';

    final fileName = 'receipt_$orderNumber.pdf';

    final savePath = await FilePicker.platform.saveFile(
      dialogTitle: 'Save Order Receipt',
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      bytes: pdfBytes,
    );

    if (savePath == null) {
      return; // User cancelled
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Receipt downloaded: $fileName'),
      ),
    );
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Failed to download receipt: $e'),
      ),
    );
  }
}

Widget _buildStatusBadge(String label, String status) {
  final color = _statusColor(status);

  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 10,
      vertical: 6,
    ),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: color,
        fontSize: 11,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}


  Future<void> _loadData({
  bool refreshing = false,
}) async {
  if (mounted) {
    setState(() {
      if (refreshing) {
        _refreshing = true;
      } else {
        _initialLoading = true;
      }

      _error = null;
    });
  }

  try {
    final results = await Future.wait<dynamic>([
      _contentService.fetchUserBookings(),
      _shopService.getUserOrders(),
    ]);

    final dynamic bookingResponse =
        results[0];

    final dynamic orderResponse =
        results[1];

    // List<dynamic> rawBookings = [];
    // List<dynamic> rawOrders = [];

List<dynamic> _extractRecords(dynamic response, List<String> keys) {
  if (response is List) {
    return response;
  }

  if (response is! Map) {
    return [];
  }

  for (final key in keys) {
    final value = response[key];

    if (value is List) {
      return value;
    }

    if (value is Map) {
      // Handle a single order or nested response.
      if (value.containsKey('id') ||
          value.containsKey('order_number') ||
          value.containsKey('booking_number')) {
        return [value];
      }

      final nested = _extractRecords(value, keys);
      if (nested.isNotEmpty) return nested;
    }
  }

  return [];
}


final rawBookings = _extractRecords(
  bookingResponse,
  ['bookings', 'data'],
);

final rawOrders = _extractRecords(
  orderResponse,
  ['order', 'orders', 'data'],
);

if (!mounted) return;

setState(() {
  _bookings = rawBookings
      .whereType<Map>()
      .map((item) => _normalizeBooking(
            Map<String, dynamic>.from(item),
          ))
      .toList();

  _orders = rawOrders
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();

  if (!_bookingStatuses.contains(_selectedBookingStatus)) {
    _selectedBookingStatus = 'All';
  }

  if (!_orderStatuses.contains(_selectedOrderStatus)) {
    _selectedOrderStatus = 'All';
  }

  _initialLoading = false;
  _refreshing = false;
});



    // if (bookingResponse is List) {
    //   rawBookings = bookingResponse;
    // } else if (bookingResponse is Map) {
    //   final data =
    //       bookingResponse['bookings'];

    //   if (data is List) {
    //     rawBookings = data;
    //   }
    // }

    // if (orderResponse is Map) {
    //   // Laravel currently returns "order".
    //   final data =
    //       orderResponse['order'];

    //   if (data is List) {
    //     rawOrders = data;
    //   }
    // }

    // if (!mounted) return;

    // setState(() {
    //   _bookings = rawBookings
    //     .whereType<Map>()
    //     .map<Map<String, dynamic>>(
    //       (item) => _normalizeBooking(
    //         Map<String, dynamic>.from(
    //           item,
    //         ),
    //       ),
    //     )
    //     .toList();

    //   _orders = rawOrders
    //       .whereType<Map>()
    //       .map<Map<String, dynamic>>(
    //         (item) =>
    //             Map<String, dynamic>.from(
    //           item,
    //         ),
    //       )
    //       .toList();

    //   if (!_bookingStatuses.contains(
    //     _selectedBookingStatus,
    //   )) {
    //     _selectedBookingStatus = 'All';
    //   }

    //   if (!_orderStatuses.contains(
    //     _selectedOrderStatus,
    //   )) {
    //     _selectedOrderStatus = 'All';
    //   }

    //   _initialLoading = false;
    //   _refreshing = false;
    // });
  } catch (error, stackTrace) {
    debugPrint(
      'BOOKINGS/ORDERS ERROR: $error',
    );

    debugPrintStack(
      stackTrace: stackTrace,
    );

    if (!mounted) return;

    setState(() {
      _error = error
          .toString()
          .replaceFirst(
            'Exception: ',
            '',
          )
          .replaceFirst(
            'HttpException: ',
            '',
          )
          .replaceFirst(
            'Network connectivity failed: ',
            '',
          );

      _initialLoading = false;
      _refreshing = false;
    });
  }
}

  String _getStatus(
    Map<String, dynamic> item,
  ) {
    final status = (
      item['status'] ??
      item['booking_status'] ??
      item['order_status'] ??
      'Unknown'
    ).toString().trim();

    return status.isEmpty
        ? 'Unknown'
        : status;
  }

  List<String> _statusesFrom(
    List<Map<String, dynamic>> items,
  ) {
    final statuses = items
        .map(_getStatus)
        .where(
          (status) => status.isNotEmpty,
        )
        .toSet()
        .toList();

    statuses.sort(
      (first, second) =>
          first.toLowerCase().compareTo(
                second.toLowerCase(),
              ),
    );

    return [
      'All',
      ...statuses,
    ];
  }

  List<String> get _bookingStatuses =>
      _statusesFrom(_bookings);

  List<String> get _orderStatuses =>
      _statusesFrom(_orders);

  
bool _matchesSearch(
  Map<String, dynamic> item,
  String query,
) {
  if (query.isEmpty) return true;

  final cart = item['cart'];
  final cartItems = cart is Map
      ? cart['items']
      : null;

  final itemNames = <String>[];

  if (cartItems is List) {
    for (final cartItem in cartItems) {
      if (cartItem is Map) {
        final product = cartItem['item'];

        if (product is Map) {
          itemNames.add(
            product['name']?.toString() ?? '',
          );

          itemNames.add(
            product['english_name']?.toString() ?? '',
          );
        }
      }
    }
  }

  final searchableText = [
    item['title'],
    item['service_name'],
    item['name'],
    item['order_number'],
    item['booking_number'],
    item['reference_number'],
    item['receiver_name'],
    item['receiver_email'],
    item['status'],
    item['payment_status'],
    item['total_amount'],
    ...itemNames,
  ].where((value) => value != null)
   .join(' ')
   .toLowerCase();

  return searchableText.contains(query);
}


  List<Map<String, dynamic>>
      get _filteredItems {
    final source = _showingBookings
        ? _bookings
        : _orders;

    final selectedStatus =
        _showingBookings
            ? _selectedBookingStatus
            : _selectedOrderStatus;

    final query = _searchController.text
        .trim()
        .toLowerCase();

    return source.where((item) {
      final matchesStatus =
          selectedStatus == 'All' ||
              _getStatus(item)
                      .toLowerCase() ==
                  selectedStatus
                      .toLowerCase();

      final matchesSearch =
          _matchesSearch(item, query);

      return matchesStatus &&
          matchesSearch;
    }).toList();
  }

  void _selectStatus(String status) {
    setState(() {
      if (_showingBookings) {
        _selectedBookingStatus = status;
      } else {
        _selectedOrderStatus = status;
      }
    });
  }

 Color _statusColor(String status) {
  switch (status.toLowerCase()) {
    case 'confirmed':
    case 'completed':
    case 'paid':
    case 'approved':
    case 'delivered':
      return Colors.green;

    case 'cancelled':
    case 'canceled':
    case 'rejected':
    case 'failed':
      return Colors.red;

    case 'pending':
    case 'processing':
    case 'unpaid':
    case 'ordered':
      return Colors.orange;

    default:
      return Colors.blueGrey;
  }
}

  @override
  void dispose() {
    _tabController.removeListener(
      _handleMainTabChanged,
    );

    _searchController.removeListener(
      _handleSearchChanged,
    );

    _tabController.dispose();
    _searchController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statuses = _showingBookings
        ? _bookingStatuses
        : _orderStatuses;

    final selectedStatus =
        _showingBookings
            ? _selectedBookingStatus
            : _selectedOrderStatus;

    final displayedItems =
        _filteredItems;

    return Scaffold(
      backgroundColor:
          const Color(0xFFF8F9FA),

      appBar: const CustomTopNavBar(
        title: 'Mero Guru',
        showBack: true,
        style: NavBarStyle.BrandedLight,
      ),

      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.fromLTRB(
                16,
                22,
                16,
                0,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const Text(
                    'My Bookings / Orders',
                    style: TextStyle(
                      fontSize: 29,
                      fontWeight:
                          FontWeight.bold,
                      color: Color(
                        0xFFE0531A,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Bookings and Orders tabs
                  Container(
                    height: 50,
                    padding:
                        const EdgeInsets.all(
                      4,
                    ),
                    decoration: BoxDecoration(
                      color:
                          Colors.grey.shade200,
                      borderRadius:
                          BorderRadius.circular(
                        12,
                      ),
                    ),
                    child: TabBar(
                      controller:
                          _tabController,
                      indicatorSize:
                          TabBarIndicatorSize.tab,
                      dividerColor:
                          Colors.transparent,
                      indicator: BoxDecoration(
                        color: const Color(
                          0xFFE0531A,
                        ),
                        borderRadius:
                            BorderRadius.circular(
                          9,
                        ),
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor:
                          Colors.black87,
                      labelStyle:
                          const TextStyle(
                        fontWeight:
                            FontWeight.bold,
                      ),
                      tabs: const [
                        Tab(
                          text: 'Bookings',
                        ),
                        Tab(
                          text: 'Orders',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Search
                  TextField(
                    controller:
                        _searchController,
                    textInputAction:
                        TextInputAction.search,
                    decoration: InputDecoration(
                      hintText:
                          _showingBookings
                              ? 'Search bookings'
                              : 'Search orders',
                      prefixIcon: const Icon(
                        Icons.search,
                      ),
                      suffixIcon:
                          _searchController
                                  .text
                                  .isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController
                                        .clear();
                                  },
                                  icon:
                                      const Icon(
                                    Icons.close,
                                  ),
                                )
                              : null,
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      border:
                          OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),
                        borderSide:
                            BorderSide(
                          color: Colors
                              .grey.shade200,
                        ),
                      ),
                      enabledBorder:
                          OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),
                        borderSide:
                            BorderSide(
                          color: Colors
                              .grey.shade200,
                        ),
                      ),
                      focusedBorder:
                          OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),
                        borderSide:
                            const BorderSide(
                          color: Color(
                            0xFFE0531A,
                          ),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Dynamic API status tabs
                  if (!_initialLoading)
                    SizedBox(
                      height: 39,
                      child: ListView.separated(
                        scrollDirection:
                            Axis.horizontal,
                        itemCount:
                            statuses.length,
                        separatorBuilder:
                            (_, __) =>
                                const SizedBox(
                          width: 8,
                        ),
                        itemBuilder:
                            (context, index) {
                          final status =
                              statuses[index];

                          final selected =
                              selectedStatus ==
                                  status;

                          final color =
                              status == 'All'
                                  ? const Color(
                                      0xFFE0531A,
                                    )
                                  : _statusColor(
                                      status,
                                    );

                          return ChoiceChip(
                            selected: selected,
                            showCheckmark: false,
                            label: Text(status),
                            onSelected: (_) {
                              _selectStatus(
                                status,
                              );
                            },
                            selectedColor: color,
                            backgroundColor:
                                Colors.white,
                            side: BorderSide(
                              color: selected
                                  ? color
                                  : Colors.grey
                                      .shade300,
                            ),
                            labelStyle:
                                TextStyle(
                              color: selected
                                  ? Colors.white
                                  : Colors.black87,
                              fontSize: 12,
                              fontWeight:
                                  FontWeight.w600,
                            ),
                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                20,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 14),
                ],
              ),
            ),

            Expanded(
              child: _buildContent(
                displayedItems,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    List<Map<String, dynamic>> items,
  ) {
    if (_initialLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFFE0531A),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding:
              const EdgeInsets.all(24),
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 42,
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  _loadData();
                },
                child:
                    const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _loadData(
          refreshing: true,
        ),
        child: ListView(
          physics:
              const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: 300,
              child: Center(
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [
                    Icon(
                      _showingBookings
                          ? Icons
                              .calendar_month_outlined
                          : Icons
                              .shopping_bag_outlined,
                      size: 52,
                      color:
                          Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _showingBookings
                          ? 'No bookings found'
                          : 'No orders found',
                      style: TextStyle(
                        color:
                            Colors.grey.shade600,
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

    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: () => _loadData(
            refreshing: true,
          ),
          child: ListView.builder(
            padding:
                const EdgeInsets.fromLTRB(
              16,
              0,
              16,
              30,
            ),
            physics:
                const AlwaysScrollableScrollPhysics(),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];

              /*
               * BookingCard is reused because
               * both APIs use the same card
               * structure. If you create a
               * separate OrderCard later, replace
               * this widget only for orders.
               */
              if (_showingBookings) {
                return BookingCard(
                  booking: item,
                );
              }

              return _buildOrderCard(item);

              // return OrderCard(
              //   order: item,
              // );
            },
          ),
        ),

        if (_refreshing)
          const Positioned(
            top: 8,
            right: 20,
            child: SizedBox(
              width: 20,
              height: 20,
              child:
                  CircularProgressIndicator(
                strokeWidth: 2,
              ),
            ),
          ),
      ],
    );
  }
}