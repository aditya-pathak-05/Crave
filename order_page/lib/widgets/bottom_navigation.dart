import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Clean bottom navigation matching the natural template (Shop / Orders / Account).
class CraveBottomNavigation extends StatelessWidget {
  const CraveBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    this.showOrdersDot = true,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool showOrdersDot;

  static const List<_NavDestination> _items = <_NavDestination>[
    _NavDestination(
      label: 'Shop',
      icon: Icons.shopping_bag_outlined,
      activeIcon: Icons.shopping_bag_rounded,
    ),
    _NavDestination(
      label: 'Orders',
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long_rounded,
    ),
    _NavDestination(
      label: 'Account',
      icon: Icons.account_circle_outlined,
      activeIcon: Icons.account_circle_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(top: BorderSide(color: AppColors.hairline, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: List<Widget>.generate(_items.length, (index) {
              final item = _items[index];
              final selected = index == selectedIndex;

              return Expanded(
                child: InkWell(
                  onTap: () => onSelect(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          Icon(
                            selected ? item.activeIcon : item.icon,
                            size: 22,
                            color: selected
                                ? AppColors.nearBlack
                                : AppColors.mutedText,
                          ),
                          if (index == 1 && showOrdersDot)
                            const Positioned(
                              top: -1,
                              right: -3,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.burgundy,
                                  shape: BoxShape.circle,
                                ),
                                child: SizedBox(width: 7, height: 7),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        style: textTheme.labelSmall?.copyWith(
                          fontSize: 10.5,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: selected
                              ? AppColors.nearBlack
                              : AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavDestination {
  const _NavDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}
