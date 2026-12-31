import 'package:flutter/material.dart';

import '../models/menu_item.dart';
import '../theme/app_theme.dart';

/// Borderless Blinkit-style product card on pure white with a `#F4F5F7` image well,
/// exception-only badges, and snappy bouncy `+ ADD` / `- 1 +` stepper.
class MenuItemCard extends StatefulWidget {
  const MenuItemCard({
    super.key,
    required this.item,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.onTapCard,
    this.animationIndex = 0,
  });

  final MenuItem item;
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback? onTapCard;
  final int animationIndex;

  @override
  State<MenuItemCard> createState() => _MenuItemCardState();
}

class _MenuItemCardState extends State<MenuItemCard>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late final AnimationController _bounceController;
  late final Animation<double> _bounceScale;

  static const List<double> _grayscaleMatrix = <double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ];

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _bounceScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.12)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.12, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 55,
      ),
    ]).animate(_bounceController);
  }

  @override
  void didUpdateWidget(covariant MenuItemCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.quantity > oldWidget.quantity) {
      _bounceController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _triggerIncrement() {
    _bounceController.forward(from: 0);
    widget.onIncrement();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isOutOfStock = !item.isAvailable;
    final staggerDelay = (widget.animationIndex % 8) * 0.05;

    final cardBody = MouseRegion(
      cursor: widget.onTapCard != null && !isOutOfStock
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Material(
        color: AppColors.canvas,
        child: InkWell(
          onTap: isOutOfStock ? null : widget.onTapCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CoolGreyImageWell(
                item: item,
                isHovered: _isHovered,
                grayscaleMatrix: _grayscaleMatrix,
              ),
              const SizedBox(height: 8),
              Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.heading(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: isOutOfStock
                      ? AppColors.textSecondary
                      : AppColors.inkBlack,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      '₹${item.priceInRupees}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.price(
                        fontSize: 15,
                        color: isOutOfStock
                            ? AppColors.textMuted
                            : AppColors.inkBlack,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  ScaleTransition(
                    scale: _bounceScale,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 170),
                      switchInCurve: Curves.easeOutBack,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, anim) {
                        return ScaleTransition(
                          scale: anim,
                          child: FadeTransition(
                            opacity: anim,
                            child: child,
                          ),
                        );
                      },
                      child: _AddOrStepperButton(
                        key: ValueKey<String>(
                          '${item.id}_${widget.quantity > 0 ? 'stepper' : 'add'}_${item.isAvailable}',
                        ),
                        item: item,
                        quantity: widget.quantity,
                        onIncrement: _triggerIncrement,
                        onDecrement: widget.onDecrement,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      return cardBody;
    }

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 260 + (widget.animationIndex % 8) * 35),
      curve: Curves.easeOutCubic,
      tween: Tween<double>(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        final adjusted = ((value - staggerDelay) / (1.0 - staggerDelay))
            .clamp(0.0, 1.0);
        return Opacity(
          opacity: adjusted,
          child: Transform.translate(
            offset: Offset(0, (1.0 - adjusted) * 10),
            child: child,
          ),
        );
      },
      child: cardBody,
    );
  }
}

class _CoolGreyImageWell extends StatelessWidget {
  const _CoolGreyImageWell({
    required this.item,
    required this.isHovered,
    required this.grayscaleMatrix,
  });

  final MenuItem item;
  final bool isHovered;
  final List<double> grayscaleMatrix;

  @override
  Widget build(BuildContext context) {
    final isOutOfStock = !item.isAvailable;

    Widget networkFallback() {
      return Image.network(
        item.imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(item.accentColor),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Icon(
              item.icon,
              size: 36,
              color: item.accentColor,
            ),
          );
        },
      );
    }

    Widget imageLayer = item.assetPath != null
        ? Image.asset(
            item.assetPath!,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) => networkFallback(),
          )
        : networkFallback();

    if (isOutOfStock) {
      imageLayer = ColorFiltered(
        colorFilter: ColorFilter.matrix(grayscaleMatrix),
        child: imageLayer,
      );
    }

    final Widget? bottomLeftBadge = _buildExceptionBadge(item);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 118,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.coolGrey,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: isHovered && !isOutOfStock
            ? Border.all(color: AppColors.inkBlack.withAlpha(35))
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          imageLayer,
          // Top-left crisp Veg badge
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: AppColors.safalGreen,
                  width: 1.3,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.circle,
                  size: 7,
                  color: AppColors.safalGreen,
                ),
              ),
            ),
          ),

          // Exception-only bottom-left badge (no repetitive "Instant" badge)
          if (bottomLeftBadge != null)
            Positioned(
              left: 8,
              bottom: 8,
              child: bottomLeftBadge,
            ),

          if (isOutOfStock)
            Container(
              color: const Color(0x66111827),
              alignment: Alignment.center,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.amulRed,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Out of Stock',
                  style: AppTypography.body(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget? _buildExceptionBadge(MenuItem item) {
    if (!item.isAvailable) return null;

    if (item.stockStatus == StockStatus.lowStock) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.warningAmberTint,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          item.stockLabel,
          style: AppTypography.body(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.amber,
          ),
        ),
      );
    }

    if (item.kind == ItemKind.prepared) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.warningAmberTint,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.schedule_rounded,
              size: 11,
              color: AppColors.amber,
            ),
            const SizedBox(width: 3),
            Text(
              item.prepBadgeLabel,
              style: AppTypography.body(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.amber,
              ),
            ),
          ],
        ),
      );
    }

    if (item.isBestseller) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.inkBlack,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'Bestseller',
          style: AppTypography.body(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      );
    }

    return null;
  }
}

class _AddOrStepperButton extends StatelessWidget {
  const _AddOrStepperButton({
    super.key,
    required this.item,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  final MenuItem item;
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    if (!item.isAvailable) {
      return Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.coolGrey,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          'Sold Out',
          style: AppTypography.body(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      );
    }

    if (quantity <= 0) {
      return Material(
        color: AppColors.safalGreen,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onIncrement,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            child: Text(
              '+ ADD',
              style: AppTypography.heading(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ),
      );
    }

    final canIncrementMore = quantity < item.stockCount;
    return Container(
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
              padding: EdgeInsets.symmetric(horizontal: 7, vertical: 6),
              child: Icon(
                Icons.remove_rounded,
                size: 14,
                color: Colors.white,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Text(
              '$quantity',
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
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
              child: Icon(
                Icons.add_rounded,
                size: 14,
                color: canIncrementMore
                    ? Colors.white
                    : Colors.white.withAlpha(120),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
