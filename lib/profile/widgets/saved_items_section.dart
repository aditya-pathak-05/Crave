import 'package:flutter/material.dart';

import '../../models/menu_item.dart';
import '../../theme/app_theme.dart';
import '../profile_theme.dart';

/// Saved favorite items section allowing 1-tap quick-add to cart or removal.
class SavedItemsSection extends StatelessWidget {
  const SavedItemsSection({
    super.key,
    required this.savedItems,
    required this.quantityFor,
    required this.onAdd,
    required this.onRemoveSaved,
  });

  final List<MenuItem> savedItems;
  final int Function(String itemId) quantityFor;
  final ValueChanged<MenuItem> onAdd;
  final ValueChanged<String> onRemoveSaved;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Saved Items',
          style: ProfileTheme.sectionTitle(),
        ),
        const SizedBox(height: 2),
        Text(
          'Quick reorder favorites (stored locally)',
          style: ProfileTheme.sectionSubtitle(),
        ),
        const SizedBox(height: 10),
        if (savedItems.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: ProfileTheme.mutedCardDecoration(),
            child: Text(
              'No saved items yet. Add favorites from your campus orders.',
              style: AppTypography.body(fontSize: 12.5),
            ),
          )
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: savedItems.map((item) {
              final inCartQty = quantityFor(item.id);
              return ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 155, maxWidth: 240),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: ProfileTheme.cardDecoration(),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 42,
                          height: 42,
                          color: AppColors.coolGrey,
                          child: Image.network(
                            item.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              item.icon,
                              size: 20,
                              color: item.accentColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.heading(fontSize: 12.5),
                            ),
                            Text(
                              '₹${item.priceInRupees}',
                              style: AppTypography.price(fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: item.isAvailable ? () => onAdd(item) : null,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: item.isAvailable
                                ? AppColors.safalGreen
                                : AppColors.coolGrey,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            inCartQty > 0 ? '+1 ($inCartQty)' : '+ ADD',
                            style: AppTypography.heading(
                              fontSize: 10.5,
                              color: item.isAvailable
                                  ? Colors.white
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      InkWell(
                        onTap: () => onRemoveSaved(item.id),
                        customBorder: const CircleBorder(),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(
                            Icons.close_rounded,
                            size: 14,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}
