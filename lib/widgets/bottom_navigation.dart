import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class CraveBottomNavigation extends StatelessWidget {
  const CraveBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    this.showOrdersDot = false,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool showOrdersDot;

  static const List<NavDestination> destinations = <NavDestination>[
    NavDestination(
      label: 'Shop',
      icon: Icons.shopping_bag_outlined,
      activeIcon: Icons.shopping_bag_rounded,
    ),
    NavDestination(
      label: 'Orders',
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long_rounded,
    ),
    NavDestination(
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
            children: List<Widget>.generate(destinations.length, (index) {
              final item = destinations[index];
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
                                ? AppColors.ink
                                : AppColors.textMuted,
                          ),
                          if (index == 1 && showOrdersDot)
                            const Positioned(
                              top: -1,
                              right: -3,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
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
                          color: selected ? AppColors.ink : AppColors.textMuted,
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

class NavDestination {
  const NavDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}
