import 'package:flutter/material.dart';
import '../services/pricing_service.dart';
import '../models/delivery_category.dart';
import '../constants/app_colors.dart';

class CostBreakdownWidget extends StatelessWidget {
  final DeliveryPricing pricing;
  final bool isDetailed;
  final bool showSavings;
  final VoidCallback? onTapDetails;

  const CostBreakdownWidget({
    super.key,
    required this.pricing,
    this.isDetailed = true,
    this.showSavings = true,
    this.onTapDetails,
  });

  @override
  Widget build(BuildContext context) {
    if (isDetailed) {
      return _buildDetailedBreakdown(context);
    }
    return _buildCompactBreakdown(context);
  }

  Widget _buildDetailedBreakdown(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.receipt_long,
                color: AppColors.primaryColor,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'Cost Breakdown',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green[200]!),
                ),
                child: Text(
                  pricing.pricingTier,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.green[700],
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Base pricing
          _buildPriceRow(
            'Base delivery fee',
            pricing.basePrice,
            isBasePrice: true,
          ),
          
          // Multipliers section
          if (_hasMultipliers()) ...[
            const SizedBox(height: 8),
            _buildSectionDivider('Additional Charges'),
            const SizedBox(height: 8),
            
            if (pricing.categoryMultiplier > 1.0)
              _buildMultiplierRow(
                'Category handling',
                pricing.categoryMultiplier,
                pricing.basePrice * (pricing.categoryMultiplier - 1.0),
                Icons.category,
                Colors.blue,
              ),
              
            if (pricing.urgencyMultiplier > 1.0)
              _buildMultiplierRow(
                'Urgency surcharge',
                pricing.urgencyMultiplier,
                pricing.basePrice * pricing.categoryMultiplier * (pricing.urgencyMultiplier - 1.0),
                Icons.flash_on,
                Colors.orange,
              ),
              
            if (pricing.weightMultiplier > 1.0)
              _buildMultiplierRow(
                'Weight handling',
                pricing.weightMultiplier,
                pricing.basePrice * pricing.categoryMultiplier * pricing.urgencyMultiplier * (pricing.weightMultiplier - 1.0),
                Icons.fitness_center,
                Colors.purple,
              ),
              
            if (pricing.timeMultiplier > 1.0)
              _buildMultiplierRow(
                'Peak time surcharge',
                pricing.timeMultiplier,
                _calculateTimeCharge(),
                Icons.schedule,
                Colors.red,
              ),
              
            if (pricing.weatherMultiplier > 1.0)
              _buildMultiplierRow(
                'Weather adjustment',
                pricing.weatherMultiplier,
                _calculateWeatherCharge(),
                Icons.cloud_queue,
                Colors.grey,
              ),
          ],
          
          // Discounts section
          if (_hasDiscounts()) ...[
            const SizedBox(height: 8),
            _buildSectionDivider('Discounts'),
            const SizedBox(height: 8),
            
            if (pricing.loyaltyDiscount > 0)
              _buildDiscountRow(
                'Loyalty discount',
                pricing.loyaltyDiscount,
                pricing.subtotal * pricing.loyaltyDiscount / (1.0 - pricing.loyaltyDiscount),
                Icons.star,
                Colors.amber,
              ),
              
            if (pricing.businessDiscount > 0)
              _buildDiscountRow(
                'Business account',
                pricing.businessDiscount,
                pricing.subtotal * pricing.businessDiscount / (1.0 - pricing.businessDiscount),
                Icons.business,
                Colors.teal,
              ),
          ],
          
          const SizedBox(height: 12),
          _buildPriceRow('Subtotal', pricing.subtotal, isSubtotal: true),
          
          const SizedBox(height: 8),
          _buildSectionDivider('Fees & Taxes'),
          const SizedBox(height: 8),
          
          _buildPriceRow('Platform fee (5%)', pricing.platformFee),
          _buildPriceRow('VAT (12%)', pricing.tax),
          
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryColor.withOpacity(0.1), AppColors.primaryColor.withOpacity(0.05)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryColor,
                  ),
                ),
                Text(
                  '₱${pricing.totalPrice.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryColor,
                  ),
                ),
              ],
            ),
          ),
          
          if (showSavings && _calculateTotalSavings() > 0) ...[
            const SizedBox(height: 8),
            _buildSavingsIndicator(),
          ],
        ],
      ),
    );
  }

  Widget _buildCompactBreakdown(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Delivery Cost',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (onTapDetails != null)
                InkWell(
                  onTap: onTapDetails,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View details',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.primaryColor,
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_right,
                        size: 16,
                        color: AppColors.primaryColor,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal:'),
              Text('₱${pricing.subtotal.toStringAsFixed(2)}'),
            ],
          ),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Fees & Tax:'),
              Text('₱${(pricing.platformFee + pricing.tax).toStringAsFixed(2)}'),
            ],
          ),
          
          const Divider(height: 16),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total:',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '₱${pricing.totalPrice.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, double amount, {bool isBasePrice = false, bool isSubtotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isSubtotal ? FontWeight.w600 : FontWeight.normal,
              color: isBasePrice ? Colors.grey[800] : Colors.grey[600],
            ),
          ),
          Text(
            '₱${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: isSubtotal ? FontWeight.w600 : FontWeight.normal,
              color: isSubtotal ? AppColors.primaryColor : Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMultiplierRow(String label, double multiplier, double amount, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '+${((multiplier - 1.0) * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '+₱${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscountRow(String label, double discount, double amount, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '-${(discount * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.green[700],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '-₱${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.green[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionDivider(String title) {
    return Row(
      children: [
        Expanded(child: Divider(color: Colors.grey[300])),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
        ),
        Expanded(child: Divider(color: Colors.grey[300])),
      ],
    );
  }

  Widget _buildSavingsIndicator() {
    final savings = _calculateTotalSavings();
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Row(
        children: [
          Icon(
            Icons.savings,
            color: Colors.green[700],
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            'You saved ₱${savings.toStringAsFixed(2)} with discounts!',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.green[700],
            ),
          ),
        ],
      ),
    );
  }

  bool _hasMultipliers() {
    return pricing.categoryMultiplier > 1.0 ||
           pricing.urgencyMultiplier > 1.0 ||
           pricing.weightMultiplier > 1.0 ||
           pricing.timeMultiplier > 1.0 ||
           pricing.weatherMultiplier > 1.0;
  }

  bool _hasDiscounts() {
    return pricing.loyaltyDiscount > 0 || pricing.businessDiscount > 0;
  }

  double _calculateTimeCharge() {
    return pricing.basePrice * pricing.categoryMultiplier * pricing.urgencyMultiplier * pricing.weightMultiplier * (pricing.timeMultiplier - 1.0);
  }

  double _calculateWeatherCharge() {
    return pricing.basePrice * pricing.categoryMultiplier * pricing.urgencyMultiplier * pricing.weightMultiplier * pricing.timeMultiplier * (pricing.weatherMultiplier - 1.0);
  }

  double _calculateTotalSavings() {
    final baseTotal = pricing.subtotal / (1.0 - pricing.loyaltyDiscount - pricing.businessDiscount);
    return baseTotal - pricing.subtotal;
  }
}

class PricingComparisonWidget extends StatelessWidget {
  final List<DeliveryPricing> pricingOptions;
  final String selectedOptionId;
  final Function(String) onOptionSelected;

  const PricingComparisonWidget({
    super.key,
    required this.pricingOptions,
    required this.selectedOptionId,
    required this.onOptionSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pricing Options',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...pricingOptions.asMap().entries.map((entry) {
            final index = entry.key;
            final pricing = entry.value;
            final isSelected = selectedOptionId == index.toString();
            
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => onOptionSelected(index.toString()),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryColor.withOpacity(0.1) : Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? AppColors.primaryColor : Colors.grey[300]!,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pricing.pricingTier,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isSelected ? AppColors.primaryColor : Colors.grey[800],
                              ),
                            ),
                            Text(
                              'Total: ₱${pricing.totalPrice.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isSelected ? AppColors.primaryColor : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          Icons.check_circle,
                          color: AppColors.primaryColor,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}