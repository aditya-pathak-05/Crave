import 'package:flutter/material.dart';

import '../../models/store_models.dart';
import '../../theme/app_theme.dart';
import '../profile_controller.dart';
import '../profile_theme.dart';

/// Displays live session order history and clearly labeled sample history
/// when no backend-synced orders exist yet.
class ProfileOrdersSection extends StatelessWidget {
  const ProfileOrdersSection({
    super.key,
    required this.activeOrder,
    required this.pastOrders,
    required this.onViewOrdersTab,
  });

  final PlacedOrderSummary? activeOrder;
  final List<PlacedOrderSummary> pastOrders;
  final VoidCallback onViewOrdersTab;

  @override
  Widget build(BuildContext context) {
    final hasRealOrders = activeOrder != null || pastOrders.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Order History',
                style: ProfileTheme.sectionTitle(),
              ),
            ),
            if (hasRealOrders)
              TextButton(
                onPressed: onViewOrdersTab,
                child: Text(
                  'Track All',
                  style: AppTypography.body(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.safalGreen,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (hasRealOrders) ...[
          if (activeOrder != null)
            _OrderHistoryTile(
              code: activeOrder!.orderCode,
              title: activeOrder!.dropSpot != null
                  ? 'Drop at ${activeOrder!.dropSpot!.label}'
                  : 'Self-Pickup • Counter',
              subtitle:
                  '${activeOrder!.itemCount} item${activeOrder!.itemCount == 1 ? '' : 's'} • Active now',
              totalInRupees: activeOrder!.grandTotal,
              isActive: true,
              onTap: onViewOrdersTab,
            ),
          for (final order in pastOrders)
            _OrderHistoryTile(
              code: order.orderCode,
              title: order.dropSpot != null
                  ? 'Drop at ${order.dropSpot!.label}'
                  : 'Self-Pickup • Counter',
              subtitle:
                  '${order.itemCount} item${order.itemCount == 1 ? '' : 's'} • Completed',
              totalInRupees: order.grandTotal,
            ),
        ] else ...[
          for (final sample in ProfileController.sampleOrderHistory)
            _OrderHistoryTile(
              code: sample.code,
              title: sample.summary,
              subtitle: '${sample.dropLabel} • ${sample.dateLabel}',
              totalInRupees: sample.totalInRupees,
            ),
        ],
      ],
    );
  }
}

class _OrderHistoryTile extends StatelessWidget {
  const _OrderHistoryTile({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.totalInRupees,
    this.isActive = false,
    this.onTap,
  });

  final String code;
  final String title;
  final String subtitle;
  final int totalInRupees;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: ProfileTheme.cardDecoration(highlighted: isActive),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.safalGreen : AppColors.inkBlack,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '#$code',
                  style: AppTypography.price(
                    fontSize: 11.5,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.heading(fontSize: 13.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '₹$totalInRupees',
                style: AppTypography.price(fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
