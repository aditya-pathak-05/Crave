import 'package:material_ui/material_ui.dart';

import '../models/food_item.dart';
import '../theme/app_colors.dart';

/// Quiet, lightweight quick-filter chips tucked cleanly under the category tabs.
class QuickFiltersBar extends StatelessWidget {
  const QuickFiltersBar({
    super.key,
    required this.selectedFilter,
    required this.onSelect,
  });

  final QuickFilter selectedFilter;
  final ValueChanged<QuickFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: 30,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: QuickFilter.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 7),
        itemBuilder: (context, index) {
          final filter = QuickFilter.values[index];
          final selected = filter == selectedFilter;

          return GestureDetector(
            onTap: () => onSelect(filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: selected ? AppColors.nearBlack : AppColors.warmWhite,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(
                filter.label,
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.canvas : AppColors.earthBrown,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
