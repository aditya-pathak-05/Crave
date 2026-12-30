import 'package:material_ui/material_ui.dart';

import '../models/canteen.dart';
import '../theme/app_colors.dart';
import 'crave_image.dart';

/// Compact, natural three-outlet switcher strip (Nescafé · Safal · Main Canteen).
///
/// Designed to keep actual food items immediately visible above the fold on
/// mobile while making switching between the three campus spots effortless.
class OutletSelector extends StatelessWidget {
  const OutletSelector({
    super.key,
    required this.outlets,
    required this.selectedOutletId,
    required this.onSelect,
    required this.onToggleSampleStatus,
    this.isWide = false,
    this.highlightSelection = true,
  });

  final List<Canteen> outlets;
  final String selectedOutletId;
  final ValueChanged<Canteen> onSelect;
  final ValueChanged<Canteen> onToggleSampleStatus;
  final bool isWide;
  final bool highlightSelection;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: isWide ? 62 : 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: outlets.length,
        separatorBuilder: (_, _) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final outlet = outlets[index];
          final selected = highlightSelection && outlet.id == selectedOutletId;
          return _OutletChip(
            outlet: outlet,
            isSelected: selected,
            isWide: isWide,
            onTap: () => onSelect(outlet),
            onLongPress: () => onToggleSampleStatus(outlet),
          );
        },
      ),
    );
  }
}

class _OutletChip extends StatelessWidget {
  const _OutletChip({
    required this.outlet,
    required this.isSelected,
    required this.isWide,
    required this.onTap,
    required this.onLongPress,
  });

  final Canteen outlet;
  final bool isSelected;
  final bool isWide;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Tooltip(
      message:
          '${outlet.name} · ${outlet.sampleHours}. Long-press to toggle demo closed state.',
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.fromLTRB(6, 6, isWide ? 14 : 11, 6),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.burgundyTint : AppColors.canvas,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? AppColors.burgundy : AppColors.hairline,
              width: isSelected ? 1.4 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: isWide ? 46 : 40,
                  height: isWide ? 46 : 40,
                  child: ColorFiltered(
                    colorFilter: outlet.isOpen
                        ? const ColorFilter.mode(
                            Colors.transparent,
                            BlendMode.multiply,
                          )
                        : const ColorFilter.matrix(<double>[
                            0.33,
                            0.33,
                            0.33,
                            0,
                            0,
                            0.33,
                            0.33,
                            0.33,
                            0,
                            0,
                            0.33,
                            0.33,
                            0.33,
                            0,
                            0,
                            0,
                            0,
                            0,
                            1,
                            0,
                          ]),
                    child: CraveImage(
                      assetPath: outlet.imageAsset,
                      fallbackUrl: outlet.fallbackImageUrl,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    outlet.name,
                    style: textTheme.titleSmall?.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? AppColors.burgundy
                          : AppColors.nearBlack,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: outlet.isOpen
                              ? AppColors.openGreen
                              : AppColors.closedMuted,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        outlet.isOpen
                            ? (outlet.estimatedWaitMinutes != null
                                  ? '${outlet.estimatedWaitMinutes} min · ${outlet.shortTag.split(' ').first}'
                                  : outlet.shortTag)
                            : 'Closed',
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: outlet.isOpen
                              ? AppColors.mutedText
                              : AppColors.closedMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
