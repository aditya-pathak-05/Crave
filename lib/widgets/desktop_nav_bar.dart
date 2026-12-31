import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'bottom_navigation.dart';
import 'crave_logo.dart';

class DesktopNavBar extends StatelessWidget {
  const DesktopNavBar({
    super.key,
    required this.selectedIndex,
    required this.cartCount,
    required this.onSelect,
    required this.onLogoTap,
    required this.onCartTap,
  });

  final int selectedIndex;
  final int cartCount;
  final ValueChanged<int> onSelect;
  final VoidCallback onLogoTap;
  final VoidCallback onCartTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(bottom: BorderSide(color: AppColors.hairline)),
      ),
      child: Row(
        children: <Widget>[
          InkWell(
            onTap: onLogoTap,
            borderRadius: BorderRadius.circular(10),
            child: const CraveLogo(),
          ),
          const Spacer(),
          for (final (index, item)
              in CraveBottomNavigation.destinations.indexed)
            TextButton.icon(
              onPressed: () => onSelect(index),
              icon: Icon(
                index == selectedIndex ? item.activeIcon : item.icon,
                size: 18,
              ),
              label: Text(item.label),
              style: TextButton.styleFrom(
                foregroundColor: index == selectedIndex
                    ? AppColors.ink
                    : AppColors.textMuted,
                textStyle: textTheme.labelLarge,
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
            ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: onCartTap,
            icon: const Icon(Icons.shopping_cart_outlined, size: 17),
            label: Text('Cart ($cartCount)'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
          ),
        ],
      ),
    );
  }
}
