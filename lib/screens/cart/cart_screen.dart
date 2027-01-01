import 'package:flutter/material.dart';

import '../../models/cart_item.dart';
import '../../models/fulfillment_mode.dart';
import '../../models/placed_order.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_header.dart';
import '../../widgets/crave_image.dart';
import '../auth/auth_screen.dart';
import '../shop/widgets/drop_spot_sheet.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _checkout(BuildContext context, AppState state) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (state.student == null) {
      final proceed = await navigator.push<bool>(
        MaterialPageRoute<bool>(builder: (_) => const AuthScreen()),
      );
      if (proceed != true) return;
    }
    final order = state.placeOrder();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Order ${order.code} placed. Ready in about ${order.etaMinutes} min.',
          ),
        ),
      );
    navigator.pop(true);
  }

  void _pickDropSpot(BuildContext context, AppState state) {
    final outlets = state.catalogue.getOutlets();
    DropSpotSheet.show(
      context,
      mode: FulfillmentMode.drop,
      activeOutlet: outlets.firstWhere(
        (outlet) => state.cart.activeOutletIds.contains(outlet.id),
      ),
      outlets: outlets,
      selectedDropSpot: state.dropSpot,
      onSelectDropSpot: state.setDropSpot,
      onSelectOutlet: (_) {},
    );
  }
  void _confirmClearCart(BuildContext context, AppState state) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear cart?'),
        content: const Text(
          'Are you sure you want to remove all items from your cart?',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              state.cart.clear();
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Clear cart'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final cartItems = state.cart.cartItems;

    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      appBar: AppBar(title: const Text('My Cart')),
      body: cartItems.isEmpty
          ? const _EmptyCart()
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _DeliveryLocation(
                        state: state,
                        onChangeDropSpot: () => _pickDropSpot(context, state),
                      ),
                      if (state.mode == FulfillmentMode.drop) ...<Widget>[
                        const SizedBox(height: 16),
                        _FreeDeliveryBanner(state: state),
                      ],
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          const _SectionTitle('Your Items'),
                          TextButton(
                            onPressed: () =>
                                _confirmClearCart(context, state),
                            child: const Text('Clear cart'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (final line in cartItems)
                        _CartLine(
                          line: line,
                          onQuantityChanged: (quantity) =>
                              state.cart.updateQuantity(
                                line.item.id,
                                quantity,
                              ),
                        ),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.add, size: 19),
                        label: const Text('Add More Items'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          minimumSize: const Size(double.infinity, 46),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const _SectionTitle('Payment'),
                      const SizedBox(height: 12),
                      _PaymentSelector(state: state),
                      const SizedBox(height: 24),
                      const _SectionTitle('Bill Details'),
                      const SizedBox(height: 12),
                      _BillDetails(state: state),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: FilledButton(
                          onPressed: () => _checkout(context, state),
                          child: Text(
                            'Place Order  →  ₹${state.total}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: Theme.of(context).textTheme.headlineMedium);
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.margin});

  final Widget child;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.hairline),
      ),
      child: child,
    );
  }
}

class _DeliveryLocation extends StatelessWidget {
  const _DeliveryLocation({
    required this.state,
    required this.onChangeDropSpot,
  });

  final AppState state;
  final VoidCallback onChangeDropSpot;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDrop = state.mode == FulfillmentMode.drop;

    return _Panel(
      child: Row(
        children: <Widget>[
          Icon(
            isDrop ? Icons.location_on_outlined : Icons.directions_walk_rounded,
            color: AppColors.primary,
            size: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              onTap: isDrop ? onChangeDropSpot : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${isDrop ? 'Delivering to' : 'Pickup from'} · ${state.etaMinutes} min',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          isDrop ? state.dropSpot.label : state.cartOutletNames,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      if (isDrop)
                        const Icon(
                          Icons.keyboard_arrow_down,
                          size: 20,
                          color: AppColors.ink,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          FulfillmentToggle(
            mode: state.mode,
            onChanged: state.setMode,
            compact: true,
          ),
        ],
      ),
    );
  }
}

class _FreeDeliveryBanner extends StatelessWidget {
  const _FreeDeliveryBanner({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final subtotal = state.cart.subtotalInr;
    final remaining = state.remainingForFreeDrop;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            remaining == 0
                ? 'You unlocked FREE drop!'
                : 'Add ₹$remaining more for FREE drop',
            style: const TextStyle(
              color: AppColors.canvas,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (subtotal / AppState.freeDropThreshold).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: Colors.white24,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                '₹$subtotal / ₹${AppState.freeDropThreshold}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const Icon(
                Icons.local_shipping_outlined,
                color: AppColors.canvas,
                size: 21,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CartLine extends StatelessWidget {
  const _CartLine({required this.line, required this.onQuantityChanged});

  final CartItem line;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final item = line.item;

    return _Panel(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: SizedBox.square(
              dimension: 72,
              child: CraveImage(
                assetPath: item.imageAsset,
                fallbackUrl: item.fallbackImageUrl,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(item.name, style: textTheme.titleMedium),
                const SizedBox(height: 3),
                Text(item.portionSize, style: textTheme.bodySmall),
                const SizedBox(height: 7),
                Text('₹${line.lineTotalInr}', style: textTheme.titleLarge),
              ],
            ),
          ),
          Container(
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: <Widget>[
                _QuantityButton(
                  icon: Icons.remove,
                  tooltip: 'Remove one ${item.name}',
                  onTap: () => onQuantityChanged(line.quantity - 1),
                ),
                Text(
                  '${line.quantity}',
                  style: const TextStyle(
                    color: AppColors.canvas,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                _QuantityButton(
                  icon: Icons.add,
                  tooltip: 'Add one ${item.name}',
                  onTap: () => onQuantityChanged(line.quantity + 1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 34),
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(icon, color: AppColors.canvas, size: 17),
    );
  }
}

class _PaymentSelector extends StatelessWidget {
  const _PaymentSelector({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<PaymentMethod>(
        segments: <ButtonSegment<PaymentMethod>>[
          for (final method in PaymentMethod.values)
            ButtonSegment<PaymentMethod>(
              value: method,
              label: Text(method.label),
            ),
        ],
        selected: <PaymentMethod>{state.payment},
        onSelectionChanged: (selection) => state.setPayment(selection.first),
        style: SegmentedButton.styleFrom(
          backgroundColor: AppColors.canvas,
          selectedBackgroundColor: AppColors.primaryTint,
          selectedForegroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.hairline),
        ),
      ),
    );
  }
}

class _BillDetails extends StatelessWidget {
  const _BillDetails({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final isDrop = state.mode == FulfillmentMode.drop;
    final fee = state.deliveryFee;

    return _Panel(
      child: Column(
        children: <Widget>[
          _BillRow('Item Total', '₹${state.cart.subtotalInr}'),
          const SizedBox(height: 12),
          _BillRow(
            isDrop ? 'Drop Fee' : 'Pickup',
            fee == 0 ? 'FREE' : '₹$fee',
            highlight: fee == 0,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(),
          ),
          _BillRow('Grand Total', '₹${state.total}', bold: true),
        ],
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow(
    this.title,
    this.amount, {
    this.bold = false,
    this.highlight = false,
  });

  final String title;
  final String amount;
  final bool bold;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          title,
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 14,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            color: highlight ? AppColors.primary : AppColors.ink,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(
            Icons.shopping_bag_outlined,
            size: 72,
            color: AppColors.textFaint,
          ),
          const SizedBox(height: 15),
          Text('Your cart is empty!', style: textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Add something delicious to get started.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Explore Menu'),
          ),
        ],
      ),
    );
  }
}
