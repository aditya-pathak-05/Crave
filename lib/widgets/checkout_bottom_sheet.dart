import 'package:flutter/material.dart';

import '../data/store_controller.dart';
import '../models/menu_item.dart';
import '../models/store_models.dart';
import '../theme/app_theme.dart';
import 'fulfillment_toggle.dart';

/// Unified checkout bottom sheet supporting grouped basket, customizations,
/// delivery threshold, 13 Campus Drop Points, and 0-min packaged-only prep logic.
class CheckoutBottomSheet extends StatefulWidget {
  const CheckoutBottomSheet({super.key});

  static Future<PlacedOrderSummary?> show(BuildContext context) {
    return showModalBottomSheet<PlacedOrderSummary>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => const CheckoutBottomSheet(),
    );
  }

  @override
  State<CheckoutBottomSheet> createState() => _CheckoutBottomSheetState();
}

class _CheckoutBottomSheetState extends State<CheckoutBottomSheet> {
  late final TextEditingController _detailsController;
  bool _isPlacingOrder = false;

  @override
  void initState() {
    super.initState();
    final controller = StoreScope.read(context);
    _detailsController = TextEditingController(text: controller.dropSpotDetails);
  }

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _handlePlaceOrder(StoreController controller) async {
    if (_isPlacingOrder) return;

    setState(() => _isPlacingOrder = true);
    try {
      await Future<void>.delayed(const Duration(milliseconds: 180));
      if (!mounted) return;

      final summary = controller.placeOrder(
        customDropDetails: _detailsController.text,
      );
      Navigator.of(context).pop(summary);
    } finally {
      if (mounted) {
        setState(() => _isPlacingOrder = false);
      }
    }
  }

  void _handleDecrementLine(StoreController controller, CartItem cartItem) {
    controller.decrementLine(cartItem.lineKey);
    if (!controller.hasItemsInCart && mounted) {
      Navigator.of(context).pop();
    }
  }

  void _handleIncrementLine(StoreController controller, CartItem cartItem) {
    final added = controller.incrementLine(cartItem.lineKey);
    if (!added && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Only ${cartItem.item.stockCount} available right now',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = StoreScope.of(context);
    final packagedItems = controller.packagedCartItems;
    final preparedItems = controller.preparedCartItems;
    final isDelivery = controller.fulfillmentMode == FulfillmentMode.delivery;
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsetsBottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.hairline,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Basket',
                            style: AppTypography.heading(fontSize: 18),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            controller.etaDisplayLabel,
                            style: AppTypography.body(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.safalGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      tooltip: 'Close',
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  children: [
                    _FulfillmentSwitcherCard(
                      selectedMode: controller.fulfillmentMode,
                      onChanged: controller.setFulfillmentMode,
                    ),
                    if (isDelivery) ...[
                      const SizedBox(height: 12),
                      _FreeDeliveryBanner(controller: controller),
                    ],
                    const SizedBox(height: 16),
                    if (packagedItems.isNotEmpty) ...[
                      _BasketGroupSection(
                        title: ItemKind.packaged.groupTitle,
                        badgeLabel: '0 min prep',
                        badgeColor: AppColors.safalGreen,
                        badgeTint: AppColors.primaryGreenTint,
                        items: packagedItems,
                        onIncrement: (line) =>
                            _handleIncrementLine(controller, line),
                        onDecrement: (line) =>
                            _handleDecrementLine(controller, line),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (preparedItems.isNotEmpty) ...[
                      _BasketGroupSection(
                        title: ItemKind.prepared.groupTitle,
                        badgeLabel: 'Fresh Prep',
                        badgeColor: AppColors.amber,
                        badgeTint: AppColors.warningAmberTint,
                        items: preparedItems,
                        onIncrement: (line) =>
                            _handleIncrementLine(controller, line),
                        onDecrement: (line) =>
                            _handleDecrementLine(controller, line),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (isDelivery) ...[
                      _DropLocationSelector(
                        selectedSpot: controller.selectedDropSpot,
                        onSpotSelected: controller.setDropSpot,
                        detailsController: _detailsController,
                        onDetailsChanged: controller.setDropSpotDetails,
                      ),
                      const SizedBox(height: 16),
                    ],
                    _BillSummaryCard(controller: controller),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                decoration: const BoxDecoration(
                  color: AppColors.canvas,
                  border: Border(top: BorderSide(color: AppColors.hairline)),
                ),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: controller.hasItemsInCart && !_isPlacingOrder
                          ? () => _handlePlaceOrder(controller)
                          : null,
                      child: _isPlacingOrder
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text('Place Order • ₹${controller.grandTotal}'),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FulfillmentSwitcherCard extends StatelessWidget {
  const _FulfillmentSwitcherCard({
    required this.selectedMode,
    required this.onChanged,
  });

  final FulfillmentMode selectedMode;
  final ValueChanged<FulfillmentMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.coolGrey,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeOption(
              title: 'Self-Pickup',
              subtitle: '₹0 • Counter pickup',
              icon: Icons.directions_walk_rounded,
              isSelected: selectedMode == FulfillmentMode.pickup,
              onTap: () => onChanged(FulfillmentMode.pickup),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ModeOption(
              title: 'Drop Point',
              subtitle: '13 campus spots',
              icon: Icons.place_outlined,
              isSelected: selectedMode == FulfillmentMode.delivery,
              onTap: () => onChanged(FulfillmentMode.delivery),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.inkBlack : Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.heading(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : AppColors.inkBlack,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(
                        fontSize: 11,
                        color: isSelected
                            ? Colors.white.withAlpha(200)
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FreeDeliveryBanner extends StatelessWidget {
  const _FreeDeliveryBanner({required this.controller});

  final StoreController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.isFreeDeliveryUnlocked) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.primaryGreenTint,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.verified_rounded,
              size: 18,
              color: AppColors.safalGreen,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'FREE Drop Unlocked!',
                style: AppTypography.heading(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.safalGreen,
                ),
              ),
            ),
            Text(
              '₹0 fee',
              style: AppTypography.price(
                fontSize: 12.5,
                color: AppColors.safalGreen,
              ),
            ),
          ],
        ),
      );
    }

    final remaining = controller.amountNeededForFreeDelivery;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.coolGrey,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_shipping_outlined,
                size: 16,
                color: AppColors.safalGreen,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Add ₹$remaining more for FREE drop',
                  style: AppTypography.body(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkBlack,
                  ),
                ),
              ),
              Text(
                '₹15 fee',
                style: AppTypography.body(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            child: LinearProgressIndicator(
              value: controller.freeDeliveryProgress,
              minHeight: 5,
              backgroundColor: AppColors.hairline,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.safalGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BasketGroupSection extends StatelessWidget {
  const _BasketGroupSection({
    required this.title,
    required this.badgeLabel,
    required this.badgeColor,
    required this.badgeTint,
    required this.items,
    required this.onIncrement,
    required this.onDecrement,
  });

  final String title;
  final String badgeLabel;
  final Color badgeColor;
  final Color badgeTint;
  final List<CartItem> items;
  final ValueChanged<CartItem> onIncrement;
  final ValueChanged<CartItem> onDecrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.heading(fontSize: 13.5),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: badgeTint,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badgeLabel,
                    style: AppTypography.body(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          for (var i = 0; i < items.length; i++) ...[
            _BasketLineTile(
              cartItem: items[i],
              onIncrement: () => onIncrement(items[i]),
              onDecrement: () => onDecrement(items[i]),
            ),
            if (i < items.length - 1) const Divider(height: 1, indent: 14),
          ],
        ],
      ),
    );
  }
}

class _BasketLineTile extends StatelessWidget {
  const _BasketLineTile({
    required this.cartItem,
    required this.onIncrement,
    required this.onDecrement,
  });

  final CartItem cartItem;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final item = cartItem.item;
    final controller = StoreScope.read(context);
    final canAddMore = controller.quantityFor(item.id) < item.stockCount;

    Widget buildNetwork() {
      return Image.network(
        item.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Icon(
              item.icon,
              size: 18,
              color: item.accentColor,
            ),
          );
        },
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            child: Container(
              width: 42,
              height: 42,
              color: AppColors.coolGrey,
              child: item.assetPath != null
                  ? Image.asset(
                      item.assetPath!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          buildNetwork(),
                    )
                  : buildNetwork(),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.heading(fontSize: 13.5),
                ),
                if (cartItem.selectedCustomizations.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    cartItem.customizationsSummary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.safalGreen,
                    ),
                  ),
                ],
                const SizedBox(height: 2),
                Text(
                  '₹${cartItem.unitPrice}',
                  style: AppTypography.body(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.safalGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: onDecrement,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(8),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Icon(
                      Icons.remove_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    '${cartItem.quantity}',
                    style: AppTypography.price(
                      fontSize: 12.5,
                      color: Colors.white,
                    ),
                  ),
                ),
                InkWell(
                  onTap: onIncrement,
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      size: 14,
                      color: canAddMore
                          ? Colors.white
                          : Colors.white.withAlpha(120),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44),
            child: Text(
              '₹${cartItem.lineTotal}',
              textAlign: TextAlign.right,
              style: AppTypography.price(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _DropLocationSelector extends StatelessWidget {
  const _DropLocationSelector({
    required this.selectedSpot,
    required this.onSpotSelected,
    required this.detailsController,
    required this.onDetailsChanged,
  });

  final CampusDropSpot selectedSpot;
  final ValueChanged<CampusDropSpot> onSpotSelected;
  final TextEditingController detailsController;
  final ValueChanged<String> onDetailsChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 17,
                color: AppColors.inkBlack,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Campus Drop Point',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.heading(fontSize: 14),
                ),
              ),
              TextButton.icon(
                onPressed: () => DropPointPickerSheet.show(
                  context,
                  selected: selectedSpot,
                  onSelected: onSpotSelected,
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(
                  Icons.search_rounded,
                  size: 15,
                  color: AppColors.inkBlack,
                ),
                label: Text(
                  'Search',
                  style: AppTypography.body(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkBlack,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: CampusDropSpot.values.map((spot) {
              final isSelected = spot == selectedSpot;
              return InkWell(
                onTap: () => onSpotSelected(spot),
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6.5,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.inkBlack : AppColors.coolGrey,
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Text(
                    spot.label,
                    style: AppTypography.body(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : AppColors.inkBlack,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: detailsController,
            onChanged: onDetailsChanged,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              isDense: true,
              hintText: 'Optional note (e.g., Near stairs, Gate 2)',
              prefixIcon: Icon(
                Icons.notes_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BillSummaryCard extends StatelessWidget {
  const _BillSummaryCard({required this.controller});

  final StoreController controller;

  @override
  Widget build(BuildContext context) {
    final isDelivery = controller.fulfillmentMode == FulfillmentMode.delivery;
    final feeText = controller.deliveryFee == 0
        ? (isDelivery ? 'FREE' : '₹0')
        : '₹${controller.deliveryFee}';
    final feeHighlight = isDelivery && controller.deliveryFee == 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.coolGrey,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bill Summary',
            style: AppTypography.heading(fontSize: 14),
          ),
          const SizedBox(height: 10),
          _SummaryRow(
            label: 'Item Total',
            value: '₹${controller.itemSubtotal}',
          ),
          const SizedBox(height: 6),
          _SummaryRow(
            label: 'Prep Time',
            value: controller.hasPreparedItemsInCart
                ? '~${controller.estimatedPrepMinutes} min'
                : '0 min (Instant)',
            valueColor: controller.hasPreparedItemsInCart
                ? AppColors.inkBlack
                : AppColors.safalGreen,
          ),
          const SizedBox(height: 6),
          _SummaryRow(
            label: isDelivery ? 'Drop Point Fee' : 'Self-Pickup Fee',
            value: feeText,
            valueColor: feeHighlight ? AppColors.safalGreen : null,
          ),
          const SizedBox(height: 6),
          _SummaryRow(
            label: 'Estimated Arrival',
            value: controller.etaDisplayLabel,
            valueColor: AppColors.textSecondary,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1),
          ),
          _SummaryRow(
            label: 'Grand Total',
            value: '₹${controller.grandTotal}',
            isBold: true,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isBold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.body(
              fontSize: isBold ? 14.5 : 13,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: isBold ? AppColors.inkBlack : AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.price(
              fontSize: isBold ? 16 : 13.5,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w700,
              color: valueColor ?? AppColors.inkBlack,
            ),
          ),
        ),
      ],
    );
  }
}
