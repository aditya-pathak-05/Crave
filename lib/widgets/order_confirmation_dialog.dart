import 'package:flutter/material.dart';

import '../data/store_controller.dart';
import '../models/store_models.dart';
import '../theme/app_theme.dart';

/// Polished order confirmation modal displaying generated Token (#SF-42),
/// ETA, and live tracker synced with [StoreController].
class OrderConfirmationDialog extends StatelessWidget {
  const OrderConfirmationDialog({
    super.key,
    required this.summary,
  });

  final PlacedOrderSummary summary;

  static Future<bool?> show(BuildContext context, PlacedOrderSummary summary) {
    return showDialog<bool>(
      context: context,
      builder: (_) => OrderConfirmationDialog(summary: summary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = StoreScope.of(context);
    final liveOrder = controller.activeOrder ?? summary;
    final isDelivery = liveOrder.fulfillmentMode == FulfillmentMode.delivery;
    final steps = liveOrder.trackerSteps;

    return AlertDialog(
      backgroundColor: AppColors.canvas,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      contentPadding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: const BoxDecoration(
                color: AppColors.primaryGreenTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.safalGreen,
                size: 30,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Order Confirmed!',
              style: AppTypography.heading(fontSize: 19),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.inkBlack,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Column(
                children: [
                  Text(
                    'YOUR COUNTER TOKEN',
                    style: AppTypography.body(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withAlpha(190),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '#${liveOrder.orderCode}',
                    style: AppTypography.price(
                      fontSize: 24,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.coolGrey,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoRow(
                    icon: isDelivery
                        ? Icons.place_rounded
                        : Icons.storefront_rounded,
                    text: isDelivery && liveOrder.dropSpot != null
                        ? 'Drop at ${liveOrder.dropSpot!.label}'
                        : liveOrder.fulfillmentMode.fullLabel,
                  ),
                  const SizedBox(height: 6),
                  _InfoRow(
                    icon: liveOrder.hasPreparedItems
                        ? Icons.schedule_rounded
                        : Icons.bolt_rounded,
                    text: liveOrder.etaHeadline,
                  ),
                  if (isDelivery && liveOrder.dropDetails != null) ...[
                    const SizedBox(height: 6),
                    _InfoRow(
                      icon: Icons.notes_rounded,
                      text: liveOrder.dropDetails!,
                    ),
                  ],
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${liveOrder.itemCount} item${liveOrder.itemCount == 1 ? '' : 's'} total',
                        style: AppTypography.body(fontSize: 13),
                      ),
                      Text(
                        '₹${liveOrder.grandTotal}',
                        style: AppTypography.price(fontSize: 15),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                for (var i = 0; i < steps.length; i++) ...[
                  Expanded(
                    child: _StepIndicator(
                      label: steps[i].$2,
                      isReached: liveOrder.stage.index >= steps[i].$1.index,
                      isCurrent: liveOrder.stage == steps[i].$1,
                    ),
                  ),
                  if (i < steps.length - 1)
                    Container(
                      width: 14,
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 18),
                      color: liveOrder.stage.index > steps[i].$1.index
                          ? AppColors.safalGreen
                          : AppColors.hairline,
                    ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (liveOrder.stage != OrderStage.ready) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: controller.advanceOrderStage,
                      child: const Text('Next Step'),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Track Order'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({
    required this.label,
    required this.isReached,
    required this.isCurrent,
  });

  final String label;
  final bool isReached;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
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
        const SizedBox(height: 5),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.body(
            fontSize: 10.5,
            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
            color: isReached ? AppColors.inkBlack : AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.safalGreen),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTypography.body(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.inkBlack,
            ),
          ),
        ),
      ],
    );
  }
}
