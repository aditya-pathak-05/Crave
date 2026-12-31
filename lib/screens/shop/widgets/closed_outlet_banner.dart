import 'package:flutter/material.dart';

import '../../../models/canteen.dart';
import '../../../theme/app_colors.dart';

class ClosedOutletBanner extends StatelessWidget {
  const ClosedOutletBanner({super.key, required this.outlet});

  final Canteen outlet;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.closedMutedBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.closedMuted.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.store_mall_directory_outlined,
            color: AppColors.closedMuted,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${outlet.name} is closed right now',
                  style: textTheme.titleSmall?.copyWith(
                    color: AppColors.closedMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'You can still browse the menu. Ordering actions are paused while closed.',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.closedMuted.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
