import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../models/canteen.dart';
import '../models/fulfillment_mode.dart';
import '../theme/app_colors.dart';

/// Clean, compact header inspired by natural campus ordering flows.
///
/// Mirrors the high-clarity template layout:
/// - Left: CRAVE mark + `Drop at APJ ▾` (or `Pickup at Nescafé`) + status line
/// - Right: `Drop | Pickup` segmented switch + profile initials avatar
/// - Desktop (>= 1024px): seamlessly adds `Shop`, `Orders`, `Account` tabs
class CraveAppHeader extends StatelessWidget {
  const CraveAppHeader({
    super.key,
    required this.activeOutlet,
    required this.fulfillmentMode,
    required this.selectedDropSpot,
    required this.selectedNavIndex,
    required this.onFulfillmentChanged,
    required this.onDropSpotTap,
    required this.onToggleSampleStatus,
    required this.onNavTap,
    required this.onProfileTap,
    this.isDesktop = false,
  });

  final Canteen activeOutlet;
  final FulfillmentMode fulfillmentMode;
  final DropSpot selectedDropSpot;
  final int selectedNavIndex;
  final ValueChanged<FulfillmentMode> onFulfillmentChanged;
  final VoidCallback onDropSpotTap;
  final VoidCallback onToggleSampleStatus;
  final ValueChanged<int> onNavTap;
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
        // Compact CRAVE square brand mark
        Tooltip(
          message: 'CRAVE · Good food. Great breaks.',
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.burgundy,
              borderRadius: BorderRadius.circular(11),
            ),
            alignment: Alignment.center,
            child: Text(
              'Crave',
              style: GoogleFonts.playfairDisplay(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.canvas,
                letterSpacing: -0.2,
                height: 1.0,
              ),
            ),
          ),
        ),
        const SizedBox(width: 11),

        // Title + live-style outlet line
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
                        color: AppColors.nearBlack,
                      ),
                    ],
                  ),
                ),
              ),
              InkWell(
                onTap: onToggleSampleStatus,
                borderRadius: BorderRadius.circular(4),
                child: Text.rich(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  TextSpan(
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 11.5,
                      color: AppColors.mutedText,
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
                        TextSpan(text: ' · $eta min'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        if (isDesktop) ...<Widget>[
          _DesktopNavLinks(selectedIndex: selectedNavIndex, onTap: onNavTap),
          const SizedBox(width: 16),
        ],

        // Segmented Drop | Pickup toggle
        _FulfillmentToggle(
          mode: fulfillmentMode,
          onChanged: onFulfillmentChanged,
          compact: !isDesktop,
        ),
        const SizedBox(width: 8),

        // Clean profile initials circle
        Tooltip(
          message: 'Account (integration hook)',
          child: InkWell(
            onTap: onProfileTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.canvas,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.hairline, width: 1.2),
              ),
              alignment: Alignment.center,
              child: Text(
                'DT',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.nearBlack,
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

class _FulfillmentToggle extends StatelessWidget {
  const _FulfillmentToggle({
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
        color: AppColors.warmWhite,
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
                    color: AppColors.nearBlack.withValues(alpha: 0.08),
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
                    color: selected ? AppColors.nearBlack : AppColors.mutedText,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? AppColors.nearBlack
                          : AppColors.mutedText,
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
                    color: selected ? AppColors.burgundy : AppColors.mutedText,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? AppColors.nearBlack
                          : AppColors.mutedText,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _DesktopNavLinks extends StatelessWidget {
  const _DesktopNavLinks({required this.selectedIndex, required this.onTap});

  final int selectedIndex;
  final ValueChanged<int> onTap;

  static const List<String> _labels = <String>['Shop', 'Orders', 'Account'];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(_labels.length, (index) {
        final selected = index == selectedIndex;
        return Padding(
          padding: const EdgeInsets.only(left: 18),
          child: InkWell(
            onTap: () => onTap(index),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    _labels[index],
                    style: textTheme.labelLarge?.copyWith(
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? AppColors.nearBlack
                          : AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: selected ? 18 : 0,
                    height: 2,
                    decoration: BoxDecoration(
                      color: AppColors.burgundy,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
