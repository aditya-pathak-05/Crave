import 'package:flutter/material.dart';

import '../data/store_controller.dart';
import '../models/store_models.dart';
import '../theme/app_theme.dart';
import 'delivery_partner_card.dart';

/// Compact live token banner shown on HomeScreen while an order is active.
class ActiveOrderBanner extends StatelessWidget {
  const ActiveOrderBanner({
    super.key,
    required this.order,
    required this.onTap,
  });

  final PlacedOrderSummary order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isReady = order.stage == OrderStage.ready;
    final isDelivery = order.fulfillmentMode == FulfillmentMode.delivery;
    final badgeBg = isReady
        ? AppColors.primaryGreenTint
        : AppColors.warningAmberTint;
    final badgeFg = isReady ? AppColors.safalGreen : AppColors.amber;

    final tokenBadgeText = isDelivery && order.dropSpot != null
        ? '#${order.orderCode} • Drop at ${order.dropSpot!.label}'
        : '#${order.orderCode}';

    final stageLabel = order.stage.labelFor(
      order.fulfillmentMode,
      hasPreparedItems: order.hasPreparedItems,
      dropSpot: order.dropSpot,
    );

    return Material(
      color: AppColors.coolGrey,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 168),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.inkBlack,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tokenBadgeText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.price(
                      fontSize: 11.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        stageLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: badgeFg,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${order.itemCount} item${order.itemCount == 1 ? '' : 's'} • ${order.etaHeadline}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.inkBlack,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Interactive live order tracker sheet with token card and simulated worker updates.
class OrderTrackerSheet extends StatelessWidget {
  const OrderTrackerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (_) => const OrderTrackerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = StoreScope.of(context);
    final order = controller.activeOrder;
    if (order == null) {
      return const SizedBox.shrink();
    }

    final stages = order.trackerSteps;
    final dropSummary = order.fulfillmentMode == FulfillmentMode.delivery &&
            order.dropSpot != null
        ? 'Drop at ${order.dropSpot!.label}'
        : order.fulfillmentMode.fullLabel;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.hairline,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.inkBlack,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LIVE ORDER TOKEN',
                      style: AppTypography.body(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withAlpha(185),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '#${order.orderCode}',
                      style: AppTypography.price(
                        fontSize: 22,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        dropSummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.heading(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '₹${order.grandTotal} • ${order.etaHeadline}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          fontSize: 11.5,
                          color: Colors.white.withAlpha(195),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < stages.length; i++) ...[
            _StageRow(
              label: stages[i].$2,
              isReached: order.stage.index >= stages[i].$1.index,
              isCurrent: order.stage == stages[i].$1,
            ),
            if (i < stages.length - 1) const SizedBox(height: 12),
          ],
          const SizedBox(height: 16),
          DeliveryPartnerCard(order: order),
          const SizedBox(height: 18),
          Row(
            children: [
              if (order.stage != OrderStage.ready) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: controller.advanceOrderStage,
                    icon: const Icon(
                      Icons.sync_rounded,
                      size: 18,
                      color: AppColors.safalGreen,
                    ),
                    label: const Text('Simulate Staff Update'),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    if (order.stage == OrderStage.ready) {
                      controller.archiveActiveOrder();
                    }
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    order.stage == OrderStage.ready ? 'Done' : 'Close',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.label,
    required this.isReached,
    required this.isCurrent,
  });

  final String label;
  final bool isReached;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: isReached ? AppColors.safalGreen : AppColors.coolGrey,
            shape: BoxShape.circle,
          ),
          child: Icon(
            isReached ? Icons.check_rounded : Icons.circle,
            size: isReached ? 14 : 6,
            color: isReached ? Colors.white : AppColors.textMuted,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: AppTypography.body(
              fontSize: 13.5,
              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
              color: isReached ? AppColors.inkBlack : AppColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}
