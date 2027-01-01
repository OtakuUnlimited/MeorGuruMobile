import 'package:flutter/material.dart';
import '../../../constants.dart';

class CheckoutSummaryCard extends StatelessWidget {
  final String subtotal;
  final String discount;
  final String deliveryFee;
  final String gst;
  final String SubtotalExGst;
  final String total;

  const CheckoutSummaryCard({
    super.key,
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
    required this.gst,
    required this.SubtotalExGst,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSummaryRow('Subtotal', subtotal),
        _buildSummaryRow('Discount',discount,),
        _buildSummaryRow('Delivery Fee', deliveryFee),
        
        const Divider(height: 24, thickness: 1),
        _buildSummaryRow('Total', total, isGrandTotal: true),
      const Divider(height: 24, thickness: 1),
        // Tax Breakdown
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.borderGray,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tax Breakdown',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),

              const SizedBox(height: 10),
        _buildSummaryRow('GST', gst),
        _buildSummaryRow('Subtotal Excluding GST', SubtotalExGst),
            ],
          ),
        ),  
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isGrandTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isGrandTotal ? 16 : 14,
              fontWeight: isGrandTotal ? FontWeight.bold : FontWeight.normal,
              color: isGrandTotal ? AppColors.textDark : Colors.black87,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isGrandTotal ? 16 : 14,
              fontWeight: FontWeight.bold,
              color: isGrandTotal ? AppColors.textDark : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}