import 'package:material_ui/material_ui.dart';

import '../../../models/canteen.dart';
import '../../../models/food_item.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/crave_image.dart';
import '../../../widgets/food_card.dart';

/// Quick product detail bottom sheet opened when tapping any food card.
class ProductDetailsSheet extends StatefulWidget {
  const ProductDetailsSheet({
    super.key,
    required this.item,
    required this.outlet,
    required this.initialQuantity,
    required this.onApplyQuantity,
  });

  final FoodItem item;
  final Canteen outlet;
  final int initialQuantity;
  final ValueChanged<int> onApplyQuantity;

  static Future<void> show(
    BuildContext context, {
    required FoodItem item,
    required Canteen outlet,
    required int initialQuantity,
    required ValueChanged<int> onApplyQuantity,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => ProductDetailsSheet(
        item: item,
        outlet: outlet,
        initialQuantity: initialQuantity,
        onApplyQuantity: onApplyQuantity,
      ),
    );
  }

  @override
  State<ProductDetailsSheet> createState() => _ProductDetailsSheetState();
}

class _ProductDetailsSheetState extends State<ProductDetailsSheet> {
  late int _quantity;

  bool get _canOrder => widget.item.isAvailable && widget.outlet.isOpen;

  @override
  void initState() {
    super.initState();
    _quantity = widget.initialQuantity > 0 ? widget.initialQuantity : 1;
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final textTheme = Theme.of(context).textTheme;
    final lineTotal = item.priceInr * _quantity;

    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Top handle + hero photo
              Stack(
                children: <Widget>[
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    child: AspectRatio(
                      aspectRatio: 16 / 10,
                      child: Hero(
                        tag: 'product-image-${item.id}',
                        child: CraveImage(
                          assetPath: item.imageAsset,
                          fallbackUrl: item.fallbackImageUrl,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.warmWhite.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Material(
                      color: AppColors.warmWhite.withValues(alpha: 0.92),
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppColors.nearBlack,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        if (item.dietaryType !=
                            DietaryType.unknown) ...<Widget>[
                          DietaryIndicator(type: item.dietaryType, size: 15),
                          const SizedBox(width: 7),
                          Text(
                            item.dietaryType == DietaryType.veg
                                ? 'Vegetarian'
                                : 'Non-vegetarian',
                            style: textTheme.labelSmall?.copyWith(
                              color: item.dietaryType == DietaryType.veg
                                  ? AppColors.vegGreen
                                  : AppColors.nonVegRed,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '·',
                            style: TextStyle(color: AppColors.mutedTaupe),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          widget.outlet.name,
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.burgundy,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Demo item',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.mutedTaupe,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            item.name,
                            style: textTheme.headlineMedium,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '₹${item.priceInr}',
                          style: textTheme.headlineSmall?.copyWith(
                            color: AppColors.burgundy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.description,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.earthBrown,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        _MetaChip(
                          icon: Icons.straighten_rounded,
                          label: item.portionSize,
                        ),
                        if (item.prepTimeMinutes != null)
                          _MetaChip(
                            icon: Icons.schedule_rounded,
                            label: 'Prep ~${item.prepTimeMinutes} min',
                          ),
                        if (item.caloriesLabel != null)
                          _MetaChip(
                            icon: Icons.local_fire_department_outlined,
                            label: item.caloriesLabel!,
                          ),
                        if (item.isGrabAndGo)
                          const _MetaChip(
                            icon: Icons.bolt_rounded,
                            label: 'Grab & Go',
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    if (!_canOrder)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.closedMutedBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          !widget.outlet.isOpen
                              ? '${widget.outlet.name} is currently closed in sample status. Ordering is paused.'
                              : 'This item is currently unavailable in the sample menu.',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.closedMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      Row(
                        children: <Widget>[
                          Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.taupeSoft,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                IconButton(
                                  tooltip: 'Decrease quantity',
                                  onPressed: _quantity > 1
                                      ? () => setState(() => _quantity--)
                                      : null,
                                  icon: const Icon(Icons.remove_rounded),
                                  color: AppColors.nearBlack,
                                ),
                                SizedBox(
                                  width: 24,
                                  child: Text(
                                    '$_quantity',
                                    textAlign: TextAlign.center,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Increase quantity',
                                  onPressed: () => setState(() => _quantity++),
                                  icon: const Icon(Icons.add_rounded),
                                  color: AppColors.nearBlack,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.burgundy,
                                  foregroundColor: AppColors.warmWhite,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: () {
                                  widget.onApplyQuantity(_quantity);
                                  Navigator.of(context).pop();
                                },
                                child: Text(
                                  widget.initialQuantity > 0
                                      ? 'Update · ₹$lineTotal'
                                      : 'Add to cart · ₹$lineTotal',
                                  style: textTheme.labelLarge?.copyWith(
                                    color: AppColors.warmWhite,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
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

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.hairline, width: 0.9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: AppColors.earthBrown),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontSize: 11.5,
              color: AppColors.nearBlack,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
