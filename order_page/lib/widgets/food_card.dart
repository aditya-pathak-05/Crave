import 'package:material_ui/material_ui.dart';

import '../models/food_item.dart';
import '../theme/app_colors.dart';
import 'crave_image.dart';

/// Borderless, shadow-free product card designed for effortless scanning.
///
/// Mirrors modern consumer food apps:
/// - Soft rounded `#F5F4F2` image frame (no heavy card outline)
/// - Veg square indicator top-left
/// - Single compact tag bottom-left (`Bestseller`, `8 min`, `Only 2 left`)
/// - Clean name, portion/freshness line, bold INR price & compact `+ ADD` / `− 1 +`
class FoodCard extends StatefulWidget {
  const FoodCard({
    super.key,
    required this.item,
    required this.quantity,
    required this.outletOpen,
    required this.onTap,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
    this.outletNameBadge,
  });

  final FoodItem item;
  final int quantity;
  final bool outletOpen;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final String? outletNameBadge;

  @override
  State<FoodCard> createState() => _FoodCardState();
}

class _FoodCardState extends State<FoodCard> {
  bool _hovered = false;
  bool _pressed = false;

  bool get _canOrder => widget.item.isAvailable && widget.outletOpen;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final textTheme = Theme.of(context).textTheme;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          scale: _pressed ? 0.985 : 1.0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Soft rounded image container (borderless!)
              AspectRatio(
                aspectRatio: 1.18,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.imageWell,
                      border: Border.all(
                        color: AppColors.hairline.withValues(alpha: 0.7),
                        width: 0.8,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        Hero(
                          tag: 'product-image-${item.id}',
                          child: AnimatedScale(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            scale: _hovered && _canOrder ? 1.05 : 1.0,
                            child: ColorFiltered(
                              colorFilter: _canOrder
                                  ? const ColorFilter.mode(
                                      Colors.transparent,
                                      BlendMode.multiply,
                                    )
                                  : const ColorFilter.matrix(<double>[
                                      0.33,
                                      0.33,
                                      0.33,
                                      0,
                                      0,
                                      0.33,
                                      0.33,
                                      0.33,
                                      0,
                                      0,
                                      0.33,
                                      0.33,
                                      0.33,
                                      0,
                                      0,
                                      0,
                                      0,
                                      0,
                                      1,
                                      0,
                                    ]),
                              child: CraveImage(
                                assetPath: item.imageAsset,
                                fallbackUrl: item.fallbackImageUrl,
                              ),
                            ),
                          ),
                        ),
                        // Veg indicator top-left
                        if (item.dietaryType != DietaryType.unknown)
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: AppColors.canvas.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: DietaryIndicator(
                                type: item.dietaryType,
                                size: 12,
                              ),
                            ),
                          ),
                        // Cross-outlet source tag when searching globally
                        if (widget.outletNameBadge != null)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6.5,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.nearBlack.withValues(
                                  alpha: 0.78,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                widget.outletNameBadge!,
                                style: textTheme.labelSmall?.copyWith(
                                  fontSize: 9.5,
                                  color: AppColors.canvas,
                                ),
                              ),
                            ),
                          ),
                        // Single subtle bottom-left badge
                        Positioned(
                          bottom: 8,
                          left: 8,
                          child: _buildCornerTag(textTheme),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Open typography sitting directly on the canvas
              Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _canOrder ? AppColors.nearBlack : AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 1.5),
              Text(
                item.isFreshlyMade && !item.isGrabAndGo
                    ? 'Freshly made · ${item.portionSize}'
                    : item.portionSize,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 11.5,
                  color: AppColors.mutedText,
                ),
              ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    '₹${item.priceInr}',
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _canOrder
                          ? AppColors.nearBlack
                          : AppColors.mutedText,
                    ),
                  ),
                  _AddStepper(
                    quantity: widget.quantity,
                    canOrder: _canOrder,
                    unavailableText: !widget.outletOpen ? 'Closed' : 'Sold out',
                    onAdd: widget.onAdd,
                    onIncrement: widget.onIncrement,
                    onDecrement: widget.onDecrement,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCornerTag(TextTheme textTheme) {
    final item = widget.item;
    if (!item.isAvailable) {
      return _PillTag(
        label: 'Sold out',
        bg: AppColors.closedMutedBg,
        fg: AppColors.closedMuted,
      );
    }
    if (!widget.outletOpen) {
      return _PillTag(
        label: 'Closed',
        bg: AppColors.closedMutedBg,
        fg: AppColors.closedMuted,
      );
    }
    if (item.isBestseller) {
      return const _PillTag(
        label: 'Bestseller',
        bg: AppColors.nearBlack,
        fg: AppColors.canvas,
      );
    }
    if (item.isLimitedStock) {
      return const _PillTag(
        label: 'Low stock',
        bg: AppColors.warmTagBg,
        fg: AppColors.warmTagText,
      );
    }
    if (item.prepTimeMinutes != null) {
      return _PillTag(
        label: '${item.prepTimeMinutes} min',
        bg: AppColors.warmTagBg,
        fg: AppColors.warmTagText,
        icon: Icons.timer_outlined,
      );
    }
    return const SizedBox.shrink();
  }
}

class _PillTag extends StatelessWidget {
  const _PillTag({
    required this.label,
    required this.bg,
    required this.fg,
    this.icon,
  });

  final String label;
  final Color bg;
  final Color fg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 10.5, color: fg),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: fg,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

/// Verified Indian veg / non-veg square dot indicator.
class DietaryIndicator extends StatelessWidget {
  const DietaryIndicator({super.key, required this.type, this.size = 13});

  final DietaryType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (type == DietaryType.unknown) return const SizedBox.shrink();
    final color = type == DietaryType.veg
        ? AppColors.vegGreen
        : AppColors.nonVegRed;

    return Semantics(
      label: type == DietaryType.veg ? 'Vegetarian' : 'Non-vegetarian',
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.2),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 1.2),
          borderRadius: BorderRadius.circular(2.5),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

class _AddStepper extends StatelessWidget {
  const _AddStepper({
    required this.quantity,
    required this.canOrder,
    required this.unavailableText,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
  });

  final int quantity;
  final bool canOrder;
  final String unavailableText;
  final VoidCallback onAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    if (!canOrder && quantity == 0) {
      return Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.warmWhite,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          unavailableText,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: AppColors.mutedText,
          ),
        ),
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      switchInCurve: Curves.easeOutCubic,
      transitionBuilder: (child, anim) => ScaleTransition(
        scale: Tween<double>(begin: 0.88, end: 1.0).animate(anim),
        child: FadeTransition(opacity: anim, child: child),
      ),
      child: quantity == 0
          ? Material(
              key: const ValueKey<String>('add'),
              color: AppColors.burgundy,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                onTap: onAdd,
                borderRadius: BorderRadius.circular(8),
                child: const SizedBox(
                  height: 28,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Center(
                      child: Text(
                        '+ ADD',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.canvas,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            )
          : Container(
              key: const ValueKey<String>('qty'),
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.burgundy,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _StepButton(icon: Icons.remove_rounded, onTap: onDecrement),
                  SizedBox(
                    width: 18,
                    child: Text(
                      '$quantity',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.canvas,
                      ),
                    ),
                  ),
                  _StepButton(
                    icon: Icons.add_rounded,
                    onTap: canOrder ? onIncrement : null,
                  ),
                ],
              ),
            ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 24,
        height: 28,
        child: Icon(
          icon,
          size: 14,
          color: onTap == null
              ? AppColors.canvas.withValues(alpha: 0.4)
              : AppColors.canvas,
        ),
      ),
    );
  }
}
