
import 'package:flutter/material.dart';

class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({
    super.key,
    required this.orderId,
    this.order,
  });

  final int orderId;

  // Optional order object. You can populate this from your API later.
  final Map<String, dynamic>? order;

  static const Color orangeMain = Color(0xFFFF6600);
  static const Color maroonRed = Color(0xFFC3242B);

  String _string(dynamic value, [String fallback = 'Not available']) {
    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }
    return value.toString();
  }

  String _formatDate(dynamic value) {
    if (value == null) return 'Not available';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();

    final local = date.toLocal();

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return '${local.day} ${months[local.month - 1]} ${local.year}, '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  String _currency(dynamic amount) {
    final value = double.tryParse(amount?.toString() ?? '');
    if (value == null) return 'A\$0.00';
    return 'A\$${value.toStringAsFixed(2)}';
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'confirmed':
      case 'completed':
        return Colors.green;
      case 'pending':
      case 'processing':
        return Colors.orange;
      case 'failed':
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = order ?? {};

    final orderNumber = _string(data['order_number']);
    final paymentStatus = _string(
      data['payment_status'],
      'Payment completed',
    );
    final orderStatus = _string(
      data['status'],
      'Confirmed',
    );

    final cart = data['cart'] is Map
        ? Map<String, dynamic>.from(data['cart'])
        : <String, dynamic>{};

    final items = cart['items'] is List
        ? List.from(cart['items'])
        : <dynamic>[];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          'Order Confirmation',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
          children: [
            // Payment success header
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 28,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Container(
                    height: 76,
                    width: 76,
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.10),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 54,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Payment Successful!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Thank you for shopping with Mero Guru.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _currency(data['total_amount']),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: orangeMain,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Order ID: $orderId',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Order summary
            _section(
              title: 'Order Information',
              child: Column(
                children: [
                  _detailRow('Order ID', '#$orderId'),
                  _detailRow('Order Number', orderNumber),
                  _detailRow(
                    'Order Date',
                    _formatDate(data['created_at']),
                  ),
                  _detailRow(
                    'Order Status',
                    orderStatus,
                    valueColor: _statusColor(orderStatus),
                  ),
                  _detailRow(
                    'Payment Status',
                    paymentStatus,
                    valueColor: _statusColor(paymentStatus),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Purchased items
            _section(
              title: 'Items Ordered',
              child: items.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'Order item details will appear here once '
                        'the order details are loaded.',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                        ),
                      ),
                    )
                  : Column(
                      children: items.map<Widget>((entry) {
                        final cartItem = entry is Map
                            ? Map<String, dynamic>.from(entry)
                            : <String, dynamic>{};

                        final item = cartItem['item'] is Map
                            ? Map<String, dynamic>.from(cartItem['item'])
                            : <String, dynamic>{};

                        final name = _string(
                          item['english_name'] ?? item['name'],
                          'Order item',
                        );

                        final nepaliName = _string(
                          item['name'],
                          '',
                        );

                        final quantity = cartItem['quantity'] ?? 1;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 46,
                                width: 46,
                                decoration: BoxDecoration(
                                  color: orangeMain.withOpacity(0.09),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.shopping_bag_outlined,
                                  color: orangeMain,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (nepaliName.isNotEmpty &&
                                        nepaliName != name) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        nepaliName,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 4),
                                    Text(
                                      'Quantity: $quantity',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),

            const SizedBox(height: 16),

            // Total
            _section(
              title: 'Payment Summary',
              child: Column(
                children: [
                  _detailRow(
                    'Items',
                    '${data['cart_items_count'] ?? items.length}',
                  ),
                  const Divider(height: 22),
                  _detailRow(
                    'Total Paid',
                    _currency(data['total_amount']),
                    valueColor: orangeMain,
                    bold: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Receipt placeholder
            if (data['receipt_file_url'] != null &&
                data['receipt_file_url'].toString().isNotEmpty)
              OutlinedButton.icon(
                onPressed: () {
                  // Connect receipt download functionality later.
                },
                icon: const Icon(Icons.download_outlined),
                label: const Text('Download Receipt'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: orangeMain,
                  side: const BorderSide(color: orangeMain),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),

            const SizedBox(height: 12),

            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/shop',
                  (route) => route.isFirst,
                );
              },
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text('Continue Shopping'),
              style: ElevatedButton.styleFrom(
                backgroundColor: orangeMain,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  'Back',
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section({
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value, {
    Color? valueColor,
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                color: valueColor ?? Colors.black87,
                fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
