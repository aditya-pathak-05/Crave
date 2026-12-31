import 'package:flutter/material.dart';

import '../../../models/fulfillment_mode.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';

class LandingHeroBanner extends StatelessWidget {
  const LandingHeroBanner({
    super.key,
    required this.fulfillmentMode,
    required this.selectedDropSpot,
    required this.onOrderNowTap,
    required this.onDropPointTap,
  });

  final FulfillmentMode fulfillmentMode;
  final DropSpot selectedDropSpot;
  final VoidCallback onOrderNowTap;
  final VoidCallback onDropPointTap;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth >= 700;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isWide ? 24 : 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.promoDarkStart, AppColors.promoDarkEnd],
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x14111827),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final showVisual = constraints.maxWidth >= 500;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFF4ADE80),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              fulfillmentMode == FulfillmentMode.drop
                                  ? 'Open Now • Drop to ${selectedDropSpot.label}'
                                  : 'Open Now • Instant Counter Pickup',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.body(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Fresh Campus Cravings,\nZero Counter Queues.',
                      style: AppTypography.heading(
                        fontSize: isWide ? 26 : 21,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ).copyWith(height: 1.15),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Nescafé, Safal and Main Canteen in one cart. Pick up at the counter or get a free drop above ₹150 across ${DropSpot.campusSpots.length} campus spots.',
                      style: AppTypography.body(
                        fontSize: isWide ? 13.5 : 12.5,
                        color: Colors.white.withValues(alpha: 0.85),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        ElevatedButton.icon(
                          onPressed: onOrderNowTap,
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                          ),
                          label: const Text('Order Now'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.ink,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 11,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: AppTypography.heading(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: onDropPointTap,
                          icon: const Icon(
                            Icons.location_on_outlined,
                            size: 15,
                            color: Colors.white,
                          ),
                          label: Text(selectedDropSpot.label),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: AppTypography.body(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (showVisual) ...<Widget>[
                const SizedBox(width: 20),
                const _HeroPackshotCluster(),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _HeroPackshotCluster extends StatelessWidget {
  const _HeroPackshotCluster();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      height: 152,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          const Positioned(
            top: 12,
            left: 14,
            child: _PackshotTile(
              assetPath: 'assets/images/food_fresh_juice.jpg',
              fallbackIcon: Icons.local_drink_rounded,
              fallbackColor: Color(0xFFFDE68A),
              label: 'Fresh Juice',
            ),
          ),
          const Positioned(
            top: 24,
            right: 14,
            child: _PackshotTile(
              assetPath: 'assets/images/food_cold_coffee.jpg',
              fallbackIcon: Icons.coffee_rounded,
              fallbackColor: Color(0xFFDDD6FE),
              label: 'Cold Coffee',
            ),
          ),
          Positioned(
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'FREE DROP ₹150+',
                style: AppTypography.heading(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PackshotTile extends StatelessWidget {
  const _PackshotTile({
    required this.assetPath,
    required this.fallbackIcon,
    required this.fallbackColor,
    required this.label,
  });

  final String assetPath;
  final IconData fallbackIcon;
  final Color fallbackColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 66,
      height: 82,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                assetPath,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: fallbackColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(fallbackIcon, size: 20, color: AppColors.ink),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
