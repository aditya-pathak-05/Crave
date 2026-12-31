import 'package:flutter/material.dart';

import '../data/store_controller.dart';
import '../models/menu_item.dart';
import '../theme/app_theme.dart';

/// Quick-customize bottom sheet for Freshly Made (Prepared) items.
class CustomizeItemBottomSheet extends StatefulWidget {
  const CustomizeItemBottomSheet({
    super.key,
    required this.item,
  });

  final MenuItem item;

  static Future<void> show(BuildContext context, MenuItem item) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (_) => CustomizeItemBottomSheet(item: item),
    );
  }

  @override
  State<CustomizeItemBottomSheet> createState() =>
      _CustomizeItemBottomSheetState();
}

class _CustomizeItemBottomSheetState extends State<CustomizeItemBottomSheet> {
  final Set<String> _selectedIds = <String>{};
  int _quantity = 1;

  List<CustomizationOption> get _selectedOptions => widget.item.customizations
      .where((opt) => _selectedIds.contains(opt.id))
      .toList();

  int get _unitPrice =>
      widget.item.priceInRupees +
      _selectedOptions.fold<int>(
        0,
        (sum, opt) => sum + opt.extraPriceInRupees,
      );

  int get _totalPrice => _unitPrice * _quantity;

  @override
  Widget build(BuildContext context) {
    final controller = StoreScope.of(context);
    final item = widget.item;
    final alreadyInCart = controller.quantityFor(item.id);
    final maxCanAdd =
        (item.stockCount - alreadyInCart).clamp(0, item.stockCount);
    final clampedQty = maxCanAdd == 0 ? 1 : _quantity.clamp(1, maxCanAdd);

    Widget buildNetwork() {
      return Image.network(
        item.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Icon(
              item.icon,
              size: 48,
              color: item.accentColor,
            ),
          );
        },
      );
    }

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            child: Container(
              height: 156,
              color: AppColors.coolGrey,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  item.assetPath != null
                      ? Image.asset(
                          item.assetPath!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              buildNetwork(),
                        )
                      : buildNetwork(),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Material(
                      color: Colors.white.withAlpha(235),
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        customBorder: const CircleBorder(),
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: AppColors.inkBlack,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warningAmberTint,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 13,
                            color: AppColors.amber,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Fresh prep ${item.prepBadgeLabel}',
                            style: AppTypography.body(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.amber,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: AppTypography.heading(fontSize: 19),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.subtitle,
                            style: AppTypography.body(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '₹$_unitPrice',
                      style: AppTypography.price(fontSize: 18),
                    ),
                  ],
                ),
                if (item.customizations.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    'Quick Customisations',
                    style: AppTypography.heading(fontSize: 13.5),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: item.customizations.map((option) {
                      final isSelected = _selectedIds.contains(option.id);
                      return InkWell(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedIds.remove(option.id);
                            } else {
                              _selectedIds.add(option.id);
                            }
                          });
                        },
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusPill),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.inkBlack
                                : AppColors.coolGrey,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusPill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isSelected) ...[
                                const Icon(
                                  Icons.check_rounded,
                                  size: 15,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 5),
                              ],
                              Text(
                                option.displayLabel,
                                style: AppTypography.body(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.inkBlack,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 22),
                SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.coolGrey,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: clampedQty > 1
                                  ? () =>
                                      setState(() => _quantity = clampedQty - 1)
                                  : null,
                              icon: const Icon(Icons.remove_rounded, size: 18),
                            ),
                            Text(
                              '$clampedQty',
                              style: AppTypography.price(fontSize: 15),
                            ),
                            IconButton(
                              onPressed: clampedQty < maxCanAdd
                                  ? () =>
                                      setState(() => _quantity = clampedQty + 1)
                                  : null,
                              icon: const Icon(Icons.add_rounded, size: 18),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: maxCanAdd > 0
                              ? () {
                                  controller.addToCart(
                                    item,
                                    customizations: _selectedOptions,
                                    quantity: clampedQty,
                                  );
                                  Navigator.of(context).pop();
                                }
                              : null,
                          child: Text(
                            maxCanAdd > 0
                                ? 'Add to Cart • ₹$_totalPrice'
                                : 'Max Stock in Cart',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
