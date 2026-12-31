import 'package:flutter/material.dart';

import '../models/menu_item.dart';
import '../theme/app_theme.dart';

/// Clean icon + label category strip with crisp 2.5px Ink Black active underline
/// and a minimal Grab & Go vs Freshly Made quick filter row.
class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    super.key,
    required this.selectedShelfCategory,
    required this.selectedKindFilter,
    required this.onShelfCategorySelected,
    required this.onKindFilterSelected,
  });

  final ShelfCategory selectedShelfCategory;
  final ItemFilterCategory selectedKindFilter;
  final ValueChanged<ShelfCategory> onShelfCategorySelected;
  final ValueChanged<ItemFilterCategory> onKindFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.hairline),
            ),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: ShelfCategory.values.map((category) {
                final isSelected = category == selectedShelfCategory;
                return InkWell(
                  onTap: () => onShelfCategorySelected(category),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: isSelected
                              ? AppColors.inkBlack
                              : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSelected ? category.activeIcon : category.icon,
                          size: 21,
                          color: isSelected
                              ? AppColors.inkBlack
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          category.label,
                          style: AppTypography.body(
                            fontSize: 11.5,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? AppColors.inkBlack
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ItemFilterCategory.values.map((kind) {
                final isSelected = kind == selectedKindFilter;
                return Padding(
                  padding: EdgeInsets.only(
                    right: kind == ItemFilterCategory.values.last ? 0 : 8,
                  ),
                  child: InkWell(
                    onTap: () => onKindFilterSelected(kind),
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusPill),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.inkBlack
                            : AppColors.coolGrey,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusPill),
                      ),
                      child: Text(
                        kind.label,
                        style: AppTypography.body(
                          fontSize: 11.5,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
