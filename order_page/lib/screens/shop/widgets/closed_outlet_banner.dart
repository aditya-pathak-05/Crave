import 'package:material_ui/material_ui.dart';

import '../../../models/canteen.dart';
import '../../../theme/app_colors.dart';

/// Notice shown above the menu grid when the selected outlet is closed.
class ClosedOutletBanner extends StatelessWidget {
  const ClosedOutletBanner({
    super.key,
    required this.outlet,
    required this.onReopenDemo,
  });

  final Canteen outlet;
  final VoidCallback onReopenDemo;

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
                  '${outlet.name} is closed right now (sample status)',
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
          const SizedBox(width: 8),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.closedMuted,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            onPressed: onReopenDemo,
            child: const Text('Reopen'),
          ),
        ],
      ),
    );
  }
}
