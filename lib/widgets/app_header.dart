import 'package:flutter/material.dart';

import '../models/canteen.dart';
import '../models/fulfillment_mode.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class CraveAppHeader extends StatelessWidget {
  const CraveAppHeader({
    super.key,
    required this.activeOutlet,
    required this.fulfillmentMode,
    required this.selectedDropSpot,
    required this.onFulfillmentChanged,
    required this.onDropSpotTap,
    required this.onLogoTap,
    required this.initials,
    required this.onProfileTap,
    this.isDesktop = false,
  });

  final Canteen activeOutlet;
  final FulfillmentMode fulfillmentMode;
  final DropSpot selectedDropSpot;
  final ValueChanged<FulfillmentMode> onFulfillmentChanged;
  final VoidCallback onDropSpotTap;
  final VoidCallback onLogoTap;
  final String? initials;
  final VoidCallback onProfileTap;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDrop = fulfillmentMode == FulfillmentMode.drop;
    final (ox, oy) = DropSpot.outletCoords[activeOutlet.id] ?? (0.46, 0.44);
    final eta = activeOutlet.estimatedWaitMinutes != null
        ? activeOutlet.estimatedWaitMinutes! +
              (isDrop ? selectedDropSpot.extraMinutesFrom(ox, oy) : 0)
        : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        if (!isDesktop) ...<Widget>[
          Tooltip(
            message: 'Home',
            child: GestureDetector(
              onTap: onLogoTap,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(11),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Crave',
                  style: AppTypography.heading(
                    fontSize: 11,
                    color: AppColors.canvas,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 11),
        ],

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              InkWell(
                onTap: onDropSpotTap,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.only(right: 4, top: 1, bottom: 1),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          isDrop
                              ? 'Drop at ${selectedDropSpot.code}'
                              : 'Pickup · ${activeOutlet.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleLarge?.copyWith(
                            fontSize: isDesktop ? 18 : 16.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.arrow_drop_down_rounded,
                        size: 20,
                        color: AppColors.ink,
                      ),
                    ],
                  ),
                ),
              ),
              Text.rich(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                TextSpan(
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                  ),
                  children: <InlineSpan>[
                    TextSpan(text: activeOutlet.name),
                    const TextSpan(text: ' · '),
                    TextSpan(
                      text: activeOutlet.isOpen ? 'Open' : 'Closed',
                      style: TextStyle(
                        color: activeOutlet.isOpen
                            ? AppColors.openGreen
                            : AppColors.closedMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (activeOutlet.isOpen && eta != null)
                      TextSpan(text: ' · $eta min wait'),
                  ],
                ),
              ),
            ],
          ),
        ),

        FulfillmentToggle(
          mode: fulfillmentMode,
          onChanged: onFulfillmentChanged,
          compact: !isDesktop,
        ),
        const SizedBox(width: 8),

        Tooltip(
          message: 'Account',
          child: InkWell(
            onTap: onProfileTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.hairline, width: 1.2),
              ),
              alignment: Alignment.center,
              child: initials == null
                  ? const Icon(
                      Icons.person_outline_rounded,
                      size: 18,
                      color: AppColors.ink,
                    )
                  : Text(
                      initials!,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 11.5,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class FulfillmentToggle extends StatelessWidget {
  const FulfillmentToggle({
    super.key,
    required this.mode,
    required this.onChanged,
    required this.compact,
  });

  final FulfillmentMode mode;
  final ValueChanged<FulfillmentMode> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.hairline, width: 0.9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _ToggleChip(
            icon: Icons.location_on_outlined,
            activeIcon: Icons.location_on_rounded,
            label: 'Drop',
            selected: mode == FulfillmentMode.drop,
            compact: compact,
            onTap: () => onChanged(FulfillmentMode.drop),
          ),
          _ToggleChip(
            icon: Icons.directions_walk_rounded,
            activeIcon: Icons.directions_walk_rounded,
            label: 'Pickup',
            selected: mode == FulfillmentMode.pickup,
            compact: compact,
            onTap: () => onChanged(FulfillmentMode.pickup),
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 11,
          vertical: compact ? 4.5 : 5.5,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.canvas : Colors.transparent,
          borderRadius: BorderRadius.circular(8.5),
          boxShadow: selected
              ? <BoxShadow>[
                  BoxShadow(
                    color: AppColors.ink.withValues(alpha: 0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: compact
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    selected ? activeIcon : icon,
                    size: 13.5,
                    color: selected ? AppColors.ink : AppColors.textMuted,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? AppColors.ink : AppColors.textMuted,
                      height: 1.0,
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    selected ? activeIcon : icon,
                    size: 14,
                    color: selected ? AppColors.primary : AppColors.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? AppColors.ink : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
