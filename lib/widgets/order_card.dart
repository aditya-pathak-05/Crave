import 'package:flutter/material.dart';

import '../models/placed_order.dart';
import '../theme/app_colors.dart';
import 'crave_image.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.onReorder});

  final PlacedOrder order;
  final VoidCallback onReorder;

  void _showDetails(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Order ${order.code}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: <Widget>[
              Text(order.destinationLabel),
              const Divider(),
              for (final line in order.items)
                _AmountRow(
                  '${line.quantity} × ${line.item.name}',
                  '₹${line.lineTotalInr}',
                ),
              _AmountRow(
                'Drop fee',
                order.deliveryFee == 0 ? 'FREE' : '₹${order.deliveryFee}',
              ),
              const Divider(),
              _AmountRow('Total (${order.payment.label})', '₹${order.total}'),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final first = order.items.first.item;
    final isReady = order.stage == OrderStage.ready;
    final statusColor = isReady ? AppColors.primary : AppColors.amber;

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: SizedBox.square(
                  dimension: 48,
                  child: CraveImage(
                    assetPath: first.imageAsset,
                    fallbackUrl: first.fallbackImageUrl,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${order.code} · ${order.outletNames}',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      order.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      order.placedAtLabel,
                      style: textTheme.bodySmall?.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text('₹${order.total}', style: textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Icon(
                isReady ? Icons.check_circle : Icons.timelapse_rounded,
                color: statusColor,
                size: 15,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  order.labelFor(order.stage),
                  style: textTheme.labelSmall?.copyWith(color: statusColor),
                ),
              ),
              TextButton(
                onPressed: () => _showDetails(context),
                child: const Text('Details'),
              ),
              const SizedBox(width: 4),
              OutlinedButton(
                onPressed: onReorder,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  minimumSize: const Size(0, 34),
                ),
                child: const Text('Reorder'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow(this.label, this.amount);

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(label)),
        const SizedBox(width: 24),
        Text(amount, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}
