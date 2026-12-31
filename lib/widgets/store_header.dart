import 'package:flutter/material.dart';

import '../models/store_models.dart';
import '../theme/app_theme.dart';
import 'fulfillment_toggle.dart';

/// Ultra-compact single-row Blinkit-style header with Amul badge, tappable
/// Drop Point selector, pulsing Open status, compact Drop|Pickup toggle, and avatar.
class StoreHeader extends StatelessWidget {
  const StoreHeader({
    super.key,
    required this.currentUser,
    required this.selectedMode,
    required this.selectedDropSpot,
    required this.onModeChanged,
    required this.onDropSpotSelected,
    required this.onAvatarTap,
  });

  final StudentUser? currentUser;
  final FulfillmentMode selectedMode;
  final CampusDropSpot selectedDropSpot;
  final ValueChanged<FulfillmentMode> onModeChanged;
  final ValueChanged<CampusDropSpot> onDropSpotSelected;
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final isDrop = selectedMode == FulfillmentMode.delivery;
    final user = currentUser;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const _AmulLogoBadge(),
        const SizedBox(width: 10),
        Expanded(
          child: InkWell(
            onTap: () {
              if (!isDrop) {
                onModeChanged(FulfillmentMode.delivery);
              }
              DropPointPickerSheet.show(
                context,
                selected: selectedDropSpot,
                onSelected: onDropSpotSelected,
              );
            },
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          isDrop
                              ? 'Drop at ${selectedDropSpot.label}'
                              : 'Self-Pickup • Counter',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.heading(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: AppColors.inkBlack,
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  const _SubtleOpenStatusLine(),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _CompactModePillToggle(
          selectedMode: selectedMode,
          onModeChanged: onModeChanged,
        ),
        const SizedBox(width: 8),
        Tooltip(
          message: user == null ? 'Sign in' : user.name,
          child: InkWell(
            onTap: onAvatarTap,
            customBorder: const CircleBorder(),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: user != null ? AppColors.coolGrey : AppColors.canvas,
                shape: BoxShape.circle,
                border: Border.all(
                  color: user != null
                      ? AppColors.inkBlack.withAlpha(45)
                      : AppColors.hairline,
                ),
              ),
              alignment: Alignment.center,
              child: user != null
                  ? Text(
                      user.initials,
                      style: AppTypography.heading(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    )
                  : const Icon(
                      Icons.person_outline_rounded,
                      size: 18,
                      color: AppColors.inkBlack,
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AmulLogoBadge extends StatelessWidget {
  const _AmulLogoBadge();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 38,
        height: 38,
        child: Image.asset(
          'assets/images/amul_logo.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              decoration: BoxDecoration(
                color: AppColors.amulRed,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 5),
                  child: Text(
                    'Amul',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      letterSpacing: -0.4,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SubtleOpenStatusLine extends StatefulWidget {
  const _SubtleOpenStatusLine();

  @override
  State<_SubtleOpenStatusLine> createState() => _SubtleOpenStatusLineState();
}

class _SubtleOpenStatusLineState extends State<_SubtleOpenStatusLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            'Campus Safal • ',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        SizedBox(
          width: 10,
          height: 10,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final t = Curves.easeOut.transform(_controller.value);
              final scale = 1.0 + (t * 0.85);
              final alpha = ((1.0 - t) * 130).round().clamp(0, 130);
              return Stack(
                alignment: Alignment.center,
                children: [
                  Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.safalGreen.withAlpha(alpha),
                      ),
                    ),
                  ),
                  child!,
                ],
              );
            },
            child: Container(
              width: 5.5,
              height: 5.5,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.safalGreen,
              ),
            ),
          ),
        ),
        const SizedBox(width: 3),
        Text(
          'Open',
          style: AppTypography.body(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.safalGreen,
          ),
        ),
        Flexible(
          child: Text(
            ' • 6 min wait',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactModePillToggle extends StatelessWidget {
  const _CompactModePillToggle({
    required this.selectedMode,
    required this.onModeChanged,
  });

  final FulfillmentMode selectedMode;
  final ValueChanged<FulfillmentMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final isDrop = selectedMode == FulfillmentMode.delivery;

    return Container(
      width: 96,
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.coolGrey,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: isDrop ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1.0,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: AppColors.subtlePillShadow,
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onModeChanged(FulfillmentMode.delivery),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.place_outlined,
                            size: 13,
                            color: isDrop
                                ? AppColors.inkBlack
                                : AppColors.textSecondary,
                          ),
                          Text(
                            'Drop',
                            style: AppTypography.body(
                              fontSize: 9.5,
                              height: 1.05,
                              fontWeight:
                                  isDrop ? FontWeight.w700 : FontWeight.w500,
                              color: isDrop
                                  ? AppColors.inkBlack
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onModeChanged(FulfillmentMode.pickup),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.directions_walk_rounded,
                            size: 13,
                            color: !isDrop
                                ? AppColors.inkBlack
                                : AppColors.textSecondary,
                          ),
                          Text(
                            'Pickup',
                            style: AppTypography.body(
                              fontSize: 9.5,
                              height: 1.05,
                              fontWeight:
                                  !isDrop ? FontWeight.w700 : FontWeight.w500,
                              color: !isDrop
                                  ? AppColors.inkBlack
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
