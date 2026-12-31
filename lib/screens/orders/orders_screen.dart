import 'package:flutter/material.dart';

import '../../models/placed_order.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/order_card.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({
    super.key,
    required this.onBrowseMenu,
    required this.onOpenCart,
  });

  final VoidCallback onBrowseMenu;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final active = state.orders.where((o) => o.stage != OrderStage.ready);
    final past = state.orders.where((o) => o.stage == OrderStage.ready);

    void reorder(PlacedOrder order) {
      state.reorder(order);
      onOpenCart();
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
          children: <Widget>[
            Text(
              'Your Orders',
              style: textTheme.headlineMedium?.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 4),
            Text(
              'Track current orders and repeat past ones',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            if (state.orders.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 40,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: <Widget>[
                    const Icon(
                      Icons.receipt_long_outlined,
                      size: 40,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 12),
                    Text('No orders yet', style: textTheme.titleLarge),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: onBrowseMenu,
                      child: const Text('Browse Menu'),
                    ),
                  ],
                ),
              ),
            for (final order in active) ...<Widget>[
              OrderCard(order: order, onReorder: () => reorder(order)),
              const SizedBox(height: 8),
              _OrderProgress(order: order),
              const SizedBox(height: 20),
            ],
            if (past.isNotEmpty) ...<Widget>[
              Text('Past Orders', style: textTheme.titleLarge),
              const SizedBox(height: 10),
              for (final order in past)
                OrderCard(order: order, onReorder: () => reorder(order)),
            ],
          ],
        ),
      ),
    );
  }
}

class _OrderProgress extends StatelessWidget {
  const _OrderProgress({required this.order});

  final PlacedOrder order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        spacing: 10,
        children: <Widget>[
          for (final stage in OrderStage.values)
            Row(
              children: <Widget>[
                Icon(
                  stage.index <= order.stage.index
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 18,
                  color: stage.index <= order.stage.index
                      ? AppColors.primary
                      : AppColors.textFaint,
                ),
                const SizedBox(width: 10),
                Text(
                  order.labelFor(stage),
                  style: TextStyle(
                    fontWeight: stage == order.stage
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: stage.index <= order.stage.index
                        ? AppColors.ink
                        : AppColors.textMuted,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
