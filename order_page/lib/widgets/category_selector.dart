import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Clean icon-over-label underline tabs matching the natural ordering template.
class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelect,
  });

  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelect;

  static IconData _iconFor(String category) {
    switch (category.toLowerCase()) {
      case 'all':
        return Icons.local_mall_outlined;
      case 'drinks':
        return Icons.local_cafe_outlined;
      case 'snacks':
        return Icons.bakery_dining_outlined;
      case 'hot food':
        return Icons.ramen_dining_outlined;
      case 'meals':
        return Icons.rice_bowl_outlined;
      case 'desserts':
        return Icons.cake_outlined;
      case 'healthy':
        return Icons.eco_outlined;
      default:
        return Icons.fastfood_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 62,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.hairline, width: 1)),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = category == selectedCategory;

          return InkWell(
            onTap: () => onSelect(category),
            borderRadius: BorderRadius.circular(10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 66),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    Icon(
                      _iconFor(category),
                      size: 22,
                      color: selected
                          ? AppColors.burgundy
                          : AppColors.mutedText,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      category,
                      style: textTheme.labelMedium?.copyWith(
                        fontSize: 12,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? AppColors.nearBlack
                            : AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 7),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: selected ? 44 : 0,
                      height: 2.5,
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
        },
      ),
    );
  }
}
