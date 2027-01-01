
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

class BookingCard extends StatelessWidget {
  final Map<String, dynamic> booking;
  

  const BookingCard({
    super.key,
    required this.booking,
  });

  bool get canView => booking.isNotEmpty;

bool get hasReceipt {
  final receipt = booking['receipt_file']?.toString() ?? '';
  final receiptUrl = booking['receipt_file_url']?.toString() ?? '';

  return receipt.isNotEmpty || receiptUrl.isNotEmpty;
}

  Color getStatusBackground(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return const Color(0xFFFDF2E9);
      case 'pending':
        return const Color(0xFFFEF9E7);
      case 'completed':
        return const Color(0xFFEAECEE);
      case 'cancelled':
        return const Color(0xFFFFEBEE);
      default:
        return const Color(0xFFF1F3F5);
    }
  }

  Color getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return const Color(0xFFD35400);
      case 'pending':
        return const Color(0xFFF39C12);
      case 'completed':
        return const Color(0xFF5D6D7E);
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.black54;
    }
  }

  Future<void> _downloadReceipt(BuildContext context) async {
    final receiptUrl =
        (booking['receipt_file_url'] ?? '').toString();

    if (receiptUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Receipt is not available.'),
        ),
      );
      return;
    }

    try {
      final response = await http.get(Uri.parse(receiptUrl));

      if (response.statusCode != 200 ||
          response.bodyBytes.isEmpty) {
        throw Exception('Unable to download receipt.');
      }

      final receiptName =
          (booking['receipt_file'] ?? 'booking_receipt.pdf')
              .toString();

      final savedPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Booking Receipt',
        fileName: receiptName,
        bytes: response.bodyBytes,
      );

      if (!context.mounted) return;

      if (savedPath != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Receipt saved successfully.'),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to download receipt: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Astrology data is nested inside the booking response.
    final Map<String, dynamic> astrology =
        booking['astrology'] is Map
            ? Map<String, dynamic>.from(booking['astrology'])
            : {};

    final String status =
        (booking['status'] ?? 'Pending').toString();

    final String title =
        (astrology['title'] ??
                booking['title'] ??
                booking['service_name'] ??
                'Booking')
            .toString();

    final String nepaliTitle =
        (astrology['nepali_title'] ??
                booking['nepali_title'] ??
                '')
            .toString();

    final String imageUrl =
        (astrology['image_url'] ??
                booking['image_url'] ??
                '')
            .toString();

    final String category =
        (booking['category'] ??
                booking['type'] ??
                booking['booking_type'] ??
                '')
            .toString();

    final String dateTime =
        (booking['created_at'] ??
                booking['updated_at'] ??
                '')
            .toString();

    final dynamic bookingId =
        booking['display_booking_id'] ??
        booking['booking_number'] ??
        booking['id'] ??
        '';

    final bool hasReceipt =
        (booking['receipt_file_url'] ?? '').toString().isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.015),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'BOOKING #$bookingId',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                  letterSpacing: 0.5,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: getStatusBackground(status),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: getStatusTextColor(status),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Title
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          if (nepaliTitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              nepaliTitle,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Image and details
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _imagePlaceholder();
                        },
                      )
                    : _imagePlaceholder(),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.widgets_outlined,
                          size: 14,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            category,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    Row(
                      children: [
                        Icon(
                          Icons.access_time_filled,
                          size: 14,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            dateTime,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Amount: Rs. ${booking['amount'] ?? 0}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Two equal-width buttons
          
          Row(
            children: [
              // VIEW BUTTON
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: canView
                        ? () {
                            // TODO: Implement booking details screen.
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
                    onPressed: hasReceipt
                        ? () => _downloadReceipt(context)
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
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 64,
      height: 64,
      color: Colors.grey.shade200,
      child: const Icon(
        Icons.image_not_supported,
        color: Colors.grey,
      ),
    );
  }
}
