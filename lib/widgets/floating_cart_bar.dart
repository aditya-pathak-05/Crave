import 'package:flutter/material.dart';

import '../models/store_models.dart';
import '../theme/app_theme.dart';

/// Floating Ink-Black (#111827) cart dock hovering cleanly above the Bottom Nav Bar.
class FloatingCartBar extends StatelessWidget {
  const FloatingCartBar({
    super.key,
    required this.itemCount,
    required this.itemSubtotal,
    required this.grandTotal,
    required this.amountNeededForFreeDelivery,
    required this.freeDeliveryProgress,
    required this.isFreeDeliveryUnlocked,
    required this.fulfillmentMode,
    required this.onTap,
  });

  final int itemCount;
  final int itemSubtotal;
  final int grandTotal;
  final int amountNeededForFreeDelivery;
  final double freeDeliveryProgress;
  final bool isFreeDeliveryUnlocked;
  final FulfillmentMode fulfillmentMode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final itemWord = itemCount == 1 ? 'item' : 'items';
    final isDelivery = fulfillmentMode == FulfillmentMode.delivery;
    final displayPrice = isDelivery ? grandTotal : itemSubtotal;

    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.inkBlack,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              boxShadow: AppColors.dockShadow,
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isDelivery)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: double.infinity,
                    color: isFreeDeliveryUnlocked
                        ? AppColors.safalGreen
                        : const Color(0xFF1F2937),
                    padding: const EdgeInsets.fromLTRB(14, 7, 14, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isFreeDeliveryUnlocked
                              ? 'FREE Drop Unlocked!'
                              : 'Add ₹$amountNeededForFreeDelivery more for FREE drop',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusPill),
                          child: TweenAnimationBuilder<double>(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            tween: Tween<double>(
                              begin: 0,
                              end: freeDeliveryProgress,
                            ),
                            builder: (context, value, _) {
                              return LinearProgressIndicator(
                                value: value,
                                minHeight: 3.5,
                                backgroundColor: Colors.white.withAlpha(42),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isFreeDeliveryUnlocked
                                      ? Colors.white
                                      : AppColors.safalGreen,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '$itemCount $itemWord • ₹$displayPrice',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.price(
                                fontSize: 15,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.safalGreen,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusPill,
                              ),
                            ),
                            child: Text(
                              'View Cart →',
                              style: AppTypography.heading(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: -0.1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
