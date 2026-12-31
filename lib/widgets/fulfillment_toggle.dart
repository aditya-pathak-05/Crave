import 'package:flutter/material.dart';

import '../models/store_models.dart';
import '../theme/app_theme.dart';

/// Searchable bottom sheet letting students pick from the 13 Campus Drop Points.
class DropPointPickerSheet extends StatefulWidget {
  const DropPointPickerSheet({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final CampusDropSpot selected;
  final ValueChanged<CampusDropSpot> onSelected;

  static Future<void> show(
    BuildContext context, {
    required CampusDropSpot selected,
    required ValueChanged<CampusDropSpot> onSelected,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (_) => DropPointPickerSheet(
        selected: selected,
        onSelected: onSelected,
      ),
    );
  }

  @override
  State<DropPointPickerSheet> createState() => _DropPointPickerSheetState();
}

class _DropPointPickerSheetState extends State<DropPointPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normalized = _query.trim().toLowerCase();
    final spots = CampusDropSpot.values
        .where((s) => s.label.toLowerCase().contains(normalized))
        .toList();
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 540),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.hairline,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Select Campus Drop Point',
                style: AppTypography.heading(fontSize: 18),
              ),
              const SizedBox(height: 3),
              Text(
                '13 campus spots • Free delivery above ₹150',
                style: AppTypography.body(fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Search APJ, SAC, Main Gate, Block 5...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 19,
                    color: AppColors.textSecondary,
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: spots.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: Text(
                          'No matching drop point found',
                          textAlign: TextAlign.center,
                          style: AppTypography.body(fontSize: 13),
                        ),
                      )
                    : SingleChildScrollView(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: spots.map((spot) {
                            final isSelected = spot == widget.selected;
                            return InkWell(
                              onTap: () {
                                widget.onSelected(spot);
                                Navigator.of(context).pop();
                              },
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusPill,
                              ),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.inkBlack
                                      : AppColors.coolGrey,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusPill,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isSelected
                                          ? Icons.check_circle_rounded
                                          : Icons.location_on_outlined,
                                      size: 15,
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        spot.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.body(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: isSelected
                                              ? Colors.white
                                              : AppColors.inkBlack,
                                        ),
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
            ],
          ),
        ),
      ),
    );
  }
}
