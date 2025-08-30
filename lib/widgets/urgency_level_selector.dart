import 'package:flutter/material.dart';
import '../models/delivery_category.dart';
import '../constants/app_colors.dart';

class UrgencyLevelSelector extends StatefulWidget {
  final String selectedUrgencyId;
  final Function(String) onUrgencyChanged;
  final bool showDescription;
  final bool isCompact;

  const UrgencyLevelSelector({
    super.key,
    required this.selectedUrgencyId,
    required this.onUrgencyChanged,
    this.showDescription = true,
    this.isCompact = false,
  });

  @override
  State<UrgencyLevelSelector> createState() => _UrgencyLevelSelectorState();
}

class _UrgencyLevelSelectorState extends State<UrgencyLevelSelector> {
  late List<UrgencyLevel> _urgencyLevels;

  @override
  void initState() {
    super.initState();
    _urgencyLevels = DeliveryCategoriesService.getActiveUrgencyLevels();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isCompact) {
      return _buildCompactSelector();
    }
    return _buildExpandedSelector();
  }

  Widget _buildExpandedSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Delivery Urgency',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        if (widget.showDescription) ...[
          const SizedBox(height: 4),
          Text(
            'Choose delivery speed that suits your needs',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
        ],
        const SizedBox(height: 12),
        ..._urgencyLevels.map((urgency) => _buildUrgencyCard(urgency)),
      ],
    );
  }

  Widget _buildCompactSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Urgency',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _urgencyLevels.map((urgency) => _buildUrgencyChip(urgency)).toList(),
        ),
      ],
    );
  }

  Widget _buildUrgencyCard(UrgencyLevel urgency) {
    final isSelected = widget.selectedUrgencyId == urgency.id;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => widget.onUrgencyChanged(urgency.id),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? urgency.color.withOpacity(0.1) : Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? urgency.color : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: urgency.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  urgency.icon,
                  color: urgency.color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          urgency.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isSelected ? urgency.color : Colors.grey[800],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: urgency.color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '+${(urgency.priceMultiplier * 100 - 100).toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: urgency.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      urgency.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: isSelected ? urgency.color.withOpacity(0.8) : Colors.grey[600],
                      ),
                    ),
                    if (urgency.priority > 1) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.priority_high,
                            size: 14,
                            color: urgency.color,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Priority Level ${urgency.priority}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: urgency.color,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (isSelected)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: urgency.color,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUrgencyChip(UrgencyLevel urgency) {
    final isSelected = widget.selectedUrgencyId == urgency.id;
    
    return InkWell(
      onTap: () => widget.onUrgencyChanged(urgency.id),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? urgency.color : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? urgency.color : Colors.grey[300]!,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              urgency.icon,
              size: 16,
              color: isSelected ? Colors.white : urgency.color,
            ),
            const SizedBox(width: 6),
            Text(
              urgency.name,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: isSelected ? Colors.white : urgency.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UrgencyLevelInfoCard extends StatelessWidget {
  final String urgencyId;
  final double? estimatedPrice;
  final Duration? estimatedDuration;

  const UrgencyLevelInfoCard({
    super.key,
    required this.urgencyId,
    this.estimatedPrice,
    this.estimatedDuration,
  });

  @override
  Widget build(BuildContext context) {
    final urgency = DeliveryCategoriesService.getUrgencyLevelById(urgencyId);
    if (urgency == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            urgency.color.withOpacity(0.1),
            urgency.color.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: urgency.color.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                urgency.icon,
                color: urgency.color,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                '${urgency.name} Delivery',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: urgency.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  'Delivery Time',
                  urgency.description,
                  Icons.schedule,
                ),
              ),
              if (estimatedPrice != null)
                Expanded(
                  child: _buildInfoItem(
                    'Estimated Cost',
                    '₱${estimatedPrice!.toStringAsFixed(0)}',
                    Icons.attach_money,
                  ),
                ),
            ],
          ),
          if (estimatedDuration != null) ...[
            const SizedBox(height: 8),
            _buildInfoItem(
              'Estimated Duration',
              '${estimatedDuration!.inMinutes} minutes',
              Icons.timer,
            ),
          ],
          if (urgency.priority > 2) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber,
                    color: Colors.orange[700],
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'High priority delivery - subject to driver availability',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}